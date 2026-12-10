import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC15 – Register screen shows "Email is required" when email is empty',
      (WidgetTester tester) async {
    // Build the RegisterScreen inside the test app environment.
    // No user is logged in (pre‑condition: logged out).
    await pumpApp(tester, const RegisterScreen());

    // Fill all required fields except the email.
    await tester.enterText(
        find.byKey(const Key('register_username')), 'testuser');
    await tester.enterText(
        find.byKey(const Key('register_first_name')), 'Test');
    await tester.enterText(
        find.byKey(const Key('register_last_name')), 'User');
    await tester.enterText(
        find.byKey(const Key('register_password')), 'Password123');
    await tester.enterText(
        find.byKey(const Key('register_phone')), '1234567890');

    // Select a block.
    await tester.ensureVisible(find.byKey(const Key('register_block')));
    await tester.tap(find.byKey(const Key('register_block')));
    await tester.pumpAndSettle(); // open the dropdown menu
    await tester.tap(find.text('Bowlsant1').last);
    await tester.pumpAndSettle(); // close the dropdown and rebuild

    // Select a room (first room generated for Bowlsant1 is B1-01).
    await tester.ensureVisible(find.byKey(const Key('register_room')));
    await tester.tap(find.byKey(const Key('register_room')));
    await tester.pumpAndSettle(); // open the room dropdown
    await tester.tap(find.text('B1-01').last);
    await tester.pumpAndSettle(); // close the dropdown

    // Tap the Register button.
    await tester.ensureVisible(find.byKey(const Key('register_button')));
    await tester.tap(find.byKey(const Key('register_button')));
    await tester.pumpAndSettle(); // run validation and rebuild UI

    // Verify that the email validator error is shown.
    expect(find.text('Email is required'), findsOneWidget);
  });
}
