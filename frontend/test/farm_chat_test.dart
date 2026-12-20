import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:sugar_ai/l10n/app_localizations.dart';
import 'package:sugar_ai/models/field_boundary.dart';
import 'package:sugar_ai/screens/ask_ai_screen.dart';
import 'package:sugar_ai/services/farm_chat.dart';

FarmReading farm(String name, num? moisture) => FarmReading(
  FieldBoundary(name: name, points: const [LatLng(19.912345, 73.731234)]),
  {'temperature': '23°C', 'humidity': '57%', 'root_moisture': moisture},
  const {'mean_ndvi': 0.54, 'observation_date': '2026-12-12'},
  const ['2026-12-20 16 to 29°C'],
);

class Demo extends FarmChat {
  Demo([this.fields]);
  final List<FarmReading>? fields;

  @override
  Future<List<FarmReading>> load({String? selected}) async =>
      fields ?? [farm('East', 0.33), farm('West', 0.16)];
}

void main() {
  test(
    'field facts include lowest valid reading, dated NDVI and active forecast without GPS',
    () {
      final text = FarmChat.instructions(
        [farm('East', 0.33), farm('West', 0.16), farm('Missing', -1)],
        'hi',
        [],
      );
      expect(text, contains('Selected field: "East"'));
      expect(text, contains('available fields: "West" · 16.0%'));
      expect(text, contains('NDVI 0.540 on 2026-12-12'));
      expect(text, contains('16 to 29°C'));
      expect(text, contains('Hindi'));
      expect(text, isNot(contains('19.912345')));
      expect(text, isNot(contains('-100')));
      expect(text, contains('unavailable'));
    },
  );

  test('missing forecast and no fields are supported and memory is short', () {
    expect(
      FarmChat.dailyForecast({
        'daily': {
          'time': ['now'],
        },
      }),
      isEmpty,
    );
    final text = FarmChat.instructions([], 'mr', [
      (question: 'old', answer: 'old reply'),
      (question: 'recent', answer: 'one'),
      (question: 'latest', answer: 'two'),
    ]);
    expect(text, contains('Marathi'));
    expect(text, contains('Saved fields: 0'));
    expect(text, isNot(contains('old reply')));
    expect(text, contains('recent'));
    expect(text, contains('latest'));
  });

  test(
    'bounded context keeps the selected field and minimum across a large farm',
    () {
      final text = FarmChat.instructions(
        [for (int i = 0; i < 200; i++) farm('Plot $i', i == 199 ? 0.12 : 0.32)],
        'en',
        [],
      );
      expect(text, contains('"Plot 0"'));
      expect(text, contains('"Plot 199" · 12.0%'));
      expect(text, contains('omitted'));
      expect(text.length, lessThan(2500));
    },
  );

  const channel = MethodChannel('in.caneiq.android/chat');
  Future<void> mount(
    WidgetTester tester,
    Future<Object?> Function(MethodCall) handler, {
    List<FarmReading>? fields,
  }) async {
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, handler);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: AskAiScreen(source: Demo(fields)),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('five general questions are available without field data', (
    tester,
  ) async {
    await mount(tester, (call) async => 'ready', fields: []);
    expect(find.byType(OutlinedButton), findsNWidgets(5));
    expect(find.text('How can I check soil moisture by hand?'), findsOneWidget);
    expect(
      find.text('Which field has the lowest soil moisture?'),
      findsNothing,
    );
    expect(find.text('What does my last NDVI reading mean?'), findsNothing);
  });

  testWidgets('one field has no comparison question', (tester) async {
    await mount(tester, (call) async => 'ready', fields: [farm('East', 0.3)]);
    expect(find.byType(OutlinedButton), findsNWidgets(8));
    expect(
      find.text('Which field has the lowest soil moisture?'),
      findsNothing,
    );
  });

  testWidgets('tapping a field question shows progress until the first word', (
    tester,
  ) async {
    final pending = Completer<void>();
    const question = 'How much moisture is in this field’s soil?';
    String? sent;
    await mount(tester, (call) async {
      if (call.method == 'status') return 'ready';
      if (call.method == 'ask') {
        sent = call.arguments['question'] as String;
        await pending.future;
        throw PlatformException(code: 'cancelled');
      }
      return null;
    });
    expect(find.byType(OutlinedButton), findsNWidgets(9));
    await tester.tap(find.text(question));
    await tester.pump();
    expect(sent, question);
    expect(find.text('Preparing your answer…'), findsOneWidget);
    pending.complete();
    await tester.pumpAndSettle();
    expect(find.text('Preparing your answer…'), findsNothing);
    expect(find.byType(OutlinedButton), findsNWidgets(9));
  });

  testWidgets('download needs a tap, supports resume and reports failure', (
    tester,
  ) async {
    var downloads = 0;
    await mount(tester, (call) async {
      if (call.method == 'status') return 'partial';
      if (call.method == 'download') {
        downloads++;
        throw PlatformException(code: 'download');
      }
      return null;
    });
    expect(downloads, 0);
    await tester.tap(find.textContaining('Resume download'));
    await tester.pumpAndSettle();
    expect(downloads, 1);
    expect(find.textContaining('Download failed'), findsOneWidget);
  });

  testWidgets('streamed reply and previous turn reach the local channel', (
    tester,
  ) async {
    final requests = <Map>[];
    await mount(tester, (call) async {
      if (call.method == 'status') return 'ready';
      if (call.method == 'ask') {
        requests.add(call.arguments as Map);
        for (final text in ['West', ' field']) {
          await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
            channel.name,
            channel.codec.encodeMethodCall(MethodCall('token', text)),
            (_) {},
          );
        }
      }
      return null;
    });
    for (final q in ['Which field?', 'Why?']) {
      await tester.enterText(find.byType(TextField), q);
      await tester.tap(find.byIcon(Icons.send));
      await tester.pumpAndSettle();
    }
    expect(find.text('West field'), findsNWidgets(2));
    expect(requests.last['system'], contains('Previous reply: West field'));
    expect(requests.last['question'], 'Why?');
  });
}
