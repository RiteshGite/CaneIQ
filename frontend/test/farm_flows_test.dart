import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:latlong2/latlong.dart';
import 'package:sugar_ai/l10n/app_localizations.dart';
import 'package:sugar_ai/models/field_boundary.dart';
import 'package:sugar_ai/models/treatment_recommendation.dart';
import 'package:sugar_ai/screens/place_search.dart';
import 'package:sugar_ai/screens/treatment_details_screen.dart';
import 'package:sugar_ai/services/farm_location.dart';
import 'package:sugar_ai/services/local_field_storage_service.dart';

void main() {
  test(
    'saved field survives reopening and supplies weather coordinates without GPS',
    () async {
      final dir = await Directory.systemTemp.createTemp('fields-test');
      Hive.init(dir.path);
      addTearDown(() async {
        await Hive.close();
        await dir.delete(recursive: true);
      });
      final storage = LocalFieldStorageService();
      final field = FieldBoundary(
        name: 'Test plot',
        points: const [LatLng(18, 73), LatLng(18, 73.003), LatLng(18.003, 73)],
      );
      await storage.saveField(field);
      await Hive.close();
      final fields = await storage.getAllFields();
      expect(fields.single.name, field.name);
      final point = await weatherLocation(fields);
      expect(point.latitude, closeTo(18.001, 1e-7));
      expect(point.longitude, closeTo(73.001, 1e-7));
    },
  );

  testWidgets('coordinate search returns the chosen farm location', (
    tester,
  ) async {
    LatLng? found;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder:
              (context) => Scaffold(
                body: TextButton(
                  onPressed: () async {
                    found = await showDialog<LatLng>(
                      context: context,
                      builder: (_) => const PlaceSearch(),
                    );
                  },
                  child: const Text('Open'),
                ),
              ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '18.52, 73.85');
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();
    expect(found, const LatLng(18.52, 73.85));
  });

  testWidgets(
    'inconclusive scans show prevention without a healthy diagnosis',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: TreatmentDetailsScreen(
            predictedDisease: 'Unknown',
            confidence: 0,
            generalOnly: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final loc =
          AppLocalizations.of(
            tester.element(find.byType(TreatmentDetailsScreen)),
          )!;
      expect(
        TreatmentRecommendation.getRecommendation('Unknown', loc).disease,
        isNot(loc.scanDiseaseHealthy),
      );
      expect(find.text(loc.preventiveMeasures), findsOneWidget);
      expect(find.text(loc.scanTreatHealthy.split('|').first), findsOneWidget);
      expect(find.text(loc.scanDiseaseHealthy), findsNothing);
    },
  );
}
