import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter/services.dart' show MethodChannel;
import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class _CacheItem {
  final Map<String, dynamic> data;
  final DateTime timestamp;

  _CacheItem({required this.data, required this.timestamp});

  bool get isValid =>
      DateTime.now().difference(timestamp) < const Duration(minutes: 30);
}

class HealthApiService {
  static const baseUrl = 'http://localhost:8000/api/v1';

  static Map<String, dynamic> formatWeather(Map<String, dynamic> current) {
    final moisture = current['soil_moisture_0_to_7cm'] as num?;
    if (current['temperature_2m'] == null ||
        current['relative_humidity_2m'] == null) {
      throw const FormatException('Incomplete current weather');
    }
    return {
      'temperature': "${current['temperature_2m']}°C",
      'humidity': "${current['relative_humidity_2m']}%",
      'cloud_cover': "${current['cloud_cover'] ?? '--'}%",
      'wind_speed': "${current['wind_speed_10m'] ?? '--'} km/h",
      if (current.containsKey("soil_moisture_7_to_28cm"))
        "root_moisture": current["soil_moisture_7_to_28cm"],
      'soil_moisture':
          moisture == null ? 'N/A' : '${(moisture * 100).round()}%',
    };
  }

  static final Map<String, _CacheItem> _apiCache = {};

  /// Clear the cache (can be called when user explicitly refreshes data)
  void clearCache() {
    _apiCache.clear();
  }

  /// Fetch current weather based on coordinates
  Future<Map<String, dynamic>> getCurrentWeather(double lat, double lon) async {
    final String cacheKey =
        'weather_${lat.toStringAsFixed(4)}_${lon.toStringAsFixed(4)}';
    final cached = _apiCache[cacheKey];

    if (cached != null && cached.isValid) {
      return cached.data;
    }

    try {
      final response = await http
          .get(
            kReleaseMode
                ? Uri.https('api.open-meteo.com', '/v1/forecast', {
                  'latitude': lat.toString(),
                  'longitude': lon.toString(),
                  'current':
                      'temperature_2m,relative_humidity_2m,cloud_cover,wind_speed_10m,soil_moisture_0_to_7cm,soil_moisture_7_to_28cm',
                  'timezone': 'auto',
                })
                : Uri.parse('$baseUrl/current-weather?lat=$lat&lon=$lon'),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        final data = kReleaseMode ? formatWeather(decoded['current']) : decoded;
        _apiCache[cacheKey] = _CacheItem(data: data, timestamp: DateTime.now());
        return data;
      } else {
        if (cached != null) return cached.data;
        throw Exception('Failed to load weather data');
      }
    } catch (e) {
      if (cached != null) return cached.data;
      throw Exception('Error fetching weather: $e');
    }
  }

  /// Fetch 4-day weather forecast based on coordinates
  Future<Map<String, dynamic>> getWeatherForecast(
    double lat,
    double lon,
  ) async {
    final String cacheKey =
        'forecast_${lat.toStringAsFixed(4)}_${lon.toStringAsFixed(4)}';
    final cached = _apiCache[cacheKey];

    if (cached != null && cached.isValid) {
      return cached.data;
    }

    try {
      final response = await http
          .get(
            Uri.parse(
              'https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon&daily=temperature_2m_max,temperature_2m_min,relative_humidity_2m_mean&timezone=auto',
            ),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _apiCache[cacheKey] = _CacheItem(data: data, timestamp: DateTime.now());
        return data;
      } else {
        if (cached != null) return cached.data;
        throw Exception('Failed to load forecast data');
      }
    } catch (e) {
      if (cached != null) return cached.data;
      throw Exception('Error fetching forecast: $e');
    }
  }

