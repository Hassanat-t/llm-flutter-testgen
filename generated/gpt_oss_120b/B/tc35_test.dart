// test/generated/room_availability/TC35/room_availability_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:newhms/features/student/screen/room_availability.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/users.dart'; // provides testStudent
import '../../../helpers/seed.dart'; // provides seedUser

void main() {
  testWidgets('TC35 – Room 101 shows status "Available"', (WidgetTester tester) async {
    // -----------------------------------------------------------------------
    // Arrange – set up a fake Firestore with the logged‑in student already stored
    // -----------------------------------------------------------------------
    final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();
    await seedUser(firestore, testStudent);

    // -----------------------------------------------------------------------
    // Act – pump the RoomAvailabilityScreen as the student user
    // -----------------------------------------------------------------------
    final env = await pumpApp(
      tester,
      const RoomAvailabilityScreen(),
      user: testStudent,
      firestore: firestore,
    );
    await tester.pumpAndSettle();

    // -----------------------------------------------------------------------
    // Assert – the card for room 101 contains the text "Available"
    // -----------------------------------------------------------------------
    // Find the RoomCard that displays "Room no. - 101"
    final Finder roomNoFinder = find.textContaining('Room no. - 101');
    expect(roomNoFinder, findsOneWidget);

    // Ascend to the enclosing RoomCard widget
    final Finder roomCardFinder = find.ancestor(
      of: roomNoFinder,
      matching: find.byType(RoomCard),
    );
    expect(roomCardFinder, findsOneWidget);

    // Within that card, look for the status text "Available"
    final Finder availableFinder = find.descendant(
      of: roomCardFinder,
      matching: find.text('Available'),
    );
    expect(availableFinder, findsOneWidget);
  });
}
