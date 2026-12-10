import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC01: Login screen shows validation errors when Email and Password are empty',
    (WidgetTester tester) async {
      // Arrange: render the LoginScreen with a fake Firebase environment.
      await pumpApp(tester, const LoginScreen());

      // Act: locate the widgets and tap the login button without entering any text.
      final emailField = find.byKey(const Key('login_email'));
      final passwordField = find.byKey(const Key('login_password'));
      final loginButton = find.byKey(const Key('login_button'));

      // Ensure the fields and button are present.
      expect(emailField, findsOneWidget);
      expect(passwordField, findsOneWidget);
      expect(loginButton, findsOneWidget);

      // Tap the login button.
      await tester.tap(loginButton);
      // Let any async validation logic settle.
      await tester.pumpAndSettle();

      // Assert: validation error messages are displayed.
      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
    },
  );
}