  /// Analyze field health for a given polygon
  Future<Map<String, dynamic>> analyzeHealth(List<LatLng> points) async {
    final String cacheKey =
        'health_${points.map((p) => '${p.latitude.toStringAsFixed(4)},${p.longitude.toStringAsFixed(4)}').join('|')}';
    final cached = _apiCache[cacheKey];

    if (cached != null && cached.isValid) {
      return cached.data;
    }

    try {
      // Format coordinates for the API
      // The API expects: {"coordinates": [[[lon, lat], [lon, lat], ...]]}
      final coordsList = points.map((p) => [p.longitude, p.latitude]).toList();

      // Close the polygon by repeating the first point if necessary
      if (coordsList.isNotEmpty &&
          (coordsList.first[0] != coordsList.last[0] ||
              coordsList.first[1] != coordsList.last[1])) {
        coordsList.add(coordsList.first);
      }

      final body = jsonEncode({
        "coordinates": [coordsList],
      });

      final response = await http
          .post(
            Uri.parse('$baseUrl/analyze-health'),
            headers: {'Content-Type': 'application/json'},
            body: body,
          )
          .timeout(const Duration(seconds: 45));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _apiCache[cacheKey] = _CacheItem(data: data, timestamp: DateTime.now());
        return data;
      } else {
        if (cached != null) return cached.data;
        throw Exception('Failed to analyze health: ${response.statusCode}');
      }
    } catch (e) {
      if (cached != null) return cached.data;
      throw Exception('Error analyzing health: $e');
    }
  }

  /// Fetch soil moisture based on coordinates
  Future<Map<String, dynamic>> getSoilMoisture(double lat, double lon) async {
    final String cacheKey =
        'soil_${lat.toStringAsFixed(4)}_${lon.toStringAsFixed(4)}';
    final cached = _apiCache[cacheKey];

    if (cached != null && cached.isValid) {
      return cached.data;
    }

    try {
      final response = await http
          .get(Uri.parse('$baseUrl/soil-moisture?lat=$lat&lon=$lon'))
          .timeout(const Duration(seconds: 20));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _apiCache[cacheKey] = _CacheItem(data: data, timestamp: DateTime.now());
        return data;
      } else {
        if (cached != null) return cached.data;
        throw Exception('Failed to load soil moisture data');
      }
    } catch (e) {
      if (cached != null) return cached.data;
      throw Exception('Error fetching soil moisture: $e');
    }
  }

  /// Send Captured Leaf Image for ML Diagnosis (Multipart)
  Future<Map<String, dynamic>> diagnoseImage(String imagePath) async {
    try {
      if (kReleaseMode) {
        const scanner = MethodChannel('in.caneiq.android/leaf');
        final result = await scanner.invokeMapMethod<String, dynamic>(
          'scan',
          imagePath,
        );
        if (result == null) throw Exception('No scan result');
        return result;
      }
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/diagnose'),
      );

      // Attach file to layout parameter 'file' matching FastAPI Postman check
      request.files.add(await http.MultipartFile.fromPath('file', imagePath));

      // Increase timeout to 180 seconds to handle slow ML inference/Cloudflare
      var streamedResponse = await request.send().timeout(
        const Duration(seconds: 180),
      );
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else if (response.statusCode == 524) {
        throw Exception(
          'Cloudflare Timeout (524): The server is taking too long to respond. Please try again.',
        );
      } else {
        throw Exception('Failed to diagnose image: ${response.statusCode}');
      }
    } catch (e) {
      if (e is TimeoutException) {
        throw Exception(
          'Connection Timeout: The AI model is taking too long to respond. Please try again.',
        );
      }
      throw Exception('Error linking to ML API: $e');
    }
  }

  /// Send a chat message to the Ask AI backend
  Future<Map<String, dynamic>> sendChatMessage(
    String message,
    Map<String, dynamic> contextData,
  ) async {
    try {
      final body = jsonEncode({
        "question": message,
        "lat": contextData['lat'] ?? 0.0,
        "lon": contextData['lon'] ?? 0.0,
      });

      final response = await http.post(
        Uri.parse('$baseUrl/chat'),
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to send message: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error communicating with Ask AI: $e');
    }
  }
}
