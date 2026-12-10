import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/student/screen/room_availability.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/users.dart'; // contains testStudent, testStaff, testAdmin

void main() {
  testWidgets(
    'Room Availability shows each room\'s number, capacity, current capacity and type for a student user',
    (WidgetTester tester) async {
      // Arrange: log in as a student and show the RoomAvailabilityScreen.
      // The screen uses hard‑coded dummy data, so no Firestore seeding is required.
      await pumpApp(tester, const RoomAvailabilityScreen(), user: testStudent);
      // Let any pending animations settle.
      await tester.pumpAndSettle();

      // Assert: first room card displays the correct information.
      expect(find.text('Room no. - 101'), findsOneWidget);
      expect(find.text('Capacity: 2'), findsOneWidget);
      expect(find.text('Current Capacity: 1'), findsOneWidget);
      expect(find.text('Type: 2 man room'), findsOneWidget);

      // Assert: second room card displays the correct information.
      expect(find.text('Room no. - 102'), findsOneWidget);
      expect(find.text('Capacity: 3'), findsOneWidget);
      expect(find.text('Current Capacity: 3'), findsOneWidget);
      expect(find.text('Type: 3 man room'), findsOneWidget);
    },
  );
}
