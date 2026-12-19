import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:latlong2/latlong.dart';
import 'package:sugar_ai/models/field_boundary.dart';
import 'package:sugar_ai/models/irrigation_status.dart';
import 'package:sugar_ai/services/local_field_storage_service.dart';
import 'package:sugar_ai/services/health_api_service.dart';

void main() {
  test('use the deeper estimate and handle missing or invalid moisture', () {
    final data = HealthApiService.formatWeather({
      'temperature_2m': 25,
      'relative_humidity_2m': 50,
      'soil_moisture_0_to_7cm': 0.1,
      'soil_moisture_7_to_28cm': 0.32,
    });
    expect(
      IrrigationStatus.fromReading(data['root_moisture']),
      IrrigationStatus.adequate,
    );
    for (final value in [null, double.nan, -1, 1.01, 'N/A']) {
      expect(IrrigationStatus.fromReading(value), IrrigationStatus.unavailable);
    }
    expect(IrrigationStatus.fromReading(0.19), IrrigationStatus.critical);
    for (final value in [0.2, 0.3]) {
      expect(IrrigationStatus.fromReading(value), IrrigationStatus.monitor);
    }
  });
  test('delete only selected field and persist after reopening', () async {
    final dir = await Directory.systemTemp.createTemp('caneiq_test');
    Hive.init(dir.path);
    addTearDown(() async {
      await Hive.close();
      await dir.delete(recursive: true);
    });
    final storage = LocalFieldStorageService();
    for (final id in ['one', 'two']) {
      await storage.saveField(
        FieldBoundary(
          id: id,
          name: 'Farm',
          points: const [LatLng(19, 73), LatLng(19, 74), LatLng(20, 73)],
        ),
      );
    }
    await storage.deleteField('two');
    await Hive.close();
    expect((await storage.getAllFields()).single.id, 'one');
    await storage.deleteField('one');
    expect(await storage.getAllFields(), isEmpty);
  });
}
