import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import '../../../helpers/pump_app.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';

void main() {
  testWidgets(
    'TC02: Login shows "Password is required" when password field is empty',
    (WidgetTester tester) async {
      // Arrange: show the LoginScreen with the test environment.
      await pumpApp(tester, const LoginScreen());

      // Act: fill in a valid email, leave password empty, and tap the login button.
      await tester.enterText(
        find.byKey(const Key('login_email')),
        'student@example.com',
      );

      // Ensure the password field is empty (it starts empty, but we clear it just in case).
      await tester.enterText(find.byKey(const Key('login_password')), '');

      await tester.tap(find.byKey(const Key('login_button')));
      await tester.pumpAndSettle();

      // Assert: the validation error for the password field is displayed.
      expect(find.text('Password is required'), findsOneWidget);
    },
  );
}
