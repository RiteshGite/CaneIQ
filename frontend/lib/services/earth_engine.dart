import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class EarthEngine {
  static const channel = MethodChannel('in.caneiq.android/earth');
  static final projectPattern = RegExp(r'^[a-z][a-z0-9-]{4,28}[a-z0-9]$');

  static Future<String?> project() => channel.invokeMethod<String>('project');
  static Future<void> save(String? id) =>
      channel.invokeMethod<void>('save', id);

  static Map<String, dynamic> expression(
    String template,
    List<LatLng> points,
    DateTime now,
  ) {
    if (points.toSet().length < 3 ||
        points.any(
          (p) => !(p.latitude.abs() <= 90 && p.longitude.abs() <= 180),
        )) {
      throw const FormatException('Invalid field boundary.');
    }
    final ring = points.map((p) => [p.longitude, p.latitude]).toList();
    if (points.first != points.last) ring.add(ring.first);
    String day(int offset) =>
        now
            .toUtc()
            .add(Duration(days: offset))
            .toIso8601String()
            .split('T')
            .first;
    return jsonDecode(
      template
          .replaceAll('"FIELD_RING"', jsonEncode([ring]))
          .replaceAll('START_DATE', day(-89))
          .replaceAll('END_DATE', day(1)),
    );
  }

  static Map<String, dynamic> parse(Map<String, dynamic> data) {
    final value = data['mean_ndvi'];
    if (value is! num || !value.isFinite || value.abs() > 1) {
      throw const FormatException(
        'No usable Sentinel-2 pixels in the latest qualifying scene. Check the boundary or try again later.',
      );
    }
    return {
      'mean_ndvi': value,
      'status': value < 0.4 ? 'Stressed' : 'Healthy',
      'observation_date': data['date'],
    };
  }

  static Future<Map<String, dynamic>> analyze(
    String id,
    List<LatLng> points,
  ) async {
    if (!projectPattern.hasMatch(id))
      throw const FormatException('Enter a valid Google Cloud project ID.');
    final query = expression(
      await rootBundle.loadString('assets/earth_engine.json'),
      points,
      DateTime.now(),
    );
    final token = await channel.invokeMethod<String>('authorize');
    if (token == null || token.isEmpty)
      throw const FormatException('Google authorization required.');
    final response = await http
        .post(
          Uri.https(
            'earthengine.googleapis.com',
            '/v1/projects/$id/value:compute',
          ),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({'expression': query}),
        )
        .timeout(const Duration(seconds: 60));
    if (response.statusCode != 200) {
      throw FormatException(switch (response.statusCode) {
        401 => 'Google authorization expired. Try signing in again.',
        403 || 404 =>
          'Check the project ID, Earth Engine registration, API access and Google account permissions.',
        429 => 'Earth Engine quota reached. Try later.',
        _ =>
          'Earth Engine could not process this field (${response.statusCode}). Retry or check the boundary.',
      });
    }
    final result = jsonDecode(response.body)['result'];
    if (result is! Map<String, dynamic>)
      throw const FormatException('No Earth Engine result.');
    return parse(result);
  }
}
