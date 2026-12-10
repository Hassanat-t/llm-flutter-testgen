import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC17 – Register shows "Phone Number is required" when the phone field is empty',
    (WidgetTester tester) async {
      // Arrange – show the Register screen (user is logged out)
      await pumpApp(tester, const RegisterScreen());

      // Fill all required fields except the phone number
      await tester.enterText(
        find.byKey(const Key('register_username')),
        'testuser',
      );
      await tester.enterText(
        find.byKey(const Key('register_first_name')),
        'Test',
      );
      await tester.enterText(
        find.byKey(const Key('register_last_name')),
        'User',
      );
      await tester.enterText(
        find.byKey(const Key('register_email')),
        'test@example.com',
      );
      await tester.enterText(
        find.byKey(const Key('register_password')),
        'Password123',
      );

      // Select a block
      await tester.tap(find.byKey(const Key('register_block')));
      await tester.pumpAndSettle(); // open the dropdown menu
      await tester.tap(find.text('Bowlsant1').first);
      await tester.pumpAndSettle();

      // Select a room (visible only after a block is chosen)
      await tester.ensureVisible(find.byKey(const Key('register_room')));
      await tester.tap(find.byKey(const Key('register_room')));
      await tester.pumpAndSettle();
      // The first generated room for Bowlsant1 is B1-01
      await tester.tap(find.text('B1-01').first);
      await tester.pumpAndSettle();

      // Do NOT fill the phone number field (leave it empty)

      // Act – tap the Register button
      await tester.tap(find.byKey(const Key('register_button')));
      await tester.pumpAndSettle();

      // Assert – the validator error for the phone field is shown
      expect(find.text('Phone Number is required'), findsOneWidget);
    },
  );
}
