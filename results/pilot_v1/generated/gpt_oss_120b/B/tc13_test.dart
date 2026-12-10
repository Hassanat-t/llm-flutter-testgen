import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC13 – Register: shows "First Name is required" when first name is empty',
    (WidgetTester tester) async {
      // Show the Register screen. No user is logged in, so we don't pass a user.
      await pumpApp(tester, const RegisterScreen());

      // Fill all required fields except First Name.
      await tester.enterText(
        find.byKey(const Key('register_username')),
        'testuser',
      );
      await tester.enterText(
        find.byKey(const Key('register_last_name')),
        'Doe',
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

      // Select a block.
      await tester.ensureVisible(find.byKey(const Key('register_block')));
      await tester.tap(find.byKey(const Key('register_block')));
      await tester.pumpAndSettle(); // open the dropdown menu
      await tester.tap(find.text('Bowlsant1').first);
      await tester.pumpAndSettle();

      // Select a room (the list is generated after block selection).
      await tester.ensureVisible(find.byKey(const Key('register_room')));
      await tester.tap(find.byKey(const Key('register_room')));
      await tester.pumpAndSettle(); // open the room dropdown
      // Choose the first room option (e.g., B1-01).
      await tester.tap(find.text('B1-01').first);
      await tester.pumpAndSettle();

      // Tap the Register button.
      await tester.ensureVisible(find.byKey(const Key('register_button')));
      await tester.tap(find.byKey(const Key('register_button')));
      await tester.pumpAndSettle();

      // Verify that the validation error for the missing first name is shown.
      expect(find.text('First Name is required'), findsOneWidget);
    },
  );
}
