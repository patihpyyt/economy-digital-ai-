// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aplikasi_economy_digital_ai/main.dart';

void main() {
  testWidgets('uses Akatab as the application font', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const EconomyDigitalApp());

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme!.textTheme.bodyMedium!.fontFamily, 'Akatab');
  });

  testWidgets('opens onboarding before registration or login', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const EconomyDigitalApp());

    expect(find.text("Let's Get Started"), findsOneWidget);
    expect(find.text('Sign Up'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);

    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();

    expect(find.text('Username'), findsOneWidget);
    expect(find.byIcon(Icons.g_mobiledata_rounded), findsOneWidget);
  });

  testWidgets('onboarding sign-in opens the login form', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const EconomyDigitalApp());

    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('Forgot password?'), findsOneWidget);
    expect(find.text("Don't have an account? "), findsOneWidget);
    expect(find.byIcon(Icons.g_mobiledata_rounded), findsOneWidget);
  });
}
