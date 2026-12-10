import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC18 Register: shows error when block and room are not selected',
    (WidgetTester tester) async {
      // Preconditions: user is logged out
      await pumpApp(tester, const RegisterScreen(), user: null);

      // Fill all required text fields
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

      // Ensure the Register button is visible (forms may be scrollable)
      await tester.ensureVisible(find.byKey(const Key('register_button')));

      // Tap the Register button without selecting block or room
      await tester.tap(find.byKey(const Key('register_button')));
      await tester.pumpAndSettle();

      // Expected result: validation message appears
      expect(
        find.text('Please select both block and room'),
        findsOneWidget,
      );
    },
  );
}
