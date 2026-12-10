// test/generated/dashboard/default/tc25_dashboard_room_availability_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/dashboard/screens/dashboard_screen.dart';
import 'package:newhms/models/user_model.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/users.dart';

void main() {
  testWidgets('TC25 – Student taps "Room Availability" and is taken to the Room Availabilities screen',
      (WidgetTester tester) async {
    // Arrange: pump the Dashboard screen with a logged‑in student.
    final env = await pumpApp(
      tester,
      const DashboardScreen(),
      user: testStudent, // role: student
    );

    // Act: find the "Room Availability" button (by its visible text) and tap it.
    final roomAvailabilityFinder = find.text('Room Availability');
    expect(roomAvailabilityFinder, findsOneWidget,
        reason: 'The Dashboard must contain a button labelled "Room Availability".');

    // If the button could be off‑screen, make sure it is visible.
    await tester.ensureVisible(roomAvailabilityFinder);
    await tester.tap(roomAvailabilityFinder);
    await tester.pumpAndSettle(); // wait for navigation & any async work.

    // Assert: the Room Availabilities screen is displayed.
    // The screen is expected to have a title widget with this exact text.
    final roomAvailabilitiesTitle = find.text('Room Availabilities');
    expect(roomAvailabilitiesTitle, findsOneWidget,
        reason: 'After tapping the button the app should navigate to the Room Availabilities screen.');
  });
}
