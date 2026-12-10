/// test/generated/room_availability/room_availability_test.dart
///
/// TC34 – Verify that the Room Availability screen shows each room’s
/// number, capacity, current capacity and type for a logged‑in student.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/student/screen/room_availability.dart';
import 'package:newhms/models/user_model.dart';
import '../../../helpers/pump_app.dart';

// Fake Firebase imports
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';

void main() {
  testWidgets('TC34 – Room Availability shows room details', (WidgetTester tester) async {
    // -----------------------------------------------------------------------
    // 1️⃣  Prepare fake Firebase & seed required data
    // -----------------------------------------------------------------------
    final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();

    // Seed the logged‑in student user (required by the app’s UserProvider)
    await seedUser(firestore, testStudent);

    // Seed a few rooms – the fields used by the UI are inferred from the
    // implementation of `RoomAvailabilityScreen`. Adjust the field names if
    // they differ in the real code.
    await firestore.collection('rooms').add({
      'roomNo': 'A101',
      'capacity': 4,
      'currentCapacity': 2,
      'type': 'Deluxe',
    });
    await firestore.collection('rooms').add({
      'roomNo': 'B202',
      'capacity': 2,
      'currentCapacity': 1,
      'type': 'Standard',
    });

    // -----------------------------------------------------------------------
    // 2️⃣  Pump the app with the student user and the Room Availability screen
    // -----------------------------------------------------------------------
    final env = await pumpApp(
      tester,
      const RoomAvailabilityScreen(),
      user: testStudent,
      firestore: firestore,
    );

    // Wait for any async loading (e.g., Firestore streams) to settle.
    await tester.pumpAndSettle();

    // -----------------------------------------------------------------------
    // 3️⃣  Verify that each room card displays the expected information
    // -----------------------------------------------------------------------
    // First room (A101)
    expect(find.text('Room No.: A101'), findsOneWidget);
    expect(find.text('Capacity: 4'), findsOneWidget);
    expect(find.text('Current Capacity: 2'), findsOneWidget);
    expect(find.text('Type: Deluxe'), findsOneWidget);

    // Second room (B202)
    expect(find.text('Room No.: B202'), findsOneWidget);
    expect(find.text('Capacity: 2'), findsOneWidget);
    expect(find.text('Current Capacity: 1'), findsOneWidget);
    expect(find.text('Type: Standard'), findsOneWidget);
  });
}
