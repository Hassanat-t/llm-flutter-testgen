import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC14 - Show validation error when Last Name is empty', (WidgetTester tester) async {
    await pumpApp(tester, const RegisterScreen());
    await tester.pumpAndSettle();

    final usernameFinder = find.byKey(const Key('register_username'));
    await tester.ensureVisible(usernameFinder);
    await tester.enterText(usernameFinder, 'johndoe');

    final firstNameFinder = find.byKey(const Key('register_first_name'));
    await tester.ensureVisible(firstNameFinder);
    await tester.enterText(firstNameFinder, 'John');

    // Last Name is intentionally left empty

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
      await tester.pumpAndSettle();
      try {
        await tester.enterText(blockFinder, 'Bowlsant1');
      } catch (_) {
        await tester.tap(blockFinder);
        await tester.pumpAndSettle();
        final option = find.text('Bowlsant1');
        if (option.evaluate().isNotEmpty) {
          await tester.tap(option.last);
        } else {
          await tester.tap(find.byType(DropdownMenuItem).first);
        }
        await tester.pumpAndSettle();
      }
    }

    final roomFinder = find.byKey(const Key('register_room'));
    if (roomFinder.evaluate().isNotEmpty) {
      await tester.ensureVisible(roomFinder);
      await tester.pumpAndSettle();
      try {
        await tester.enterText(roomFinder, 'B1-05');
      } catch (_) {
        await tester.tap(roomFinder);
        await tester.pumpAndSettle();
        final option = find.text('B1-05');
        if (option.evaluate().isNotEmpty) {
          await tester.tap(option.last);
        } else {
          await tester.tap(find.byType(DropdownMenuItem).first);
        }
        await tester.pumpAndSettle();
      }
    }

    final registerButton = find.byKey(const Key('register_button'));
    await tester.ensureVisible(registerButton);
    await tester.tap(registerButton);
    await tester.pumpAndSettle();

    expect(find.text('Last Name is required'), findsOneWidget);
  });
}
