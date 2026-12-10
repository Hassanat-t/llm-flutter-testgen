import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/student/screen/room_availability.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/users.dart'; // contains testStudent, testStaff, testAdmin

void main() {
  testWidgets(
    'TC36 – Room Availability: Room 102 shows status "Unavailable" for a student user',
    (WidgetTester tester) async {
      // Arrange – pump the RoomAvailabilityScreen with a student user.
      await pumpApp(tester, const RoomAvailabilityScreen(), user: testStudent);
      // Let any async work (e.g., provider loading) settle.
      await tester.pumpAndSettle();

      // Act – locate the widgets that display the room number and its status.
      final room102Finder = find.text('Room no. - 102');
      final unavailableFinder = find.text('Unavailable');
      final availableFinder = find.text('Available');

      // Assert – the screen shows the expected information.
      expect(room102Finder, findsOneWidget,
          reason: 'Room 102 should be rendered on the screen');
      expect(unavailableFinder, findsOneWidget,
          reason: 'Room 102 is fully occupied, so its status must be "Unavailable"');
      expect(availableFinder, findsOneWidget,
          reason: 'Room 101 is not full, therefore its status should be "Available"');
    },
  );
}
