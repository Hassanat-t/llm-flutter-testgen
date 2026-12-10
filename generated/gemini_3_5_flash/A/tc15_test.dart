import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('Registering without email shows "Email is required" validation error', (WidgetTester tester) async {
    await pumpApp(tester, const RegisterScreen());
    await tester.pumpAndSettle();

    final usernameField = find.byKey(const Key('register_username'));
    final firstNameField = find.byKey(const Key('register_first_name'));
    final lastNameField = find.byKey(const Key('register_last_name'));
    final passwordField = find.byKey(const Key('register_password'));
    final phoneField = find.byKey(const Key('register_phone'));
    final blockField = find.byKey(const Key('register_block'));
    final roomField = find.byKey(const Key('register_room'));
    final registerButton = find.byKey(const Key('register_button'));

    await tester.ensureVisible(usernameField);
    await tester.enterText(usernameField, 'johndoe');

    await tester.ensureVisible(firstNameField);
    await tester.enterText(firstNameField, 'John');

    await tester.ensureVisible(lastNameField);
    await tester.enterText(lastNameField, 'Doe');

    await tester.ensureVisible(passwordField);
    await tester.enterText(passwordField, 'password123');

    await tester.ensureVisible(phoneField);
    await tester.enterText(phoneField, '1234567890');

    await tester.ensureVisible(blockField);
    await tester.enterText(blockField, 'Bowlsant1');

    await tester.ensureVisible(roomField);
    await tester.enterText(roomField, 'B1-05');

    await tester.ensureVisible(registerButton);
    await tester.tap(registerButton);
    await tester.pumpAndSettle();

    expect(find.text('Email is required'), findsOneWidget);
  });
}
