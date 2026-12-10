import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:newhms/models/user_model.dart';
import 'package:newhms/features/admin/screen/issue_details_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC56 – Staff can resolve an issue and sees confirmation SnackBar',
      (WidgetTester tester) async {
    // -----------------------------------------------------------------------
    // 1️⃣  Prepare fake Firebase & seed required data
    // -----------------------------------------------------------------------
    final FakeFirebaseFirestore fs = FakeFirebaseFirestore();

    // a) Seed a staff user (the one that will be provided to the app)
    final UserModel testStaff = UserModel(
      uid: 'staff123',
      email: 'staff@example.com',
      firstName: 'Staff',
      lastName: 'Member',
      username: 'staffuser',
      role: 'staff',
      isActive: true,
      block: null,
      room: null,
      phoneNumber: '1234567890',
    );
    await fs.collection('users').doc(testStaff.uid).set(testStaff.toMap());

    // b) Seed a single open issue
    await fs.collection('issues').add({
      'uid': 'student123',
      'studentEmail': 'student@example.com',
      'issueType': 'Plumbing',
      'comment': 'Leaking faucet in bathroom',
      'roomNumber': 'B1-05',
      'block': 'Bowlsant1',
      'contactNumber': '9876543210',
      'timestamp': Timestamp.now(),
    });

    // -----------------------------------------------------------------------
    // 2️⃣  Pump the IssueScreen with the fake environment
    // -----------------------------------------------------------------------
    final env = await pumpApp(
      tester,
      const IssueScreen(),
      user: testStaff,
      firestore: fs,
    );

    // Wait for the FutureBuilder to finish loading the issue list
    await tester.pumpAndSettle();

    // -----------------------------------------------------------------------
    // 3️⃣  Verify the issue card is displayed
    // -----------------------------------------------------------------------
    expect(find.text('student'), findsOneWidget); // part of email before '@'
    expect(find.text('Plumbing'), findsOneWidget);
    expect(find.text('Leaking faucet in bathroom'), findsOneWidget);

    // -----------------------------------------------------------------------
    // 4️⃣  Tap the "Resolve" button
    // -----------------------------------------------------------------------
    final resolveButton = find.widgetWithText(ElevatedButton, 'Resolve');
    expect(resolveButton, findsOneWidget);

    await tester.ensureVisible(resolveButton);
    await tester.tap(resolveButton);
    await tester.pumpAndSettle(); // wait for SnackBar animation

    // -----------------------------------------------------------------------
    // 5️⃣  Expect the confirmation SnackBar
    // -----------------------------------------------------------------------
    expect(find.text('Issue marked as resolved'), findsOneWidget);
  });
}
