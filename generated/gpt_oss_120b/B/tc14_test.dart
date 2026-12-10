import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC14 – Register shows "Last Name is required" when last name is empty',
      (WidgetTester tester) async {
    // Build the Register screen with a logged‑out user (no user provided).
    await pumpApp(tester, const RegisterScreen());

    // Fill all required fields except the Last Name.
    await tester.enterText(
        find.byKey(const Key('register_username')), 'testuser');
    await tester.enterText(
        find.byKey(const Key('register_first_name')), 'John');
    await tester.enterText(
        find.byKey(const Key('register_email')), 'john@example.com');
    await tester.enterText(
        find.byKey(const Key('register_password')), 'Password123');
    await tester.enterText(
        find.byKey(const Key('register_phone')), '1234567890');

    // Select a block.
    await tester.tap(find.byKey(const Key('register_block')));
    await tester.pumpAndSettle(); // wait for the dropdown menu to appear.
    await tester.tap(find.text('Bowlsant1').last);
    await tester.pumpAndSettle(); // wait for UI to rebuild with room options.

    // Select a room (e.g., B1-01).
    await tester.tap(find.byKey(const Key('register_room')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('B1-01').last);
    await tester.pumpAndSettle();

    // Ensure the Register button is visible and tap it.
    await tester.ensureVisible(find.byKey(const Key('register_button')));
    await tester.tap(find.byKey(const Key('register_button')));
    await tester.pumpAndSettle(); // run validation and UI updates.

    // Verify that the validation error for the missing last name is shown.
    expect(find.text('Last Name is required'), findsOneWidget);
  });
}
