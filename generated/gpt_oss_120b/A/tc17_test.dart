import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC17 – Register screen shows error when phone number is missing',
      (WidgetTester tester) async {
    // Arrange: pump the RegisterScreen with no logged‑in user.
    await pumpApp(tester, const RegisterScreen());

    // Fill all required fields except the phone number.
    await tester.enterText(
        find.byKey(const Key('register_username')), 'testuser');
    await tester.enterText(
        find.byKey(const Key('register_first_name')), 'Test');
    await tester.enterText(
        find.byKey(const Key('register_last_name')), 'User');
    await tester.enterText(
        find.byKey(const Key('register_email')), 'test@example.com');
    await tester.enterText(
        find.byKey(const Key('register_password')), 'Password123');

    // Select a block (e.g., Bowlsant1).
    await tester.tap(find.byKey(const Key('register_block')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bowlsant1').last);
    await tester.pumpAndSettle();

    // Select a room (e.g., B1-05).
    await tester.tap(find.byKey(const Key('register_room')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('B1-05').last);
    await tester.pumpAndSettle();

    // Act: tap the Register button.
    await tester.ensureVisible(find.byKey(const Key('register_button')));
    await tester.tap(find.byKey(const Key('register_button')));
    await tester.pumpAndSettle();

    // Assert: the validation message for missing phone number is shown.
    expect(find.text('Phone Number is required'), findsOneWidget);
  });
}
