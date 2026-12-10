import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/admin/screen/create_staff.dart';
import 'package:newhms/models/user_model.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/seed_user.dart';

void main() {
  testWidgets(
    'TC53 – Create Staff shows "Invalid email address" when email is malformed',
    (WidgetTester tester) async {
      // ----------------------------------------------------------------------
      // Arrange – prepare a fake Firestore with an admin user and pump the screen
      // ----------------------------------------------------------------------
      final FakeFirebaseFirestore fs = FakeFirebaseFirestore();
      await seedUser(fs, testAdmin); // writes the admin user to the 'users' collection

      // pumpApp wraps the widget in MaterialApp, ScreenUtilInit and a UserProvider.
      // We pass the admin user directly so the screen is allowed to be shown.
      await pumpApp(
        tester,
        const CreateStaff(),
        user: testAdmin,
        firestore: fs,
        // auth is not needed for this validation test, but we still provide a mock.
        auth: MockFirebaseAuth(),
      );

      // ----------------------------------------------------------------------
      // Act – fill the form with valid data except for an invalid email
      // ----------------------------------------------------------------------
      await tester.enterText(
        find.byKey(const Key('staff_username')),
        'staffuser',
      );
      await tester.enterText(
        find.byKey(const Key('staff_first_name')),
        'John',
      );
      await tester.enterText(
        find.byKey(const Key('staff_last_name')),
        'Doe',
      );
      await tester.enterText(
        find.byKey(const Key('staff_job_role')),
        'Cleaner',
      );
      // Invalid email according to the regex
      await tester.enterText(
        find.byKey(const Key('staff_email')),
        'abc',
      );
      await tester.enterText(
        find.byKey(const Key('staff_password')),
        'Password123!',
      );
      await tester.enterText(
        find.byKey(const Key('staff_phone')),
        '1234567890',
      );

      // Ensure the button is visible (the form is already in view)
      await tester.ensureVisible(find.byKey(const Key('create_staff_button')));

      // Tap the "Create Staff" button
      await tester.tap(find.byKey(const Key('create_staff_button')));
      // Let the UI settle – validation runs synchronously, but we still pump.
      await tester.pumpAndSettle();

      // ----------------------------------------------------------------------
      // Assert – the validation error for the email field is shown
      // ----------------------------------------------------------------------
      expect(find.text('Invalid email address'), findsOneWidget);
    },
  );
}
