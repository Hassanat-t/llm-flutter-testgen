import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC01 - Leave Email and Password empty, tap Login shows validation errors', (WidgetTester tester) async {
    // 1. Pump the LoginScreen with no logged-in user
    await pumpApp(tester, const LoginScreen());

    // 2. Find the Login button
    final loginButton = find.byKey(const Key('login_button'));
    await tester.ensureVisible(loginButton);

    // 3. Tap Login without entering email or password
    await tester.tap(loginButton);
    await tester.pumpAndSettle();

    // 4. Verify validation error messages are displayed
    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Passwordid required'), findsOneWidget);
  });
}
