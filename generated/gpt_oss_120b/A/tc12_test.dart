import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import '../../../helpers/pump_app.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';

void main() {
  testWidgets('TC12 – Register screen shows "Username is required" error',
      (WidgetTester tester) async {
    // Show the Register screen. No user is logged in, so we don't pass a user.
    await pumpApp(tester, const RegisterScreen());

    // Fill in every required field **except** the username.
    await tester.enterText(
        find.byKey(const Key('register_first_name')), 'John');
    await tester.enterText(
        find.byKey(const Key('register_last_name')), 'Doe');
    await tester.enterText(
        find.byKey(const Key('register_email')), 'john.doe@example.com');
    await tester.enterText(
        find.byKey(const Key('register_password')), 'Password123');
    await tester.enterText(
        find.byKey(const Key('register_phone')), '1234567890');
    await tester.enterText(
        find.byKey(const Key('register_block')), 'Bowlsant1');
    await tester.enterText(
        find.byKey(const Key('register_room')), 'B1-05');

    // Ensure the Register button is visible (forms may be scrollable).
    await tester.ensureVisible(find.byKey(const Key('register_button')));

    // Tap the Register button.
    await tester.tap(find.byKey(const Key('register_button')));
    await tester.pumpAndSettle();

    // Verify that the validation error for the missing username appears.
    expect(find.text('Username is required'), findsOneWidget);
  });
}
