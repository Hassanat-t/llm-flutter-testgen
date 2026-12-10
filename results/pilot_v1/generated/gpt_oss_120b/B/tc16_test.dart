import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC16 – Register shows "Password is required" when password is omitted',
    (WidgetTester tester) async {
      // ------------------------------------------------------------
      // 1. Render the RegisterScreen (user is logged out)
      // ------------------------------------------------------------
      await pumpApp(tester, const RegisterScreen());

      // ------------------------------------------------------------
      // 2. Fill every required field except the password
      // ------------------------------------------------------------
      await tester.enterText(
        find.byKey(const Key('register_username')),
        'johnDoe',
      );
      await tester.enterText(
        find.byKey(const Key('register_first_name')),
        'John',
      );
      await tester.enterText(
        find.byKey(const Key('register_last_name')),
        'Doe',
      );
      await tester.enterText(
        find.byKey(const Key('register_email')),
        'john@example.com',
      );
      await tester.enterText(
        find.byKey(const Key('register_phone')),
        '1234567890',
      );

      // ------------------------------------------------------------
      // 3. Select a block
      // ------------------------------------------------------------
      await tester.tap(find.byKey(const Key('register_block')));
      await tester.pumpAndSettle(); // open the dropdown menu
      await tester.tap(find.text('Bowlsant1').last);
      await tester.pumpAndSettle();

      // ------------------------------------------------------------
      // 4. Select a room (room list depends on the chosen block)
      // ------------------------------------------------------------
      await tester.tap(find.byKey(const Key('register_room')));
      await tester.pumpAndSettle(); // open the room dropdown
      // first room for Bowlsant1 is B1-01
      await tester.tap(find.text('B1-01').last);
      await tester.pumpAndSettle();

      // ------------------------------------------------------------
      // 5. Tap the Register button
      // ------------------------------------------------------------
      await tester.ensureVisible(find.byKey(const Key('register_button')));
      await tester.tap(find.byKey(const Key('register_button')));
      await tester.pumpAndSettle();

      // ------------------------------------------------------------
      // 6. Verify the validation error is shown
      // ------------------------------------------------------------
      expect(find.text('Password is required'), findsOneWidget);
    },
  );
}
