import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/room/screens/room_availability_screen.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/test_users.dart';

void main() {
  testWidgets('TC37 - Room Availability shows correct app bar title',
      (WidgetTester tester) async {
    // Preconditions: Student is logged in
    final env = await pumpApp(
      tester,
      const RoomAvailabilityScreen(),
      user: testStudent, // role: student
    );

    // Wait for any async work (e.g., Firestore reads) to finish
    await tester.pumpAndSettle();

    // Verify that the AppBar title is exactly "Room Availabilities"
    expect(find.text('Room Availabilities'), findsOneWidget);
  });
}
