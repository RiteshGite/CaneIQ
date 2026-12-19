import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sugar_ai/screens/splash_screen.dart';

void main() {
  testWidgets('CaneIQ shows its launch screen', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SplashScreen()));
    expect(find.text('CaneIQ'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
  });
}
