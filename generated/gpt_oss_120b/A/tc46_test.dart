// test/generated/change_room/student/tc46_change_room_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:newhms/features/student/screen/change_room_screen.dart';
import 'package:newhms/models/user_model.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/users.dart';
import '../../../helpers/seed.dart';

void main() {
  testWidgets(
    'TC46 – Change Room: selecting blocks shows the correct room list',
    (WidgetTester tester) async {
      // ----------------------------------------------------------------------
      // Arrange – set up fake Firestore with the required data
      // ----------------------------------------------------------------------
      final FakeFirebaseFirestore fs = FakeFirebaseFirestore();

      // Seed the logged‑in student user
      await seedUser(fs, testStudent);

      // Seed rooms for Block A
      await fs.collection('rooms').add({'block': 'A', 'room': '101'});
      await fs.collection('rooms').add({'block': 'A', 'room': '102'});
      await fs.collection('rooms').add({'block': 'A', 'room': '103'});

      // Seed rooms for Block B
      await fs.collection('rooms').add({'block': 'B', 'room': '201'});
      await fs.collection('rooms').add({'block': 'B', 'room': '202'});
      await fs.collection('rooms').add({'block': 'B', 'room': '203'});

      // ----------------------------------------------------------------------
      // Act – pump the ChangeRoomScreen as a logged‑in student
      // ----------------------------------------------------------------------
      await pumpApp(
        tester,
        const ChangeRoomScreen(),
        user: testStudent,
        firestore: fs,
      );

      // ----------------------------------------------------------------------
      // Step 1 – select Block A and open the room selector
      // ----------------------------------------------------------------------
      // Open block dropdown
      await tester.tap(find.byKey(const Key('change_room_block')));
      await tester.pumpAndSettle();

      // Choose block "A"
      await tester.tap(find.text('A').last);
      await tester.pumpAndSettle();

      // Open room dropdown
      await tester.ensureVisible(find.byKey(const Key('change_room_room')));
      await tester.tap(find.byKey(const Key('change_room_room')));
      await tester.pumpAndSettle();

      // Verify rooms for Block A are displayed
      expect(find.text('101'), findsOneWidget);
      expect(find.text('102'), findsOneWidget);
      expect(find.text('103'), findsOneWidget);

      // ----------------------------------------------------------------------
      // Step 2 – select Block B and open the room selector again
      // ----------------------------------------------------------------------
      // Open block dropdown again
      await tester.tap(find.byKey(const Key('change_room_block')));
      await tester.pumpAndSettle();

      // Choose block "B"
      await tester.tap(find.text('B').last);
      await tester.pumpAndSettle();

      // Open room dropdown again
      await tester.ensureVisible(find.byKey(const Key('change_room_room')));
      await tester.tap(find.byKey(const Key('change_room_room')));
      await tester.pumpAndSettle();

      // Verify rooms for Block B are displayed
      expect(find.text('201'), findsOneWidget);
      expect(find.text('202'), findsOneWidget);
      expect(find.text('203'), findsOneWidget);
    },
  );
}
