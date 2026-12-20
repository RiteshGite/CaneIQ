import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:latlong2/latlong.dart';
import 'package:sugar_ai/l10n/app_localizations.dart';
import 'package:sugar_ai/models/field_boundary.dart';
import 'package:sugar_ai/screens/field_selector.dart';
import 'package:sugar_ai/services/farm_location.dart';
import 'package:sugar_ai/services/local_field_storage_service.dart';

FieldBoundary plot(String id, int day) => FieldBoundary(
  id: id,
  name: 'Cane',
  createdAt: DateTime(2026, 1, day),
  points: [
    LatLng(18, 72.0 + day),
    LatLng(19, 73.0 + day),
    LatLng(17, 71.0 + day),
  ],
);

void main() {
  final first = plot('first', 1);
  final second = plot('second', 2);
  final storage = LocalFieldStorageService();
  const data = {
    'mean_ndvi': 0.63,
    'status': 'Healthy',
    'observation_date': '2026-12-17',
  };

  group('dashboard', () {
    setUp(() async {
      final dir = await Directory.systemTemp.createTemp('caneiq_dashboard');
      Hive.init(dir.path);
      addTearDown(() async {
        await Hive.close();
        await dir.delete(recursive: true);
      });
      await storage.saveField(first);
      await storage.saveField(second);
    });

    test('selection drives weather across reopening and removal', () async {
      expect((await storage.dashboardFields()).first.id, second.id);
      await storage.dashboardFields(select: first.id);
      await Hive.close();
      final fields = await storage.dashboardFields();
      expect(fields.first.id, first.id);
      expect(await weatherLocation(fields), first.center);
      expect((await storage.getAllFields()).first.id, second.id);
      await storage.deleteField(first.id);
      expect(
        await weatherLocation(await storage.dashboardFields()),
        second.center,
      );
      await storage.deleteField(second.id);
      expect(await storage.dashboardFields(), isEmpty);
    });

    test(
      'saved observation is scoped to field and project and survives a failed refresh',
      () async {
        await storage.analyze(
          'a',
          first.id,
          () async => {...data, 'token': 'discard'},
        );
        await Hive.close();
        await storage.dashboardFields();
        expect(storage.lastAnalysis('a', first.id), data);
        expect(storage.lastAnalysis('b', first.id), isNull);
        expect(storage.lastAnalysis('a', second.id), isNull);
        await expectLater(
          storage.analyze(
            'a',
            first.id,
            () async => throw StateError('offline'),
          ),
          throwsStateError,
        );
        expect(storage.lastAnalysis('a', first.id), data);
        await storage.clearAnalyses();
        expect(storage.lastAnalysis('a', first.id), isNull);
      },
    );

    test(
      'returning to a field uses one request and deletion prevents late writes',
      () async {
        final result = Completer<Map<String, dynamic>>();
        final task = storage.analyze('a', first.id, () => result.future);
        expect(storage.pendingAnalysis('a', first.id), same(task));
        expect(
          storage.analyze('a', first.id, () => fail('asked Google twice')),
          same(task),
        );
        await storage.deleteField(first.id);
        result.complete(data);
        await task;
        expect(storage.lastAnalysis('a', first.id), isNull);
      },
    );
  });

  testWidgets('same-name fields have coordinates and switch by ID', (
    tester,
  ) async {
    String? id;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: FieldSelector(
            fields: [first, second],
            onSelected: (value) => id = value,
          ),
        ),
      ),
    );
    await tester.tap(find.byIcon(Icons.expand_more));
    await tester.pumpAndSettle();
    expect(find.text('18.00000, 74.00000'), findsOneWidget);
    await tester.tap(find.byKey(ValueKey(second.id)));
    await tester.pumpAndSettle();
    expect(id, second.id);
  });
}
