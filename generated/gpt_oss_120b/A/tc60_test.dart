import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/admin/screen/room_change_request_screen.dart';
import 'package:newhms/models/user_model.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC60 – Staff approves a pending room‑change request',
      (WidgetTester tester) async {
    // -----------------------------------------------------------------------
    // 1️⃣  Set up fake Firestore and seed required data
    // -----------------------------------------------------------------------
    final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();

    // Seed the staff user (the one that will be logged in)
    await seedUser(firestore, testStaff);

    // Seed the student user – the request references this uid
    await seedUser(firestore, testStudent);

    // Create a pending room‑change request and keep its document id
    final DocumentReference requestRef = await firestore
        .collection('room_change_requests')
        .add({
      'studentId': testStudent.uid,
      'block': testStudent.block,
      'room': testStudent.room,
      'reason': 'Need a larger room',
      'status': 'pending',
      'createdAt': Timestamp.now(),
    });
    final String requestId = requestRef.id;

    // -----------------------------------------------------------------------
    // 2️⃣  Pump the screen with the staff user
    // -----------------------------------------------------------------------
    final env = await pumpApp(
      tester,
      const RoomChangeRequestScreen(),
      user: testStaff,
      firestore: firestore,
    );

    // -----------------------------------------------------------------------
    // 3️⃣  Interact – tap the Approve button for the pending request
    // -----------------------------------------------------------------------
    // The UI shows each request with an “Approve” button (text button).
    // We locate the button that belongs to our seeded request.
    // Assuming the button text is unique per request, we can simply find it.
    final approveButton = find.widgetWithText(ElevatedButton, 'Approve');

    // Make sure the button is on‑screen (some lists are scrollable)
    await tester.ensureVisible(approveButton);
    await tester.tap(approveButton);
    await tester.pumpAndSettle();

    // -----------------------------------------------------------------------
    // 4️⃣  Verify – the request status is now “approved” in Firestore
    // -----------------------------------------------------------------------
    final DocumentSnapshot updatedSnap =
        await firestore.collection('room_change_requests').doc(requestId).get();

    expect(updatedSnap.exists, isTrue);
    expect(updatedSnap.get('status'), equals('approved'));
  });
}
