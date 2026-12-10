import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC12 - Username is required validation error appears when username field is empty', (WidgetTester tester) async {
    await pumpApp(tester, const RegisterScreen());

    final firstNameFinder = find.byKey(const Key('register_first_name'));
    await tester.ensureVisible(firstNameFinder);
    await tester.enterText(firstNameFinder, 'John');

    final lastNameFinder = find.byKey(const Key('register_last_name'));
    await tester.ensureVisible(lastNameFinder);
    await tester.enterText(lastNameFinder, 'Doe');

    final emailFinder = find.byKey(const Key('register_email'));
    await tester.ensureVisible(emailFinder);
    await tester.enterText(emailFinder, 'john.doe@example.com');

    final passwordFinder = find.byKey(const Key('register_password'));
    await tester.ensureVisible(passwordFinder);
    await tester.enterText(passwordFinder, 'password123');

    final phoneFinder = find.byKey(const Key('register_phone'));
    await tester.ensureVisible(phoneFinder);
    await tester.enterText(phoneFinder, '1234567890');

    final blockFinder = find.byKey(const Key('register_block'));
    if (blockFinder.evaluate().isNotEmpty) {
      await tester.ensureVisible(blockFinder);
      try {
        await tester.enterText(blockFinder, 'Bowlsant1');
      } catch (_) {
        await tester.tap(blockFinder);
        await tester.pumpAndSettle();
        final option = find.text('Bowlsant1').last;
        if (option.evaluate().isNotEmpty) {
          await tester.tap(option);
          await tester.pumpAndSettle();
        }
      }
    }

    final roomFinder = find.byKey(const Key('register_room'));
    if (roomFinder.evaluate().isNotEmpty) {
      await tester.ensureVisible(roomFinder);
      try {
        await tester.enterText(roomFinder, 'B1-05');
      } catch (_) {
        await tester.tap(roomFinder);
        await tester.pumpAndSettle();
        final option = find.text('B1-05').last;
        if (option.evaluate().isNotEmpty) {
          await tester.tap(option);
          await tester.pumpAndSettle();
        }
      }
    }

    final registerButton = find.byKey(const Key('register_button'));
    await tester.ensureVisible(registerButton);
    await tester.tap(registerButton);
    await tester.pumpAndSettle();

    expect(find.text('Username is required'), findsOneWidget);
  });
}
