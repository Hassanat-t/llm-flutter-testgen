import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:newhms/features/student/screen/profile_screen.dart';
import 'package:newhms/models/user_model.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/users.dart';   // provides testStudent, testStaff, testAdmin
import '../../../helpers/seed.dart';    // provides seedUser(FakeFirebaseFirestore, UserModel)

void main() {
  testWidgets(
    'TC48 – Profile screen shows full name, room number and block number for a student',
    (WidgetTester tester) async {
      // --------------------------------------------------------------
      // Arrange – create a fake Firestore and seed it with the test student
      // --------------------------------------------------------------
      final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();
      await seedUser(firestore, testStudent);

      // --------------------------------------------------------------
      // Act – pump the ProfileScreen with the logged‑in student
      // --------------------------------------------------------------
      // pumpApp wraps the widget in MaterialApp, ScreenUtilInit, and a
      // UserProvider that holds the supplied user.
      await pumpApp(
        tester,
        const ProfileScreen(),
        firestore: firestore,
        user: testStudent,
      );

      // Let any async UI work (e.g. provider listeners) finish.
      await tester.pumpAndSettle();

      // --------------------------------------------------------------
      // Assert – verify that the UI displays the expected information
      // --------------------------------------------------------------

      // Full name: "<firstName> <lastName>"
      final fullNameFinder = find.text(
        '${testStudent.firstName} ${testStudent.lastName}',
      );
      expect(fullNameFinder, findsOneWidget);

      // Room number: "Room No - <room>"
      final roomFinder = find.text('Room No - ${testStudent.room}');
      expect(roomFinder, findsOneWidget);

      // Block number: "Block No - <block>"
      final blockFinder = find.text('Block No - ${testStudent.block}');
      expect(blockFinder, findsOneWidget);
    },
  );
}
