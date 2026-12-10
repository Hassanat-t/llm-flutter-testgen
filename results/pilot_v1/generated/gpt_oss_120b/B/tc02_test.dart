import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';
import '../../../helpers/pump_app.dart';
import 'package:newhms/models/user_model.dart';

void main() {
  testWidgets(
    'TC02 - Login: leave password empty shows validation error',
    (WidgetTester tester) async {
      // -------------------------------------------------
      // Arrange – render the LoginScreen with a logged‑out user
      // -------------------------------------------------
      // `testStudent` is a ready‑made UserModel provided by the test helpers.
      await pumpApp(tester, const LoginScreen(), user: testStudent);

      // -------------------------------------------------
      // Act – fill only the email field and tap the login button
      // -------------------------------------------------
      final emailField = find.byKey(const Key('login_email'));
      final passwordField = find.byKey(const Key('login_password'));
      final loginButton = find.byKey(const Key('login_button'));

      // Enter a valid email
      await tester.enterText(emailField, 'student@example.com');

      // Ensure the password field stays empty (default state)
      expect(tester.widget<TextFormField>(passwordField).controller?.text, isEmpty);

      // Tap the login button
      await tester.ensureVisible(loginButton);
      await tester.tap(loginButton);
      await tester.pumpAndSettle();

      // -------------------------------------------------
      // Assert – the password validator error is displayed
      // -------------------------------------------------
      // The validator in the source returns the exact string
      // "Passwordid required". We check for that text.
      expect(find.text('Passwordid required'), findsOneWidget);
    },
  );
}
