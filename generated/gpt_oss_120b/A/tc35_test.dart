import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:newhms/features/student/screen/room_availability.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC35 - Room Availability shows "Available" for Room 101 '
      '(capacity 2, current capacity 1) for a student user', (WidgetTester tester) async {
    // Arrange: create a fake Firestore instance and seed required data.
    final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();

    // Seed the logged‑in student user (provided by the test helpers).
    await seedUser(firestore, testStudent);

    // Seed the room document that the screen reads.
    await firestore.collection('rooms').doc('room_101').set({
      'roomNumber': '101',
      'capacity': 2,
      'currentCapacity': 1,
    });

    // Act: pump the Room Availability screen with the seeded Firestore and the test student.
    await pumpApp(
      tester,
      const RoomAvailabilityScreen(),
      firestore: firestore,
      user: testStudent,
    );

    // Ensure any async loading finishes.
    await tester.pumpAndSettle();

    // Assert: the UI shows Room 101 with the status "Available".
    // Find the widget that displays the room identifier.
    final Finder roomLabel = find.textContaining('101');
    expect(roomLabel, findsOneWidget);

    // The status text should be a descendant of the same list item (or similar widget).
    final Finder statusLabel = find.descendant(
      of: find.ancestor(of: roomLabel, matching: find.byType(ListTile)),
      matching: find.text('Available'),
    );

    expect(statusLabel, findsOneWidget);
  });
}
