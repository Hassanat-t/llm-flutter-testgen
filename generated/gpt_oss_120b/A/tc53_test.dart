import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/models/user_model.dart';
import 'package:newhms/features/admin/screen/create_staff.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:mock_exceptions/mock_exceptions.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/seed.dart'; // assumes seedUser is defined here

void main() {
  testWidgets('TC53 - Create Staff shows "Invalid email address" for bad email',
      (WidgetTester tester) async {
    // Arrange: prepare fake Firestore with an admin user
    final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();
    await seedUser(firestore, testAdmin);

    // Mock auth that signs in as the admin user
    final MockFirebaseAuth auth = authFor(testAdmin);

    // Act: pump the CreateStaff screen as an admin
    await pumpApp(
      tester,
      const CreateStaff(),
      user: testAdmin,
      auth: auth,
      firestore: firestore,
    );

    // Fill the form – use a clearly invalid email
    await tester.enterText(
        find.byKey(const Key('staff_email')), 'abc'); // invalid email
    await tester.enterText(
        find.byKey(const Key('staff_username')), 'staff123');
    await tester.enterText(
        find.byKey(const Key('staff_first_name')), 'John');
    await tester.enterText(
        find.byKey(const Key('staff_last_name')), 'Doe');
    await tester.enterText(
        find.byKey(const Key('staff_job_role')), 'Cleaner');
    await tester.enterText(
        find.byKey(const Key('staff_phone')), '1234567890');

    // Ensure the button is visible and tap it
    final Finder createButton = find.byKey(const Key('create_staff_button'));
    await tester.ensureVisible(createButton);
    await tester.tap(createButton);
    await tester.pumpAndSettle();

    // Assert: an error message about the invalid email is shown
    expect(find.text('Invalid email address'), findsOneWidget);
  });
}
