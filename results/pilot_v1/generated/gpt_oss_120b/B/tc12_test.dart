import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC12 – Register shows "Username is required" when username is empty',
    (WidgetTester tester) async {
      // ------------------------------------------------------------
      // 1. Render the RegisterScreen (user is logged out)
      // ------------------------------------------------------------
      await pumpApp(tester, const RegisterScreen());

      // ------------------------------------------------------------
      // 2. Fill every required field **except** the username
      // ------------------------------------------------------------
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
        'john.doe@example.com',
      );
      await tester.enterText(
        find.byKey(const Key('register_password')),
        'Password123',
      );
      await tester.enterText(
        find.byKey(const Key('register_phone')),
        '1234567890',
      );

      // ------------------------------------------------------------
      // 3. Select a block
      // ------------------------------------------------------------
      await tester.ensureVisible(find.byKey(const Key('register_block')));
      await tester.tap(find.byKey(const Key('register_block')));
      await tester.pumpAndSettle(); // open dropdown
      await tester.tap(find.text('Bowlsant1').first);
      await tester.pumpAndSettle();

      // ------------------------------------------------------------
      // 4. Select a room (first one that appears)
      // ------------------------------------------------------------
      await tester.ensureVisible(find.byKey(const Key('register_room')));
      await tester.tap(find.byKey(const Key('register_room')));
      await tester.pumpAndSettle(); // open dropdown
      // After selecting Bowlsant1 the first room is "B1-01"
      await tester.tap(find.text('B1-01').first);
      await tester.pumpAndSettle();

      // ------------------------------------------------------------
      // 5. Tap the Register button
      // ------------------------------------------------------------
      await tester.ensureVisible(find.byKey(const Key('register_button')));
      await tester.tap(find.byKey(const Key('register_button')));
      await tester.pump(); // start validation
      await tester.pumpAndSettle();

      // ------------------------------------------------------------
      // 6. Verify the validation error is shown
      // ------------------------------------------------------------
      expect(find.text('Username is required'), findsOneWidget);
    },
  );
}
