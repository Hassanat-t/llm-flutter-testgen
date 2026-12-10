import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:newhms/models/user_model.dart';
import 'package:newhms/features/admin/screen/staff_display_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC58 – Staff Members screen shows the staff member\'s email',
      (WidgetTester tester) async {
    // -----------------------------------------------------------------------
    // Arrange – set up a fake Firestore with an admin user and a staff user.
    // -----------------------------------------------------------------------
    final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();

    // Admin user (the one that will be logged in while opening the screen)
    final adminUser = UserModel(
      uid: 'admin123',
      email: 'admin@hostel.com',
      firstName: 'Admin',
      lastName: 'User',
      username: 'admin',
      role: 'admin',
      isActive: true,
      block: null,
      room: null,
      phoneNumber: '1111111111',
    );

    // Seed the admin user in the 'users' collection.
    await firestore
        .collection('users')
        .doc(adminUser.uid)
        .set(adminUser.toMap());

    // Staff user that must appear on the screen.
    final staffUser = UserModel(
      uid: 'staff123',
      email: 'jane@hostel.com',
      firstName: 'Jane',
      lastName: 'Doe',
      username: 'janeDoe',
      role: 'staff',
      isActive: true,
      block: null,
      room: null,
      phoneNumber: '2222222222',
    );

    // Seed the staff user.
    await firestore
        .collection('users')
        .doc(staffUser.uid)
        .set(staffUser.toMap());

    // -----------------------------------------------------------------------
    // Act – pump the StaffInfoScreen as the admin user.
    // -----------------------------------------------------------------------
    await pumpApp(
      tester,
      const StaffInfoScreen(),
      user: adminUser,
      firestore: firestore,
    );

    // Wait for the async fetch in the screen to complete.
    await tester.pumpAndSettle();

    // -----------------------------------------------------------------------
    // Assert – the staff card displays the correct email.
    // -----------------------------------------------------------------------
    // The UI shows the email prefixed with "Email: ". We look for the email
    // string itself to keep the test resilient to UI wording changes.
    expect(find.textContaining('jane@hostel.com'), findsOneWidget);
  });
}
