import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC12 – Register screen shows "Username is required" when username is empty',
    (WidgetTester tester) async {
      // Pump the RegisterScreen with no logged‑in user.
      await pumpApp(tester, const RegisterScreen());

      // Fill all required fields except the username.
      await tester.enterText(
        find.byKey(const Key('register_first_name')),
        'John',
      );
      await tester.enterText(
        find.byKey(const Key('register_last_name')),
        'Doe',
      );
      await tester.enterText(
        find.byKey(const Key('register_email')),
        'john.doe@example.com',
      );
      await tester.enterText(
        find.byKey(const Key('register_password')),
        'Password123',
      );
      await tester.enterText(
        find.byKey(const Key('register_phone')),
        '1234567890',
      );

      // Select a block.
      await tester.tap(find.byKey(const Key('register_block')));
      await tester.pumpAndSettle(); // open the dropdown
      await tester.tap(find.text('Bowlsant1').last);
      await tester.pumpAndSettle();

      // Select a room (appears after block is chosen).
      await tester.tap(find.byKey(const Key('register_room')));
      await tester.pumpAndSettle(); // open the dropdown
      // The generated rooms start with B1-01, B1-02, …
      await tester.tap(find.text('B1-01').last);
      await tester.pumpAndSettle();

      // Ensure the Register button is visible and tap it.
      await tester.ensureVisible(find.byKey(const Key('register_button')));
      await tester.tap(find.byKey(const Key('register_button')));
      await tester.pumpAndSettle();

      // Verify that the validation error for the missing username is shown.
      expect(find.text('Username is required'), findsOneWidget);
    },
  );
}
