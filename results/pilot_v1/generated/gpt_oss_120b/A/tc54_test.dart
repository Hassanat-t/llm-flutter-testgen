import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/admin/screens/create_staff_screen.dart';
import 'package:cloud_firestore_mocks/cloud_firestore_mocks.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC54 – Admin creates staff and sees success message',
    (WidgetTester tester) async {
      // ----------------------------------------------------------------------
      // Arrange – seed an admin user in the fake Firestore.
      // ----------------------------------------------------------------------
      final FakeFirebaseFirestore fs = FakeFirebaseFirestore();
      await seedUser(fs, testAdmin); // writes the admin to the 'users' collection

      // ----------------------------------------------------------------------
      // Act – pump the CreateStaffScreen with the admin logged in.
      // ----------------------------------------------------------------------
      await pumpApp(
        tester,
        const CreateStaffScreen(),
        user: testAdmin,
        firestore: fs,
      );

      // Fill out the staff creation form.
      await tester.enterText(
        find.byKey(const Key('staff_username')),
        'jdoe',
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
      await tester.enterText(
        find.byKey(const Key('staff_email')),
        'jdoe@example.com',
      );
      await tester.enterText(
        find.byKey(const Key('staff_password')),
        'Password123!',
      );
      await tester.enterText(
        find.byKey(const Key('staff_phone')),
        '1234567890',
      );

      // Ensure the submit button is visible (forms may scroll).
      final Finder createButton = find.byKey(const Key('create_staff_button'));
      await tester.ensureVisible(createButton);

      // Tap the "Create Staff" button.
      await tester.tap(createButton);
      await tester.pumpAndSettle();

      // ----------------------------------------------------------------------
      // Assert – the success SnackBar/message is displayed.
      // ----------------------------------------------------------------------
      expect(
        find.text('Staff account created successfully'),
        findsOneWidget,
      );
    },
  );
}
