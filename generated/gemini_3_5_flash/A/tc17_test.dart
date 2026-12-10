import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC17 - Shows "Phone Number is required" when phone field is left empty', (WidgetTester tester) async {
    await pumpApp(tester, const RegisterScreen());

    final usernameFinder = find.byKey(const Key('register_username'));
    await tester.ensureVisible(usernameFinder);
    await tester.enterText(usernameFinder, 'johndoe');

    final firstNameFinder = find.byKey(const Key('register_first_name'));
    await tester.ensureVisible(firstNameFinder);
    await tester.enterText(firstNameFinder, 'John');

    final lastNameFinder = find.byKey(const Key('register_last_name'));
    await tester.ensureVisible(lastNameFinder);
    await tester.enterText(lastNameFinder, 'Doe');

    final emailFinder = find.byKey(const Key('register_email'));
    await tester.ensureVisible(emailFinder);
    await tester.enterText(emailFinder, 'john@example.com');

    final passwordFinder = find.byKey(const Key('register_password'));
    await tester.ensureVisible(passwordFinder);
    await tester.enterText(passwordFinder, 'Password123!');

    // Select Block
    final blockFinder = find.byKey(const Key('register_block'));
    await tester.ensureVisible(blockFinder);
    if (find.descendant(of: blockFinder, matching: find.byType(EditableText)).evaluate().isNotEmpty ||
        (blockFinder.evaluate().isNotEmpty && blockFinder.evaluate().single.widget is EditableText)) {
      await tester.enterText(blockFinder, 'Bowlsant1');
    } else {
      await tester.tap(blockFinder);
      await tester.pumpAndSettle();
      final option = find.text('Bowlsant1');
      if (option.evaluate().isNotEmpty) {
        await tester.tap(option.last);
      }
      await tester.pumpAndSettle();
    }

    // Select Room
    final roomFinder = find.byKey(const Key('register_room'));
    await tester.ensureVisible(roomFinder);
    if (find.descendant(of: roomFinder, matching: find.byType(EditableText)).evaluate().isNotEmpty ||
        (roomFinder.evaluate().isNotEmpty && roomFinder.evaluate().single.widget is EditableText)) {
      await tester.enterText(roomFinder, 'B1-05');
    } else {
      await tester.tap(roomFinder);
      await tester.pumpAndSettle();
      final option = find.text('B1-05');
      if (option.evaluate().isNotEmpty) {
        await tester.tap(option.last);
      }
      await tester.pumpAndSettle();
    }

    // Leave phone number field empty and tap register
    final buttonFinder = find.byKey(const Key('register_button'));
    await tester.ensureVisible(buttonFinder);
    await tester.tap(buttonFinder);
    await tester.pumpAndSettle();

    expect(find.text('Phone Number is required'), findsOneWidget);
  });
}
