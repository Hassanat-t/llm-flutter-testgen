import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC17 - Fill every field except Phone Number, select block and room, tap Register shows "Phone Number is required"',
    (WidgetTester tester) async {
      await pumpApp(tester, const RegisterScreen());

      // Fill Username
      final usernameFinder = find.byKey(const Key('register_username'));
      await tester.ensureVisible(usernameFinder);
      await tester.enterText(usernameFinder, 'testuser');

      // Fill First Name
      final firstNameFinder = find.byKey(const Key('register_first_name'));
      await tester.ensureVisible(firstNameFinder);
      await tester.enterText(firstNameFinder, 'John');

      // Fill Last Name
      final lastNameFinder = find.byKey(const Key('register_last_name'));
      await tester.ensureVisible(lastNameFinder);
      await tester.enterText(lastNameFinder, 'Doe');

      // Fill Email
      final emailFinder = find.byKey(const Key('register_email'));
      await tester.ensureVisible(emailFinder);
      await tester.enterText(emailFinder, 'john.doe@example.com');

      // Fill Password
      final passwordFinder = find.byKey(const Key('register_password'));
      await tester.ensureVisible(passwordFinder);
      await tester.enterText(passwordFinder, 'password123');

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

      // Tap Register without filling Phone Number
      final registerButton = find.byKey(const Key('register_button'));
      await tester.ensureVisible(registerButton);
      await tester.tap(registerButton);
      await tester.pumpAndSettle();

      // Expect validation error message
      expect(find.text('Phone Number is required'), findsOneWidget);
    },
  );
}
