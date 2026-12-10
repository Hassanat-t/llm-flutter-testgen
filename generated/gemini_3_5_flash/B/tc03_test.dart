import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC03 - Login with empty email displays validation error', (WidgetTester tester) async {
    final env = await pumpApp(tester, const LoginScreen());

    // Enter a password but leave the email field empty
    await tester.enterText(find.byKey(const Key('login_password')), 'password123');

    // Tap the login button
    final loginButton = find.byKey(const Key('login_button'));
    await tester.ensureVisible(loginButton);
    await tester.tap(loginButton);
    await tester.pumpAndSettle();

    // Verify "Email is required" error message is displayed
    expect(find.text('Email is required'), findsOneWidget);

    // Verify no login attempt was made and current user is still null
    expect(env.auth.currentUser, isNull);
  });
}
