import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC12 - Fill every field except Username, select block and room, tap Register displays "Username is required"', (WidgetTester tester) async {
    await pumpApp(tester, const RegisterScreen());

    // Fill all fields except Username
    await tester.enterText(find.byKey(const Key('register_first_name')), 'John');
    await tester.enterText(find.byKey(const Key('register_last_name')), 'Doe');
    await tester.enterText(find.byKey(const Key('register_email')), 'john.doe@example.com');
    await tester.enterText(find.byKey(const Key('register_password')), 'Password123');
    await tester.enterText(find.byKey(const Key('register_phone')), '1234567890');

    // Select Block
    final blockFinder = find.byKey(const Key('register_block'));
    await tester.ensureVisible(blockFinder);
    await tester.tap(blockFinder);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bowlsant1').last);
    await tester.pumpAndSettle();

    // Select Room
    final roomFinder = find.byKey(const Key('register_room'));
    await tester.ensureVisible(roomFinder);
    await tester.tap(roomFinder);
    await tester.pumpAndSettle();
    await tester.tap(find.text('B1-01').last);
    await tester.pumpAndSettle();

    // Tap Register button
    final registerBtnFinder = find.byKey(const Key('register_button'));
    await tester.ensureVisible(registerBtnFinder);
    await tester.tap(registerBtnFinder);
    await tester.pumpAndSettle();

    // Verify validation error is shown for Username
    expect(find.text('Username is required'), findsOneWidget);
  });
}
