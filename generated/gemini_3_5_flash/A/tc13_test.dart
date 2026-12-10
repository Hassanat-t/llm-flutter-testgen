import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC13: Register with missing First Name displays error', (WidgetTester tester) async {
    await pumpApp(tester, const RegisterScreen());

    // Fill Username
    final usernameFinder = find.byKey(const Key('register_username'));
    await tester.ensureVisible(usernameFinder);
    await tester.enterText(usernameFinder, 'john_doe');

    // Leave First Name empty (Key: register_first_name)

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
    await tester.enterText(passwordFinder, 'Password123!');

    // Fill Phone
    final phoneFinder = find.byKey(const Key('register_phone'));
    await tester.ensureVisible(phoneFinder);
    await tester.enterText(phoneFinder, '1234567890');

    // Select Block
    final blockFinder = find.byKey(const Key('register_block'));
    if (blockFinder.evaluate().isNotEmpty) {
      await tester.ensureVisible(blockFinder);
      try {
        await tester.enterText(blockFinder, 'Bowlsant1');
      } catch (_) {
        await tester.tap(blockFinder);
        await tester.pumpAndSettle();
        final option = find.text('Bowlsant1');
        if (option.evaluate().isNotEmpty) {
          await tester.tap(option.last);
          await tester.pumpAndSettle();
        }
      }
    }

    // Select Room
    final roomFinder = find.byKey(const Key('register_room'));
    if (roomFinder.evaluate().isNotEmpty) {
      await tester.ensureVisible(roomFinder);
      try {
        await tester.enterText(roomFinder, 'B1-05');
      } catch (_) {
        await tester.tap(roomFinder);
        await tester.pumpAndSettle();
        final option = find.text('B1-05');
        if (option.evaluate().isNotEmpty) {
          await tester.tap(option.last);
          await tester.pumpAndSettle();
        }
      }
    }

    // Tap Register button
    final registerBtnFinder = find.byKey(const Key('register_button'));
    await tester.ensureVisible(registerBtnFinder);
    await tester.tap(registerBtnFinder);
    await tester.pumpAndSettle();

    // Verify expected result
    expect(find.text('First Name is required'), findsOneWidget);
  });
}
