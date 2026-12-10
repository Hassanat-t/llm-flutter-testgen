import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:newhms/models/user_model.dart';
import 'package:newhms/features/student/screen/profile_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC48 – Profile screen shows the student\'s full name, room and block',
    (WidgetTester tester) async {
      // --------------------------------------------------------------
      // 1️⃣  Prepare a fake Firestore that contains the test student.
      // --------------------------------------------------------------
      final FakeFirebaseFirestore fs = FakeFirebaseFirestore();
      await seedUser(fs, testStudent); // `seedUser` writes the user to the
                                      // 'users' collection; it is defined
                                      // in the test helpers of the project.

      // --------------------------------------------------------------
      // 2️⃣  Pump the ProfileScreen with the fake auth/firestore and the
      //     already‑logged‑in student (the `pumpApp` helper creates the
      //     MaterialApp, ScreenUtilInit, UserProvider, etc.).
      // --------------------------------------------------------------
      await pumpApp(
        tester,
        const ProfileScreen(),
        user: testStudent,
        firestore: fs,
      );

      // Let any asynchronous work (Provider init, widget rebuilds…) finish.
      await tester.pumpAndSettle();

      // --------------------------------------------------------------
      // 3️⃣  Verify the UI shows the expected information.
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
