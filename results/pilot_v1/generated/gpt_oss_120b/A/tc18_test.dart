import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC18: Register without selecting block and room shows error message',
    (WidgetTester tester) async {
      // Preconditions: user is logged out, so we don't pass a user to pumpApp.
      await pumpApp(tester, const RegisterScreen());

      // Fill all required text fields.
      await tester.enterText(
        find.byKey(const Key('register_username')),
        'testuser',
      );
      await tester.enterText(
        find.byKey(const Key('register_first_name')),
        'Test',
      );
      await tester.enterText(
        find.byKey(const Key('register_last_name')),
        'User',
      );
      await tester.enterText(
        find.byKey(const Key('register_email')),
        'test@example.com',
      );
      await tester.enterText(
        find.byKey(const Key('register_password')),
        'Password123',
      );
      await tester.enterText(
        find.byKey(const Key('register_phone')),
        '1234567890',
      );

      // Do NOT select a block or a room – leave the dropdowns at their default state.

      // Tap the Register button.
      final registerButton = find.byKey(const Key('register_button'));
      await tester.ensureVisible(registerButton);
      await tester.tap(registerButton);
      await tester.pumpAndSettle();

      // Verify the expected error message is shown.
      expect(
        find.text('Please select both block and room'),
        findsOneWidget,
      );
    },
  );
}
