import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/student/screen/room_availability.dart';
import 'package:newhms/models/user_model.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/seed_user.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';

void main() {
  testWidgets('TC37 - Room Availability shows correct app bar title',
      (WidgetTester tester) async {
    // Arrange: create a fake Firestore and seed the logged‑in student.
    final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();
    await seedUser(firestore, testStudent);

    // Act: pump the RoomAvailabilityScreen as the test student.
    await pumpApp(
      tester,
      const RoomAvailabilityScreen(),
      user: testStudent,
      firestore: firestore,
    );

    // Wait for any async work (e.g., Firestore reads) to settle.
    await tester.pumpAndSettle();

    // Assert: the AppBar title is displayed correctly.
    expect(find.text('Room Availabilities'), findsOneWidget);
  });
}
