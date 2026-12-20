import 'package:flutter/services.dart';
import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:sugar_ai/services/earth_engine.dart';

void main() {
  test('authorization reports Google status without exposing raw errors', () {
    final message = EarthEngine.authorizationMessage(
      PlatformException(code: 'auth', details: 10, message: 'private'),
    );
    expect(message, contains('SHA-1'));
    expect(message, contains('10'));
    expect(message, isNot(contains('private')));
    expect(
      EarthEngine.authorizationMessage(PlatformException(code: 'cancel')),
      contains('no authorization result'),
    );
  });

  test('Earth Engine project ID validation rejects paths and credentials', () {
    expect(EarthEngine.projectPattern.hasMatch('my-field-101'), isTrue);
    for (final id in ['foo', 'example/other', '../../test', '{"key":true}']) {
      expect(EarthEngine.projectPattern.hasMatch(id), isFalse);
    }
  });
  test(
    'Sentinel query closes a longitude-first polygon and uses 90 UTC days',
    () {
      final template = File('assets/earth_engine.json').readAsStringSync();
      const points = [LatLng(19, 74), LatLng(20, 74), LatLng(20, 75)];
      final query = EarthEngine.expression(
        template,
        points,
        DateTime.utc(2026, 3, 31),
      );
      final encoded = jsonEncode(query);
      expect(
        encoded,
        contains('[[[74.0,19.0],[74.0,20.0],[75.0,20.0],[74.0,19.0]]]'),
      );
      expect(encoded, contains('2026-01-01'));
      expect(encoded, contains('2026-04-01'));
      expect(encoded, isNot(contains('FIELD_RING')));
      expect(
        () => EarthEngine.expression(
          template,
          points.take(2).toList(),
          DateTime.now(),
        ),
        throwsFormatException,
      );
    },
  );
  test('No pixels cannot become a healthy or stressed result', () {
    for (final value in [null, 1.01, -2, double.nan]) {
      expect(
        () => EarthEngine.parse({'mean_ndvi': value}),
        throwsFormatException,
      );
    }
    expect(EarthEngine.parse({'mean_ndvi': 0.39})['status'], 'Stressed');
    expect(EarthEngine.parse({'mean_ndvi': 0.4})['status'], 'Healthy');
  });
}
