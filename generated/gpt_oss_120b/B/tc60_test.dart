// test/generated/room_change_request/approve/room_change_request_approve_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/admin/screen/room_change_request_screen.dart';
import 'package:newhms/models/user_model.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC60 – Staff approves a pending room‑change request',
      (WidgetTester tester) async {
    // -----------------------------------------------------------------------
    // 1️⃣  Prepare a fake Firestore instance and seed the required data.
    // -----------------------------------------------------------------------
    final FakeFirebaseFirestore fs = FakeFirebaseFirestore();

    // a) Seed the staff user that will be provided to the UserProvider.
    final UserModel testStaff = UserModel(
      uid: 'staff123',
      email: 'staff@example.com',
      firstName: 'Staff',
      lastName: 'Member',
      username: 'staffuser',
      role: 'staff',
      isActive: true,
    );
    await fs.collection('users').doc(testStaff.uid).set(testStaff.toMap());

    // b) Seed a single pending room‑change request.
    //    The screen itself uses dummy data, but we still create the document
    //    to mimic the real‑world expectation that the request exists in the DB.
    await fs
        .collection('room_change_requests')
        .doc('REQ_001')
        .set({'status': 'Pending'});

    // -----------------------------------------------------------------------
    // 2️⃣  Pump the screen inside the test harness.
    // -----------------------------------------------------------------------
    // The helper returns an environment that contains the mocked auth,
    // firestore and the UserProvider already populated with `testStaff`.
    final env = await pumpApp(
      tester,
      const RoomChangeRequestScreen(),
      user: testStaff,
      firestore: fs,
    );

    // Wait for the FutureBuilder inside the screen to finish loading.
    await tester.pumpAndSettle();

    // -----------------------------------------------------------------------
    // 3️⃣  Locate the first “Approve” button and tap it.
    // -----------------------------------------------------------------------
    // The button is an InkWell that contains the text “Approve”.
    final Finder approveButton = find.widgetWithText(InkWell, 'Approve').first;
    // Ensure the button is visible (the list may be scrollable).
    await tester.ensureVisible(approveButton);
    await tester.tap(approveButton);
    // Let any async work (SnackBar, state updates) settle.
    await tester.pumpAndSettle();

    // -----------------------------------------------------------------------
    // 4️⃣  Verify the side‑effect.
    // -----------------------------------------------------------------------
    // The dummy implementation shows a SnackBar with the request id and the
    // performed action.  This is the only observable effect in the current
    // code, so we assert that the SnackBar appears with the expected text.
    expect(
      find.textContaining('Request REQ_001 marked as Approved'),
      findsOneWidget,
    );

    // (Optional) If the real implementation were to write to Firestore,
    // we could also verify the document update here:
    // final doc = await fs.collection('room_change_requests').doc('REQ_001').get();
    // expect(doc.data()?['status'], equals('Approved'));
  });
}
