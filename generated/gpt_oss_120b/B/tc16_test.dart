import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC16 – Register screen shows "Password is required" when password is empty',
    (WidgetTester tester) async {
      // Render the RegisterScreen with no logged‑in user.
      await pumpApp(tester, const RegisterScreen());

      // Fill all required fields except the password.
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
        find.byKey(const Key('register_phone')),
        '1234567890',
      );

      // Select a block.
      await tester.tap(find.byKey(const Key('register_block')));
      await tester.pumpAndSettle(); // open the dropdown overlay
      await tester.tap(find.text('Bowlsant1').last);
      await tester.pumpAndSettle(); // block selection updates UI

      // Select a room (now visible after block selection).
      await tester.ensureVisible(find.byKey(const Key('register_room')));
      await tester.tap(find.byKey(const Key('register_room')));
      await tester.pumpAndSettle(); // open room dropdown
      // Choose the first generated room (e.g., B1-01).
      await tester.tap(find.text('B1-01').first);
      await tester.pumpAndSettle();

      // Tap the Register button.
      await tester.tap(find.byKey(const Key('register_button')));
      await tester.pump(); // start form validation
      await tester.pumpAndSettle();

      // Verify that the password validator error is shown.
      expect(find.text('Password is required'), findsOneWidget);
    },
  );
}
