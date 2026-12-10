import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC15 - Register without Email shows Email is required error',
      (WidgetTester tester) async {
    // Pump Register screen while user is logged out
    await pumpApp(tester, const RegisterScreen());

    // Fill Username
    final usernameField = find.byKey(const Key('register_username'));
    await tester.ensureVisible(usernameField);
    await tester.enterText(usernameField, 'johndoe');

    // Fill First Name
    final firstNameField = find.byKey(const Key('register_first_name'));
    await tester.ensureVisible(firstNameField);
    await tester.enterText(firstNameField, 'John');

    // Fill Last Name
    final lastNameField = find.byKey(const Key('register_last_name'));
    await tester.ensureVisible(lastNameField);
    await tester.enterText(lastNameField, 'Doe');

    // Leave Email field empty

    // Fill Password
    final passwordField = find.byKey(const Key('register_password'));
    await tester.ensureVisible(passwordField);
    await tester.enterText(passwordField, 'password123');

    // Fill Phone Number
    final phoneField = find.byKey(const Key('register_phone'));
    await tester.ensureVisible(phoneField);
    await tester.enterText(phoneField, '1234567890');

    // Select Block
    final blockDropdown = find.byKey(const Key('register_block'));
    await tester.ensureVisible(blockDropdown);
    await tester.tap(blockDropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bowlsant1').last);
    await tester.pumpAndSettle();

    // Select Room
    final roomDropdown = find.byKey(const Key('register_room'));
    await tester.ensureVisible(roomDropdown);
    await tester.tap(roomDropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('B1-01').last);
    await tester.pumpAndSettle();

    // Tap Register button
    final registerButton = find.byKey(const Key('register_button'));
    await tester.ensureVisible(registerButton);
    await tester.tap(registerButton);
    await tester.pumpAndSettle();

    // Verify validation error for Email
    expect(find.text('Email is required'), findsOneWidget);
  });
}
