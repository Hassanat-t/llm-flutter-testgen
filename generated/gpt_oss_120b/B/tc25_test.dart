import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/home/home_screen.dart';
import 'package:newhms/features/student/screen/room_availability.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/test_users.dart'; // provides testStudent

void main() {
  testWidgets(
    'TC25 – Student taps "Room Availability" on Dashboard and is taken to the Room Availabilities screen',
    (WidgetTester tester) async {
      // -------------------------------------------------
      // Arrange – render the Dashboard with a logged‑in student
      // -------------------------------------------------
      final env = await pumpApp(
        tester,
        const HomeScreen(),
        user: testStudent, // ready‑made UserModel with role 'student'
      );

      // -------------------------------------------------
      // Act – locate the CategoryCard for “Room Availability” and tap it
      // -------------------------------------------------
      final roomAvailabilityCard = find.text('Room\nAvailability');
      expect(roomAvailabilityCard, findsOneWidget,
          reason: 'The Dashboard must show a card labelled “Room Availability”.');

      // The card may be off‑screen in a scroll view; make sure it is visible.
      await tester.ensureVisible(roomAvailabilityCard);
      await tester.tap(roomAvailabilityCard);
      await tester.pumpAndSettle(); // wait for navigation animation & async work

      // -------------------------------------------------
      // Assert – the RoomAvailabilityScreen is now displayed
      // -------------------------------------------------
      expect(find.byType(RoomAvailabilityScreen), findsOneWidget,
          reason: 'After tapping the card the app should navigate to RoomAvailabilityScreen.');
      // The Dashboard should no longer be in the widget tree.
      expect(find.byType(HomeScreen), findsNothing);
    },
  );
}
