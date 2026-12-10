import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC18 - Fill all text fields without selecting block or room shows snackbar error', (WidgetTester tester) async {
    await pumpApp(tester, const RegisterScreen());

    final usernameFinder = find.byKey(const Key('register_username'));
    final firstNameFinder = find.byKey(const Key('register_first_name'));
    final lastNameFinder = find.byKey(const Key('register_last_name'));
    final emailFinder = find.byKey(const Key('register_email'));
    final passwordFinder = find.byKey(const Key('register_password'));
    final phoneFinder = find.byKey(const Key('register_phone'));
    final registerButtonFinder = find.byKey(const Key('register_button'));

    await tester.enterText(usernameFinder, 'testuser');
    await tester.enterText(firstNameFinder, 'John');
    await tester.enterText(lastNameFinder, 'Doe');
    await tester.enterText(emailFinder, 'john.doe@example.com');
    await tester.enterText(passwordFinder, 'password123');
    await tester.enterText(phoneFinder, '1234567890');

    await tester.ensureVisible(registerButtonFinder);
    await tester.tap(registerButtonFinder);
    await tester.pumpAndSettle();

    expect(find.text('Please select both block and room'), findsOneWidget);
  });
}
