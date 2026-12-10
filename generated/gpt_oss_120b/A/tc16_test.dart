import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import '../../../helpers/pump_app.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import 'package:newhms/models/user_model.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';

void main() {
  testWidgets(
    'TC16 – Register screen shows "Password is required" when password is empty',
    (WidgetTester tester) async {
      // Preconditions: user is logged out, so we just pump the RegisterScreen.
      // No need to seed Firestore or provide a custom auth instance.
      await pumpApp(tester, const RegisterScreen());

      // Fill every required field except the password.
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
        find.byKey(const Key('register_phone')),
        '1234567890',
      );
      // Assuming block and room are simple text fields (if they are dropdowns,
      // the test would need to tap the dropdown and select an item).
      await tester.enterText(
        find.byKey(const Key('register_block')),
        'Bowlsant1',
      );
      await tester.enterText(
        find.byKey(const Key('register_room')),
        'B1-05',
      );

      // Ensure the Register button is visible (forms may be scrollable).
      await tester.ensureVisible(find.byKey(const Key('register_button')));

      // Tap the Register button.
      await tester.tap(find.byKey(const Key('register_button')));
      await tester.pumpAndSettle();

      // Verify that the validation error is shown.
      expect(find.text('Password is required'), findsOneWidget);
    },
  );
}
