import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('Validation error shown when registering without selecting block or room', (WidgetTester tester) async {
    await pumpApp(tester, const RegisterScreen());

    final usernameField = find.byKey(const Key('register_username'));
    final firstNameField = find.byKey(const Key('register_first_name'));
    final lastNameField = find.byKey(const Key('register_last_name'));
    final emailField = find.byKey(const Key('register_email'));
    final passwordField = find.byKey(const Key('register_password'));
    final phoneField = find.byKey(const Key('register_phone'));
    final registerBtn = find.byKey(const Key('register_button'));

    await tester.enterText(usernameField, 'johndoe');
    await tester.enterText(firstNameField, 'John');
    await tester.enterText(lastNameField, 'Doe');
    await tester.enterText(emailField, 'john.doe@example.com');
    await tester.enterText(passwordField, 'Password123');
    await tester.enterText(phoneField, '1234567890');

    await tester.ensureVisible(registerBtn);
    await tester.tap(registerBtn);
    await tester.pumpAndSettle();

    expect(find.text('Please select both block and room'), findsOneWidget);
  });
}
