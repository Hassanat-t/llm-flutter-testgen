import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:newhms/models/user_model.dart';
import 'package:newhms/features/admin/screen/staff_display_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC58 – Staff Members screen shows staff email', (WidgetTester tester) async {
    // -----------------------------------------------------------------------
    // Arrange – create a fake Firestore and seed it with a staff member.
    // -----------------------------------------------------------------------
    final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();

    // A staff user that the admin should see.
    const staffUser = UserModel(
      uid: 'staff123',
      role: 'staff',
      email: 'jane@hostel.com',
      username: 'jane_doe',
      firstName: 'Jane',
      lastName: 'Doe',
      block: 'Bowlsant1',
      room: 'B1-07',
      phone: '1234567890',
    );

    // Helper that writes the user document to the 'users' collection.
    // (seedUser is defined in the project’s test helpers.)
    await seedUser(firestore, staffUser);

    // -----------------------------------------------------------------------
    // Act – pump the Staff Members screen as an admin user.
    // -----------------------------------------------------------------------
    final env = await pumpApp(
      tester,
      const StaffInfoScreen(),
      user: testAdmin,          // pre‑made admin user from the test helpers
      firestore: firestore,
    );

    // Wait for any async loading (e.g., Firestore reads) to finish.
    await tester.pumpAndSettle();

    // -----------------------------------------------------------------------
    // Assert – the staff card displays the seeded email.
    // -----------------------------------------------------------------------
    final emailFinder = find.text('jane@hostel.com');
    expect(emailFinder, findsOneWidget);
  });
}
