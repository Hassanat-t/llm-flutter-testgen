import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/admin/screen/create_staff.dart';
import 'package:newhms/models/user_model.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:mock_exceptions/mock_exceptions.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/test_data.dart'; // contains testAdmin, etc.

void main() {
  testWidgets('TC54 – Admin can create staff successfully',
      (WidgetTester tester) async {
    // -----------------------------------------------------------------------
    // 1. Prepare fake Firebase services and seed the admin user in Firestore.
    // -----------------------------------------------------------------------
    final FakeFirebaseFirestore fakeFs = FakeFirebaseFirestore();
    await seedUser(fakeFs, testAdmin); // writes admin doc to 'users'

    // Mock auth with the admin already signed‑in.
    final mockAuth = MockFirebaseAuth(
      mockUser: MockUser(
        uid: testAdmin.uid,
        email: testAdmin.email,
        displayName: testAdmin.username,
      ),
    );

    // -----------------------------------------------------------------------
    // 2. Pump the CreateStaff screen with the admin user in the provider.
    // -----------------------------------------------------------------------
    final env = await pumpApp(
      tester,
      const CreateStaff(),
      user: testAdmin,
      auth: mockAuth,
      firestore: fakeFs,
    );

    // -----------------------------------------------------------------------
    // 3. Fill the form with valid data.
    // -----------------------------------------------------------------------
    await tester.enterText(find.byKey(const Key('staff_username')), 'jdoe');
    await tester.enterText(find.byKey(const Key('staff_first_name')), 'John');
    await tester.enterText(find.byKey(const Key('staff_last_name')), 'Doe');
    await tester.enterText(find.byKey(const Key('staff_job_role')), 'Cleaner');
    await tester.enterText(find.byKey(const Key('staff_email')), 'jdoe@example.com');
    await tester.enterText(find.byKey(const Key('staff_password')), 'Password123');
    await tester.enterText(find.byKey(const Key('staff_phone')), '1234567890');

    // Ensure the button is visible (the form is inside a scroll view).
    final createBtn = find.byKey(const Key('create_staff_button'));
    await tester.ensureVisible(createBtn);

    // -----------------------------------------------------------------------
    // 4. Tap the "Create Staff" button.
    // -----------------------------------------------------------------------
    await tester.tap(createBtn);
    await tester.pumpAndSettle();

    // -----------------------------------------------------------------------
    // 5. Verify that the success SnackBar is shown.
    // -----------------------------------------------------------------------
    expect(find.text('Staff account created successfully'), findsOneWidget);

    // -----------------------------------------------------------------------
    // 6. (Optional) Verify that a new staff document exists in Firestore.
    // -----------------------------------------------------------------------
    final createdDocs = await fakeFs.collection('users').get();
    final staffDoc = createdDocs.docs.firstWhere(
      (d) => d.data()['email'] == 'jdoe@example.com',
      orElse: () => throw AssertionError('Staff doc not found'),
    );
    expect(staffDoc.data()['role'], 'staff');
    expect(staffDoc.data()['isActive'], true);
  });
}
