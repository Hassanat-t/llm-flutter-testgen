import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import '../../../helpers/pump_app.dart';
import 'package:newhms/models/user_model.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';

void main() {
  testWidgets(
    'TC14 - Register screen shows error when Last Name is missing',
    (WidgetTester tester) async {
      // Preconditions: user is logged out
      final env = await pumpApp(tester, const RegisterScreen(), user: null);

      // Fill every required field except Last Name
      await tester.enterText(
        find.byKey(const Key('register_username')),
        'testuser',
      );
      await tester.enterText(
        find.byKey(const Key('register_first_name')),
        'John',
      );
      // Last Name intentionally left empty
      await tester.enterText(
        find.byKey(const Key('register_email')),
        'john@example.com',
      );
      await tester.enterText(
        find.byKey(const Key('register_password')),
        'Password123',
      );
      await tester.enterText(
        find.byKey(const Key('register_phone')),
        '1234567890',
      );

      // Select a block (e.g., Bowlsant1)
      await tester.ensureVisible(find.byKey(const Key('register_block')));
      await tester.tap(find.byKey(const Key('register_block')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bowlsant1').first);
      await tester.pumpAndSettle();

      // Select a room (e.g., B1-05)
      await tester.ensureVisible(find.byKey(const Key('register_room')));
      await tester.tap(find.byKey(const Key('register_room')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('B1-05').first);
      await tester.pumpAndSettle();

      // Submit the registration form
      await tester.ensureVisible(find.byKey(const Key('register_button')));
      await tester.tap(find.byKey(const Key('register_button')));
      await tester.pumpAndSettle();

      // Verify the validation error is shown
      expect(find.text('Last Name is required'), findsOneWidget);
    },
  );
}
