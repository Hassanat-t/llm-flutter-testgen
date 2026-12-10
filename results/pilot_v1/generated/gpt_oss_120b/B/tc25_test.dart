import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/cupertino.dart';
import 'package:newhms/features/home/home_screen.dart';
import 'package:newhms/features/student/screen/room_availability.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC25 – Student taps "Room Availability" on Dashboard and is taken to the Room Availabilities screen',
    (WidgetTester tester) async {
      // Arrange: pump the Dashboard (HomeScreen) with a logged‑in student.
      // pumpApp wraps the widget in MaterialApp, provides a fake Firebase
      // environment and injects the supplied user into UserProvider.
      await pumpApp(tester, const HomeScreen(), user: testStudent);

      // Verify the Dashboard is displayed.
      expect(find.text('Dashboard'), findsOneWidget);

      // Act: locate the CategoryCard for "Room Availability" and tap it.
      // The card shows the category text with a newline.
      final roomAvailabilityFinder = find.text('Room\nAvailability');
      expect(roomAvailabilityFinder, findsOneWidget);

      await tester.tap(roomAvailabilityFinder);
      // Wait for navigation animation and any async work to finish.
      await tester.pumpAndSettle();

      // Assert: the RoomAvailabilityScreen is now in the widget tree.
      expect(find.byType(RoomAvailabilityScreen), findsOneWidget);
    },
  );
}
