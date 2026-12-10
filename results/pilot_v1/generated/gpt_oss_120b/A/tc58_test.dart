import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/helpers/pump_app.dart';
import 'package:newhms/models/user_model.dart';
import 'package:newhms/features/admin/screens/staff_members_screen.dart';
import 'package:cloud_firestore_mocks/cloud_firestore_mocks.dart';

void main() {
  testWidgets('TC58 – Admin sees staff member email on Staff Members screen',
      (WidgetTester tester) async {
    // -----------------------------------------------------------------------
    // 1️⃣  Prepare a fake Firestore with the required data.
    // -----------------------------------------------------------------------
    final FakeFirebaseFirestore fs = FakeFirebaseFirestore();

    // Seed the admin user (the one that will be logged in)
    await seedUser(fs, testAdmin);

    // Seed a staff member whose email we want to verify.
    // The UI only needs the fields that are displayed on the staff card.
    await fs.collection('users').doc('staff_jane').set({
      'uid': 'staff_jane',
      'email': 'jane@hostel.com',
      'role': 'staff',
      'firstName': 'Jane',
      'lastName': 'Doe',
      'block': 'Bowlsant1',
      'room': 'B1-01',
      'phone': '1234567890',
    });

    // -----------------------------------------------------------------------
    // 2️⃣  Pump the app with the admin user and the seeded Firestore.
    // -----------------------------------------------------------------------
    final env = await pumpApp(
      tester,
      const StaffMembersScreen(),
      user: testAdmin,
      firestore: fs,
    );

    // -----------------------------------------------------------------------
    // 3️⃣  Verify that the staff card containing Jane's email is shown.
    // -----------------------------------------------------------------------
    // The card may be below the fold – make sure it is visible.
    final emailFinder = find.text('jane@hostel.com');
    await tester.ensureVisible(emailFinder);
    await tester.pumpAndSettle();

    expect(emailFinder, findsOneWidget);
  });
}
