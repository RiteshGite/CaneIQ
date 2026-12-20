import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sugar_ai/screens/about_screen.dart';

void main() {
  testWidgets(
    'About shows the installed build and a copyable guide without a browser',
    (tester) async {
      const link = 'https://github.com/RiteshGite/CaneIQ/blob/main/farmer.md';
      const channel = MethodChannel('plugins.flutter.io/url_launcher');
      final messenger = tester.binding.defaultBinaryMessenger;
      final urls = <String>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        urls.add(call.arguments['url'] as String);
        return urls.length == 1;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      PackageInfo.setMockInitialValues(
        appName: 'CaneIQ',
        packageName: 'in.caneiq.android',
        version: '2.0.3',
        buildNumber: '42',
        buildSignature: '',
      );
      await tester.pumpWidget(const MaterialApp(home: AboutScreen()));
      await tester.pumpAndSettle();
      expect(find.text('CaneIQ 2.0.3 (42)'), findsOneWidget);
      await tester.tap(find.text('Farmer guide (English)'));
      await tester.pumpAndSettle();
      expect(urls, [link]);
      expect(find.byType(AlertDialog), findsNothing);
      await tester.tap(find.text('Farmer guide (English)'));
      await tester.pumpAndSettle();
      expect(urls, [link, link]);
      expect(
        tester.widget<SelectableText>(find.byType(SelectableText)).data,
        link,
      );
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
    },
  );
}
