import 'package:flutter_test/flutter_test.dart';
import 'package:sugar_ai/services/health_api_service.dart';

void main() {
  test('phone weather matches the dashboard fields', () {
    expect(
      HealthApiService.formatWeather({
        'temperature_2m': 25.2,
        'relative_humidity_2m': 60,
        'cloud_cover': 10,
        'wind_speed_10m': 4,
        'soil_moisture_0_to_7cm': 0.25,
      }),
      {
        'temperature': '25.2°C',
        'humidity': '60%',
        'cloud_cover': '10%',
        'wind_speed': '4 km/h',
        'soil_moisture': '25%',
      },
    );
    expect(() => HealthApiService.formatWeather({}), throwsFormatException);
  });
}
