import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC15 – Register screen shows "Email is required" when email is omitted',
    (WidgetTester tester) async {
      // Show the RegisterScreen with no logged‑in user (logged out state)
      await pumpApp(tester, const RegisterScreen());

      // Fill all required fields except the email field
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
        find.byKey(const Key('register_password')),
        'Password123',
      );
      await tester.enterText(
        find.byKey(const Key('register_phone')),
        '1234567890',
      );

      // Select a block
      await tester.tap(find.byKey(const Key('register_block')));
      await tester.pumpAndSettle(); // wait for the dropdown menu to appear
      await tester.tap(find.text('Bowlsant1').first);
      await tester.pumpAndSettle();

      // Select a room (options are generated after block selection)
      await tester.tap(find.byKey(const Key('register_room')));
      await tester.pumpAndSettle();
      // The first room for Bowlsant1 is "B1-01"
      await tester.tap(find.text('B1-01').first);
      await tester.pumpAndSettle();

      // Tap the Register button
      await tester.ensureVisible(find.byKey(const Key('register_button')));
      await tester.tap(find.byKey(const Key('register_button')));
      await tester.pumpAndSettle();

      // Verify that the validation error for the missing email is shown
      expect(find.text('Email is required'), findsOneWidget);
    },
  );
}
