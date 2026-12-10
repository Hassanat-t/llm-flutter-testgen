import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
      'TC17 - Register shows "Phone Number is required" when phone is empty',
      (WidgetTester tester) async {
    // Pump the RegisterScreen inside the fake Firebase environment.
    await pumpApp(tester, const RegisterScreen());

    // Fill every field except the phone number.
    await tester.enterText(
        find.byKey(const Key('register_username')), 'testuser');
    await tester.enterText(
        find.byKey(const Key('register_first_name')), 'John');
    await tester.enterText(
        find.byKey(const Key('register_last_name')), 'Doe');
    await tester.enterText(
        find.byKey(const Key('register_email')), 'john.doe@example.com');
    await tester.enterText(
        find.byKey(const Key('register_password')), 'Password123');

    // Select a block.
    await tester.tap(find.byKey(const Key('register_block')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bowlsant1').last);
    await tester.pumpAndSettle();

    // Select a room (first generated option after block selection).
    await tester.tap(find.byKey(const Key('register_room')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('B1-01').first);
    await tester.pumpAndSettle();

    // Tap the Register button.
    final registerBtn = find.byKey(const Key('register_button'));
    await tester.ensureVisible(registerBtn);
    await tester.tap(registerBtn);
    await tester.pumpAndSettle();

    // Verify that the phone‑number validation message appears.
    expect(find.text('Phone Number is required'), findsOneWidget);
  });
}
