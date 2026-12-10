// test/generated/auth/register/tc12_register_username_required_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC12 – Register shows "Username is required" when username is empty',
      (WidgetTester tester) async {
    // Show the Register screen with no logged‑in user.
    await pumpApp(tester, const RegisterScreen());

    // Fill all required fields except the username.
    await tester.enterText(find.byKey(const Key('register_email')), 'student@example.com');
    await tester.enterText(find.byKey(const Key('register_password')), 'Password123!');
    await tester.enterText(find.byKey(const Key('register_first_name')), 'John');
    await tester.enterText(find.byKey(const Key('register_last_name')), 'Doe');
    await tester.enterText(find.byKey(const Key('register_phone')), '0123456789');

    // Select a block from the dropdown.
    final blockFinder = find.byKey(const Key('register_block'));
    await tester.ensureVisible(blockFinder);
    await tester.tap(blockFinder);
    await tester.pumpAndSettle(); // open the dropdown
    await tester.tap(find.text('Bowlsant1').last); // choose a block (example)
    await tester.pumpAndSettle();

    // Select a room from the dropdown.
    final roomFinder = find.byKey(const Key('register_room'));
    await tester.ensureVisible(roomFinder);
    await tester.tap(roomFinder);
    await tester.pumpAndSettle(); // open the dropdown
    await tester.tap(find.text('B1-05').last); // choose a room (example)
    await tester.pumpAndSettle();

    // Tap the Register button.
    final registerButton = find.byKey(const Key('register_button'));
    await tester.ensureVisible(registerButton);
    await tester.tap(registerButton);
    await tester.pumpAndSettle();

    // Verify that the validation message is shown.
    expect(find.text('Username is required'), findsOneWidget);
  });
}
