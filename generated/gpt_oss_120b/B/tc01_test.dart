// test/generated/auth/login/tc01_login_validation_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC01 – Login screen shows validation errors when email and password are empty',
    (WidgetTester tester) async {
      // Build the LoginScreen inside the test harness.
      // No user is logged in, so we don't pass a user to pumpApp.
      await pumpApp(tester, const LoginScreen());

      // Tap the login button without entering any text.
      await tester.tap(find.byKey(const Key('login_button')));
      // Let the UI settle (validation runs synchronously, but we still pump).
      await tester.pumpAndSettle();

      // Expect the email required error message.
      expect(find.text('Email is required'), findsOneWidget);

      // Expect the password required error message.
      // Note: the validator returns the literal string "Passwordid required".
      expect(find.text('Passwordid required'), findsOneWidget);
    },
  );
}
