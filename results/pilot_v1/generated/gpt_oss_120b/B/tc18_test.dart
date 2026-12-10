import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC18 – Register without selecting block and room shows error SnackBar',
    (WidgetTester tester) async {
      // Arrange: show the Register screen with a fake Firebase environment.
      await pumpApp(tester, const RegisterScreen());

      // Act: fill every required text field.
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

      // Ensure the Register button is visible (the form may be scrollable).
      await tester.ensureVisible(find.byKey(const Key('register_button')));
      await tester.tap(find.byKey(const Key('register_button')));

      // Wait for async UI updates (SnackBar, etc.).
      await tester.pumpAndSettle();

      // Assert: the expected SnackBar message is shown.
      expect(find.text('Please select both block and room'), findsOneWidget);
    },
  );
}
