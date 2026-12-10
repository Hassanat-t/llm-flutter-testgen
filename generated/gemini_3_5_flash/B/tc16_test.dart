import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC16 - Register fails when Password is empty', (WidgetTester tester) async {
    await pumpApp(tester, const RegisterScreen());

    final usernameField = find.byKey(const Key('register_username'));
    final firstNameField = find.byKey(const Key('register_first_name'));
    final lastNameField = find.byKey(const Key('register_last_name'));
    final emailField = find.byKey(const Key('register_email'));
    final phoneField = find.byKey(const Key('register_phone'));
    final blockDropdown = find.byKey(const Key('register_block'));
    final roomDropdown = find.byKey(const Key('register_room'));
    final registerButton = find.byKey(const Key('register_button'));

    // Fill Username
    await tester.ensureVisible(usernameField);
    await tester.enterText(usernameField, 'johndoe');

    // Fill First Name
    await tester.ensureVisible(firstNameField);
    await tester.enterText(firstNameField, 'John');

    // Fill Last Name
    await tester.ensureVisible(lastNameField);
    await tester.enterText(lastNameField, 'Doe');

    // Fill Email
    await tester.ensureVisible(emailField);
    await tester.enterText(emailField, 'john@example.com');

    // Leave Password empty

    // Fill Phone Number
    await tester.ensureVisible(phoneField);
    await tester.enterText(phoneField, '1234567890');

    // Select Block
    await tester.ensureVisible(blockDropdown);
    await tester.tap(blockDropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bowlsant1').last);
    await tester.pumpAndSettle();

    // Select Room
    await tester.ensureVisible(roomDropdown);
    await tester.tap(roomDropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('B1-01').last);
    await tester.pumpAndSettle();

    // Tap Register button
    await tester.ensureVisible(registerButton);
    await tester.tap(registerButton);
    await tester.pumpAndSettle();

    // Assert validation message
    expect(find.text('Password is required'), findsOneWidget);
  });
}
