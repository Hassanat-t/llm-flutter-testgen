import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import '../../../helpers/pump_app.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import 'package:newhms/models/user_model.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';

void main() {
  testWidgets(
    'TC15 – Register screen shows "Email is required" when email is omitted',
    (WidgetTester tester) async {
      // No user is logged in, so we don't pass a user to pumpApp.
      // The app uses fake Firebase instances internally.
      await pumpApp(tester, const RegisterScreen());

      // Fill all required fields except the email field.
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
        find.byKey(const Key('register_password')),
        'Password123',
      );
      await tester.enterText(
        find.byKey(const Key('register_phone')),
        '1234567890',
      );

      // Select a block from the dropdown.
      final blockDropdown = find.byKey(const Key('register_block'));
      await tester.ensureVisible(blockDropdown);
      await tester.tap(blockDropdown);
      await tester.pumpAndSettle();
      // Assuming the first block option is "Bowlsant1".
      await tester.tap(find.text('Bowlsant1').first);
      await tester.pumpAndSettle();

      // Select a room from the dropdown.
      final roomDropdown = find.byKey(const Key('register_room'));
      await tester.ensureVisible(roomDropdown);
      await tester.tap(roomDropdown);
      await tester.pumpAndSettle();
      // Assuming the first room option is "B1-05".
      await tester.tap(find.text('B1-05').first);
      await tester.pumpAndSettle();

      // Tap the Register button.
      final registerButton = find.byKey(const Key('register_button'));
      await tester.ensureVisible(registerButton);
      await tester.tap(registerButton);
      await tester.pumpAndSettle();

      // Verify that the validation message is shown.
      expect(find.text('Email is required'), findsOneWidget);
    },
  );
}
