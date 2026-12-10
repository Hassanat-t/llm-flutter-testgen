import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC13: Register shows error when First Name is missing',
    (WidgetTester tester) async {
      // Preconditions: user is logged out
      await pumpApp(tester, const RegisterScreen());

      // Fill every field except First Name
      await tester.enterText(
        find.byKey(const Key('register_username')),
        'testuser',
      );
      // First Name intentionally left empty
      await tester.enterText(
        find.byKey(const Key('register_last_name')),
        'Doe',
      );
      await tester.enterText(
        find.byKey(const Key('register_email')),
        'test@example.com',
      );
      await tester.enterText(
        find.byKey(const Key('register_password')),
        'Password123',
      );
      await tester.enterText(
        find.byKey(const Key('register_phone')),
        '1234567890',
      );

      // Select a block from the dropdown
      await tester.ensureVisible(find.byKey(const Key('register_block')));
      await tester.tap(find.byKey(const Key('register_block')));
      await tester.pumpAndSettle();
      // Assuming the block list contains 'Bowlsant1'
      await tester.tap(find.text('Bowlsant1').last);
      await tester.pumpAndSettle();

      // Select a room from the dropdown
      await tester.ensureVisible(find.byKey(const Key('register_room')));
      await tester.tap(find.byKey(const Key('register_room')));
      await tester.pumpAndSettle();
      // Assuming the room list contains 'B1-05'
      await tester.tap(find.text('B1-05').last);
      await tester.pumpAndSettle();

      // Tap the Register button
      await tester.ensureVisible(find.byKey(const Key('register_button')));
      await tester.tap(find.byKey(const Key('register_button')));
      await tester.pumpAndSettle();

      // Verify the expected validation message appears
      expect(find.text('First Name is required'), findsOneWidget);
    },
  );
}
