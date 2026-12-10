import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC16 Register shows password required error', (WidgetTester tester) async {
    // Preconditions: user is logged out, so we don't pass a user to pumpApp.
    await pumpApp(tester, const RegisterScreen());

    // Fill every required field except the password.
    await tester.enterText(
      find.byKey(const Key('register_username')),
      'newuser',
    );
    await tester.enterText(
      find.byKey(const Key('register_first_name')),
      'New',
    );
    await tester.enterText(
      find.byKey(const Key('register_last_name')),
      'User',
    );
    await tester.enterText(
      find.byKey(const Key('register_email')),
      'newuser@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('register_phone')),
      '1234567890',
    );

    // Select a block (assumed to be a dropdown).
    await tester.tap(find.byKey(const Key('register_block')));
    await tester.pumpAndSettle();
    // Choose the first block option that appears in the dropdown.
    await tester.tap(find.text('Bowlsant1').last);
    await tester.pumpAndSettle();

    // Select a room (also assumed to be a dropdown).
    await tester.tap(find.byKey(const Key('register_room')));
    await tester.pumpAndSettle();
    // Choose the first room option that appears in the dropdown.
    await tester.tap(find.text('B1-05').last);
    await tester.pumpAndSettle();

    // Ensure the Register button is visible (forms may scroll).
    final registerButton = find.byKey(const Key('register_button'));
    await tester.ensureVisible(registerButton);
    await tester.tap(registerButton);
    await tester.pumpAndSettle();

    // Verify that the expected validation message appears.
    expect(find.text('Password is required'), findsOneWidget);
  });
}
