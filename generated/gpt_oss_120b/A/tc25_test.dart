import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:newhms/features/home/home_screen.dart';
import 'package:newhms/features/student/screen/room_availability.dart';
import 'package:newhms/models/user_model.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC25 – Student taps "Room Availability" on Dashboard and is taken to the Room Availabilities screen',
    (WidgetTester tester) async {
      // ----------------------------------------------------------------------
      // Arrange – set up a fake Firestore and seed the logged‑in student user.
      // ----------------------------------------------------------------------
      final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();
      await seedUser(firestore, testStudent); // writes the user to the 'users' collection

      // ----------------------------------------------------------------------
      // Act – pump the Dashboard (HomeScreen) with the student user.
      // ----------------------------------------------------------------------
      final env = await pumpApp(
        tester,
        const HomeScreen(),
        user: testStudent,
        firestore: firestore,
      );

      // Verify the Dashboard is displayed.
      expect(find.byType(HomeScreen), findsOneWidget);

      // ----------------------------------------------------------------------
      // Find the navigation widget for Room Availability.
      // ----------------------------------------------------------------------
      final roomAvailabilityFinder = find.text('Room Availability');
      expect(roomAvailabilityFinder, findsOneWidget);

      // Ensure the widget is visible (in case it is in a scrollable list) and tap it.
      await tester.ensureVisible(roomAvailabilityFinder);
      await tester.tap(roomAvailabilityFinder);
      await tester.pumpAndSettle();

      // ----------------------------------------------------------------------
      // Assert – the Room Availability screen is now shown.
      // ----------------------------------------------------------------------
      expect(find.byType(RoomAvailabilityScreen), findsOneWidget);
    },
  );
}
