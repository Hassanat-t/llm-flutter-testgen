import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC15 - Register: show "Email is required" when email is empty',
      (WidgetTester tester) async {
    // Show the Register screen with no logged‑in user.
    await pumpApp(tester, const RegisterScreen());

    // Fill all required fields except the email.
    await tester.enterText(
        find.byKey(const Key('register_username')), 'testuser');
    await tester.enterText(
        find.byKey(const Key('register_first_name')), 'Test');
    await tester.enterText(
        find.byKey(const Key('register_last_name')), 'User');
    // Email field is intentionally left empty.

    await tester.enterText(
        find.byKey(const Key('register_password')), 'Password123');
    await tester.enterText(
        find.byKey(const Key('register_phone')), '1234567890');

    // Select a block from the dropdown.
    await tester.ensureVisible(find.byKey(const Key('register_block')));
    await tester.tap(find.byKey(const Key('register_block')));
    await tester.pumpAndSettle(); // open the dropdown
    await tester.tap(find.text('Bowlsant1').last);
    await tester.pumpAndSettle();

    // Select a room from the dropdown.
    await tester.ensureVisible(find.byKey(const Key('register_room')));
    await tester.tap(find.byKey(const Key('register_room')));
    await tester.pumpAndSettle(); // open the dropdown
    await tester.tap(find.text('B1-05').last);
    await tester.pumpAndSettle();

    // Tap the Register button.
    await tester.ensureVisible(find.byKey(const Key('register_button')));
    await tester.tap(find.byKey(const Key('register_button')));
    await tester.pumpAndSettle();

    // Verify that the validation message is shown.
    expect(find.text('Email is required'), findsOneWidget);
  });
}
