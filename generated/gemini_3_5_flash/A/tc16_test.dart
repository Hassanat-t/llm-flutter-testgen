import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('Show "Password is required" validation error when submitting form without password', (WidgetTester tester) async {
    await pumpApp(tester, const RegisterScreen());

    final usernameFinder = find.byKey(const Key('register_username'));
    final firstNameFinder = find.byKey(const Key('register_first_name'));
    final lastNameFinder = find.byKey(const Key('register_last_name'));
    final emailFinder = find.byKey(const Key('register_email'));
    final phoneFinder = find.byKey(const Key('register_phone'));
    final blockFinder = find.byKey(const Key('register_block'));
    final roomFinder = find.byKey(const Key('register_room'));
    final buttonFinder = find.byKey(const Key('register_button'));

    await tester.ensureVisible(usernameFinder);
    await tester.enterText(usernameFinder, 'johndoe');

    await tester.ensureVisible(firstNameFinder);
    await tester.enterText(firstNameFinder, 'John');

    await tester.ensureVisible(lastNameFinder);
    await tester.enterText(lastNameFinder, 'Doe');

    await tester.ensureVisible(emailFinder);
    await tester.enterText(emailFinder, 'john.doe@example.com');

    await tester.ensureVisible(phoneFinder);
    await tester.enterText(phoneFinder, '1234567890');

    await tester.ensureVisible(blockFinder);
    try {
      await tester.enterText(blockFinder, 'Bowlsant1');
    } catch (_) {
      await tester.tap(blockFinder);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bowlsant1').last);
      await tester.pumpAndSettle();
    }

    await tester.ensureVisible(roomFinder);
    try {
      await tester.enterText(roomFinder, 'B1-05');
    } catch (_) {
      await tester.tap(roomFinder);
      await tester.pumpAndSettle();
      await tester.tap(find.text('B1-05').last);
      await tester.pumpAndSettle();
    }

    await tester.ensureVisible(buttonFinder);
    await tester.tap(buttonFinder);
    await tester.pumpAndSettle();

    expect(find.text('Password is required'), findsOneWidget);
  });
}
