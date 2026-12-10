import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:newhms/features/student/screen/room_availability.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/users.dart'; // provides testStudent

void main() {
  testWidgets(
    'TC36 – Room 102 shows status "Unavailable" when capacity is full',
    (WidgetTester tester) async {
      // ----------------------------------------------------------------------
      // 1️⃣  Set‑up a fake Firestore instance and seed the required data.
      // ----------------------------------------------------------------------
      final FakeFirebaseFirestore fs = FakeFirebaseFirestore();

      // Seed the logged‑in student user (required by the app’s UserProvider).
      await seedUser(fs, testStudent);

      // Seed the room document that the screen will read.
      // Collection name is assumed to be 'rooms' – adjust if the real app uses a
      // different name.
      await fs.collection('rooms').doc('102').set({
        'roomNumber': '102',
        'capacity': 3,
        'currentCapacity': 3,
      });

      // ----------------------------------------------------------------------
      // 2️⃣  Pump the RoomAvailabilityScreen inside the test harness.
      // ----------------------------------------------------------------------
      final env = await pumpApp(
        tester,
        const RoomAvailabilityScreen(),
        user: testStudent,
        firestore: fs,
      );

      // Let any async UI work (e.g. Firestore listeners) settle.
      await tester.pumpAndSettle();

      // ----------------------------------------------------------------------
      // 3️⃣  Verify that the UI displays “Unavailable” for Room 102.
      // ----------------------------------------------------------------------
      // Find the widget that contains the room identifier.
      final Finder room102Finder = find.textContaining('Room 102');
      expect(room102Finder, findsOneWidget,
          reason: 'The screen should list Room 102.');

      // Ensure the widget is visible before searching inside it.
      await tester.ensureVisible(room102Finder);
      await tester.pumpAndSettle();

      // Within the room widget, look for the status text.
      final Finder unavailableFinder = find.descendant(
        of: room102Finder,
        matching: find.text('Unavailable'),
      );

      expect(unavailableFinder, findsOneWidget,
          reason:
              'When currentCapacity equals capacity, the status must be “Unavailable”.');
    },
  );
}
