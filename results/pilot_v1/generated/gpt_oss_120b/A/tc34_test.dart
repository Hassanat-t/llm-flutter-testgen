/// test/generated/room_availability/student/tc34_test.dart
///
/// TC34 – Verify that the Room Availability screen shows each room’s
/// number, capacity, current capacity and type for a logged‑in student.
///
/// The test uses the shared `pumpApp` helper which wraps the widget in a
/// MaterialApp, ScreenUtilInit and a `UserProvider`.  All Firebase services
/// are faked (MockFirebaseAuth & FakeFirebaseFirestore).

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/helpers/pump_app.dart';
import 'package:newhms/models/user_model.dart';
import 'package:newhms/features/room/screens/room_availability_screen.dart';
import 'package:cloud_firestore_mocks/cloud_firestore_mocks.dart';

void main() {
  testWidgets('TC34 – Room Availability shows room details', (WidgetTester tester) async {
    // -----------------------------------------------------------------------
    // 1️⃣  Prepare fake Firestore with the logged‑in student and a few rooms.
    // -----------------------------------------------------------------------
    final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();

    // Seed the student user (required by the screen’s provider).
    await firestore
        .collection('users')
        .doc(testStudent.uid)
        .set(testStudent.toJson());

    // Seed some rooms – the UI is expected to render a card for each.
    await firestore.collection('rooms').add({
      'roomNumber': '101',
      'capacity': 4,
      'currentCapacity': 2,
      'type': 'Single',
    });
    await firestore.collection('rooms').add({
      'roomNumber': '202',
      'capacity': 6,
      'currentCapacity': 5,
      'type': 'Double',
    });

    // -----------------------------------------------------------------------
    // 2️⃣  Pump the Room Availability screen as a logged‑in student.
    // -----------------------------------------------------------------------
    await pumpApp(
      tester,
      const RoomAvailabilityScreen(),
      user: testStudent,
      firestore: firestore,
    );

    // Wait for any async loading (Firestore reads, animations, etc.).
    await tester.pumpAndSettle();

    // -----------------------------------------------------------------------
    // 3️⃣  Verify that a card exists for each seeded room and that it shows
    //     the required fields.
    // -----------------------------------------------------------------------
    // Helper to locate a card by its room number text.
    Finder roomCard(String number) => find.ancestor(
          of: find.text('Room $number'),
          matching: find.byType(Card),
        );

    // Room 101 expectations.
    expect(find.text('Room 101'), findsOneWidget);
    expect(find.text('Capacity: 4'), findsOneWidget);
    expect(find.text('Current: 2'), findsOneWidget);
    expect(find.text('Type: Single'), findsOneWidget);
    expect(roomCard('101'), findsOneWidget);

    // Room 202 expectations.
    expect(find.text('Room 202'), findsOneWidget);
    expect(find.text('Capacity: 6'), findsOneWidget);
    expect(find.text('Current: 5'), findsOneWidget);
    expect(find.text('Type: Double'), findsOneWidget);
    expect(roomCard('202'), findsOneWidget);

    // Ensure that exactly two room cards are rendered.
    expect(find.byType(Card), findsNWidgets(2));
  });
}
