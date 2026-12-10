import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC14 - Register with empty Last Name shows validation error', (WidgetTester tester) async {
    await pumpApp(tester, const RegisterScreen());

    // Fill Username
    await tester.enterText(find.byKey(const Key('register_username')), 'johndoe');

    // Fill First Name
    await tester.enterText(find.byKey(const Key('register_first_name')), 'John');

    // Leave Last Name empty

    // Fill Email
    await tester.enterText(find.byKey(const Key('register_email')), 'john.doe@example.com');

    // Fill Password
    await tester.enterText(find.byKey(const Key('register_password')), 'password123');

    // Fill Phone Number
    await tester.enterText(find.byKey(const Key('register_phone')), '1234567890');

    // Select Block
    await tester.ensureVisible(find.byKey(const Key('register_block')));
    await tester.tap(find.byKey(const Key('register_block')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bowlsant1').last);
    await tester.pumpAndSettle();

    // Select Room
    await tester.ensureVisible(find.byKey(const Key('register_room')));
    await tester.tap(find.byKey(const Key('register_room')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('B1-01').last);
    await tester.pumpAndSettle();

    // Tap Register button
    await tester.ensureVisible(find.byKey(const Key('register_button')));
    await tester.tap(find.byKey(const Key('register_button')));
    await tester.pumpAndSettle();

    // Verify error message for Last Name
    expect(find.text('Last Name is required'), findsOneWidget);
  });
}
