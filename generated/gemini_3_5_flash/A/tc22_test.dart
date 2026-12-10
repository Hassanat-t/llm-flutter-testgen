import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import 'package:newhms/features/home/home_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC22: Successful registration creates user document and navigates to Dashboard', (WidgetTester tester) async {
    final env = await pumpApp(tester, const RegisterScreen());

    final usernameFinder = find.byKey(const Key('register_username'));
    await tester.ensureVisible(usernameFinder);
    await tester.enterText(usernameFinder, 'john_doe');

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
    await tester.enterText(passwordFinder, 'Password123');

    final phoneFinder = find.byKey(const Key('register_phone'));
    await tester.ensureVisible(phoneFinder);
    await tester.enterText(phoneFinder, '1234567890');

    final blockFinder = find.byKey(const Key('register_block'));
    await tester.ensureVisible(blockFinder);
    await tester.tap(blockFinder);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bowlsant1').last);
    await tester.pumpAndSettle();

    final roomFinder = find.byKey(const Key('register_room'));
    await tester.ensureVisible(roomFinder);
    await tester.tap(roomFinder);
    await tester.pumpAndSettle();
    await tester.tap(find.text('B1-01').last);
    await tester.pumpAndSettle();

    final registerBtnFinder = find.byKey(const Key('register_button'));
    await tester.ensureVisible(registerBtnFinder);
    await tester.tap(registerBtnFinder);
    await tester.pumpAndSettle();

    expect(find.text('Registration successful!'), findsOneWidget);
    expect(find.byType(HomeScreen), findsOneWidget);

    final usersQuery = await env.firestore.collection('users').get();
    expect(usersQuery.docs.isNotEmpty, true);
  });
}
