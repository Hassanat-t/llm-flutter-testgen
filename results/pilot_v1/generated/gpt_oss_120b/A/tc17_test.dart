import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/helpers/pump_app.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';

void main() {
  testWidgets('TC17 – Register shows "Phone Number is required" when phone is omitted',
      (WidgetTester tester) async {
    // Arrange: show the Register screen with no logged‑in user.
    await pumpApp(tester, const RegisterScreen());

    // Fill all required fields except the phone number.
    await tester.enterText(
        find.byKey(const Key('register_username')), 'newuser');
    await tester.enterText(
        find.byKey(const Key('register_first_name')), 'John');
    await tester.enterText(
        find.byKey(const Key('register_last_name')), 'Doe');
    await tester.enterText(
        find.byKey(const Key('register_email')), 'john@example.com');
    await tester.enterText(
        find.byKey(const Key('register_password')), 'Password123');

    // Select a block (dropdown).
    await tester.ensureVisible(find.byKey(const Key('register_block')));
    await tester.tap(find.byKey(const Key('register_block')));
    await tester.pumpAndSettle();
    // Choose a block value – adjust the text to match the actual options.
    await tester.tap(find.text('Bowlsant1').last);
    await tester.pumpAndSettle();

    // Select a room (dropdown).
    await tester.ensureVisible(find.byKey(const Key('register_room')));
    await tester.tap(find.byKey(const Key('register_room')));
    await tester.pumpAndSettle();
    // Choose a room value – adjust the text to match the actual options.
    await tester.tap(find.text('B1-05').last);
    await tester.pumpAndSettle();

    // Submit the form.
    await tester.ensureVisible(find.byKey(const Key('register_button')));
    await tester.tap(find.byKey(const Key('register_button')));
    await tester.pumpAndSettle();

    // Assert: the validation error for missing phone number is shown.
    expect(find.text('Phone Number is required'), findsOneWidget);
  });
}
