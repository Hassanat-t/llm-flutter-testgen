import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import '../../../helpers/pump_app.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';

void main() {
  testWidgets(
    'TC02: Login shows "Password is required" when password field is empty',
    (WidgetTester tester) async {
      // Arrange: show the LoginScreen with no logged‑in user.
      await pumpApp(tester, const LoginScreen(), user: null);

      // Act: fill in a valid email, leave password empty, and tap Login.
      await tester.enterText(
        find.byKey(const Key('login_email')),
        'student@example.com',
      );
      await tester.enterText(
        find.byKey(const Key('login_password')),
        '',
      );
      await tester.tap(find.byKey(const Key('login_button')));
      await tester.pumpAndSettle();

      // Assert: the validation message is displayed under the password field.
      expect(find.text('Password is required'), findsOneWidget);
    },
  );
}
