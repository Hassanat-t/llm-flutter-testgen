import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/admin/screen/room_change_request_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('Approve pending room change request updates status in database', (WidgetTester tester) async {
    final fs = FakeFirebaseFirestore();
    await seedUser(fs, testStaff);

    // Precondition: Seed one pending room change request
    await fs.collection('room_change_requests').add({
      'userId': testStudent.uid,
      'userName': 'Test Student',
      'currentBlock': testStudent.block,
      'currentRoom': testStudent.room,
      'requestedBlock': 'Bowlsant2',
      'requestedRoom': 'B2-10',
      'reason': 'Want to move closer to friends',
      'status': 'pending',
    });

    await pumpApp(
      tester,
      const RoomChangeRequestScreen(),
      user: testStaff,
      firestore: fs,
    );
    await tester.pumpAndSettle();

    // Step: Tap Approve on the request
    final approveBtn = find.text('Approve');
    final approveTextBtn = find.textContaining('Approve');
    final checkIconBtn = find.byIcon(Icons.check);

    if (approveBtn.evaluate().isNotEmpty) {
      await tester.ensureVisible(approveBtn.first);
      await tester.tap(approveBtn.first);
    } else if (approveTextBtn.evaluate().isNotEmpty) {
      await tester.ensureVisible(approveTextBtn.first);
      await tester.tap(approveTextBtn.first);
    } else if (checkIconBtn.evaluate().isNotEmpty) {
      await tester.ensureVisible(checkIconBtn.first);
      await tester.tap(checkIconBtn.first);
    }

    await tester.pumpAndSettle();

    // Expected result: The request's status is saved as approved in the database
    final snapshot = await fs.collection('room_change_requests').get();
    expect(snapshot.docs.isNotEmpty, isTrue);

    final status = snapshot.docs.first.data()['status'].toString().toLowerCase();
    expect(status, equals('approved'));
  });
}
