import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC03: Leave Email empty, enter a password, tap Login shows "Email is required"', (WidgetTester tester) async {
    await pumpApp(tester, const LoginScreen());

    final passwordField = find.byKey(const Key('login_password'));
    final loginButton = find.byKey(const Key('login_button'));

    await tester.ensureVisible(passwordField);
    await tester.enterText(passwordField, 'password123');

    await tester.ensureVisible(loginButton);
    await tester.tap(loginButton);
    await tester.pumpAndSettle();

    expect(find.text('Email is required'), findsOneWidget);
  });
}
