import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC13 – Register: shows "First Name is required" when first name is empty',
    (WidgetTester tester) async {
      // ----------------------------------------------------------------------
      // 1. Render the RegisterScreen inside the test harness (fake Firebase)
      // ----------------------------------------------------------------------
      await pumpApp(tester, const RegisterScreen());

      // ----------------------------------------------------------------------
      // 2. Fill all required fields except the First Name field
      // ----------------------------------------------------------------------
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

      // ----------------------------------------------------------------------
      // 3. Select a Block (Bowlsant1) from the dropdown
      // ----------------------------------------------------------------------
      await tester.ensureVisible(find.byKey(const Key('register_block')));
      await tester.tap(find.byKey(const Key('register_block')));
      await tester.pumpAndSettle(); // open the dropdown menu
      await tester.tap(find.text('Bowlsant1').last);
      await tester.pumpAndSettle();

      // ----------------------------------------------------------------------
      // 4. Select a Room (first one that appears) from the room dropdown
      // ----------------------------------------------------------------------
      await tester.ensureVisible(find.byKey(const Key('register_room')));
      await tester.tap(find.byKey(const Key('register_room')));
      await tester.pumpAndSettle(); // open the room menu
      // The room list is generated dynamically; pick the first visible entry.
      final roomFinder = find.byType(DropdownMenuItem<String>).first;
      await tester.tap(roomFinder);
      await tester.pumpAndSettle();

      // ----------------------------------------------------------------------
      // 5. Tap the Register button
      // ----------------------------------------------------------------------
      await tester.ensureVisible(find.byKey(const Key('register_button')));
      await tester.tap(find.byKey(const Key('register_button')));
      await tester.pump(); // trigger validation
      await tester.pumpAndSettle();

      // ----------------------------------------------------------------------
      // 6. Verify that the validation error for First Name is shown
      // ----------------------------------------------------------------------
      expect(find.text('First Name is required'), findsOneWidget);
    },
  );
}
