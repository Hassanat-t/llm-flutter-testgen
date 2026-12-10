import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import '../../../helpers/pump_app.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';

void main() {
  testWidgets(
    'TC14: Register shows "Last Name is required" when the last name field is empty',
    (WidgetTester tester) async {
      // The user is logged out, so we don't pass any user to pumpApp.
      await pumpApp(tester, const RegisterScreen());

      // Fill out every required field except Last Name.
      await tester.enterText(
        find.byKey(const Key('register_username')),
        'testuser',
      );
      await tester.enterText(
        find.byKey(const Key('register_first_name')),
        'John',
      );
      // Last Name intentionally left empty.

      await tester.enterText(
        find.byKey(const Key('register_email')),
        'john@example.com',
      );
      await tester.enterText(
        find.byKey(const Key('register_password')),
        'Password123',
      );
      await tester.enterText(
        find.byKey(const Key('register_phone')),
        '1234567890',
      );

      // Select a block from the dropdown.
      await tester.tap(find.byKey(const Key('register_block')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bowlsant1').last);
      await tester.pumpAndSettle();

      // Select a room from the dropdown (ensure it is visible first).
      await tester.ensureVisible(find.byKey(const Key('register_room')));
      await tester.tap(find.byKey(const Key('register_room')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('B1-05').last);
      await tester.pumpAndSettle();

      // Submit the registration form.
      await tester.tap(find.byKey(const Key('register_button')));
      await tester.pumpAndSettle();

      // Verify that the validation message is shown.
      expect(find.text('Last Name is required'), findsOneWidget);
    },
  );
}
