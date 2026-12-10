import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC03 - Leave email empty shows Email is required error', (WidgetTester tester) async {
    // 1. Pump the Login screen with no logged in user
    await pumpApp(tester, const LoginScreen());

    // 2. Enter password into the password field while leaving email empty
    final passwordField = find.byKey(const Key('login_password'));
    await tester.enterText(passwordField, 'password123');

    // 3. Tap the Login button
    final loginButton = find.byKey(const Key('login_button'));
    await tester.ensureVisible(loginButton);
    await tester.tap(loginButton);
    await tester.pumpAndSettle();

    // 4. Verify validation error message is shown
    expect(find.text('Email is required'), findsOneWidget);
  });
}
