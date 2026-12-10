import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC14 – Register: shows "Last Name is required" when last name is empty',
    (WidgetTester tester) async {
      // ----------------------------------------------------------------------
      // 1. Render the RegisterScreen (user is logged out, no auth needed)
      // ----------------------------------------------------------------------
      await pumpApp(tester, const RegisterScreen());

      // ----------------------------------------------------------------------
      // 2. Fill every required field except the Last Name field
      // ----------------------------------------------------------------------
      await tester.enterText(
        find.byKey(const Key('register_username')),
        'testuser',
      );
      await tester.enterText(
        find.byKey(const Key('register_first_name')),
        'John',
      );
      // NOTE: we intentionally skip the last name field here.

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

      // ----------------------------------------------------------------------
      // 3. Select a block (Bowlsant1) and a room (B1-01)
      // ----------------------------------------------------------------------
      // Open block dropdown
      await tester.tap(find.byKey(const Key('register_block')));
      await tester.pumpAndSettle();

      // Choose Bowlsant1
      await tester.tap(find.text('Bowlsant1').last);
      await tester.pumpAndSettle();

      // After selecting a block, the room dropdown becomes visible.
      // Open room dropdown
      await tester.tap(find.byKey(const Key('register_room')));
      await tester.pumpAndSettle();

      // Choose the first generated room (B1-01)
      await tester.tap(find.text('B1-01').first);
      await tester.pumpAndSettle();

      // ----------------------------------------------------------------------
      // 4. Tap the Register button
      // ----------------------------------------------------------------------
      // Ensure the button is visible (it may be below the fold)
      await tester.ensureVisible(find.byKey(const Key('register_button')));
      await tester.tap(find.byKey(const Key('register_button')));
      await tester.pumpAndSettle();

      // ----------------------------------------------------------------------
      // 5. Verify the validation error for the missing Last Name
      // ----------------------------------------------------------------------
      expect(find.text('Last Name is required'), findsOneWidget);
    },
  );
}
