import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC13 - Register without First Name shows validation error', (WidgetTester tester) async {
    await pumpApp(tester, const RegisterScreen());

    // Enter text in all fields except First Name
    await tester.enterText(find.byKey(const Key('register_username')), 'john_doe');
    await tester.enterText(find.byKey(const Key('register_last_name')), 'Doe');
    await tester.enterText(find.byKey(const Key('register_email')), 'john@example.com');
    await tester.enterText(find.byKey(const Key('register_password')), 'password123');
    await tester.enterText(find.byKey(const Key('register_phone')), '1234567890');

    // Select block
    final blockDropdown = find.byKey(const Key('register_block'));
    await tester.ensureVisible(blockDropdown);
    await tester.tap(blockDropdown);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Bowlsant1').last);
    await tester.pumpAndSettle();

    // Select room
    final roomDropdown = find.byKey(const Key('register_room'));
    await tester.ensureVisible(roomDropdown);
    await tester.tap(roomDropdown);
    await tester.pumpAndSettle();

    await tester.tap(find.text('B1-01').last);
    await tester.pumpAndSettle();

    // Tap Register
    final registerButton = find.byKey(const Key('register_button'));
    await tester.ensureVisible(registerButton);
    await tester.tap(registerButton);
    await tester.pumpAndSettle();

    // Verify expected validation error
    expect(find.text('First Name is required'), findsOneWidget);
  });
}
