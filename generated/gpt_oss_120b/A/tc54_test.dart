import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/admin/screen/create_staff.dart';
import 'package:newhms/models/user_model.dart';
import '../../../helpers/pump_app.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';

void main() {
  testWidgets(
      'TC54 - Create Staff: fill all fields with valid data and tap Create Staff, '
      'expect success message', (WidgetTester tester) async {
    // ---------- Arrange ----------
    // Fake Firestore with an admin user already seeded.
    final FakeFirebaseFirestore fs = FakeFirebaseFirestore();
    await seedUser(fs, testAdmin);

    // Mock FirebaseAuth that signs in as the admin.
    final MockFirebaseAuth auth = authFor(testAdmin);

    // Pump the CreateStaff screen as the logged‑in admin.
    final env = await pumpApp(
      tester,
      const CreateStaff(),
      user: testAdmin,
      auth: auth,
      firestore: fs,
    );

    // ---------- Act ----------
    // Fill out the staff creation form.
    await tester.enterText(
        find.byKey(const Key('staff_username')), 'jdoe');
    await tester.enterText(
        find.byKey(const Key('staff_first_name')), 'John');
    await tester.enterText(
        find.byKey(const Key('staff_last_name')), 'Doe');
    await tester.enterText(
        find.byKey(const Key('staff_job_role')), 'Cleaner');
    await tester.enterText(
        find.byKey(const Key('staff_email')), 'jdoe@example.com');
    await tester.enterText(
        find.byKey(const Key('staff_password')), 'Password123');
    await tester.enterText(
        find.byKey(const Key('staff_phone')), '1234567890');

    // Ensure the submit button is visible (forms may be scrollable).
    final Finder createButton =
        find.byKey(const Key('create_staff_button'));
    await tester.ensureVisible(createButton);

    // Tap the "Create Staff" button and wait for async work to finish.
    await tester.tap(createButton);
    await tester.pumpAndSettle();

    // ---------- Assert ----------
    // The success SnackBar / dialog should display the expected text.
    expect(find.text('Staff account created successfully'), findsOneWidget);
  });
}
