import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:newhms/models/user_model.dart';
import 'package:newhms/features/student/screen/change_room_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC45 – Change Room shows the current block and room for a logged‑in student',
    (WidgetTester tester) async {
      // ----------------------------------------------------------------------
      // 1️⃣  Prepare a student user that matches the pre‑condition:
      //     Block = "B", Room = "201"
      // ----------------------------------------------------------------------
      final student = UserModel(
        uid: 'student_001',
        email: 'student@example.com',
        role: 'student',
        firstName: 'John',
        lastName: 'Doe',
        phoneNumber: '+1234567890',
        block: 'B',
        room: '201',
        // add any other required fields with dummy data
      );

      // ----------------------------------------------------------------------
      // 2️⃣  Seed the fake Firestore with this user (the screen reads the user
      //     from the `users` collection).
      // ----------------------------------------------------------------------
      final fs = FakeFirebaseFirestore();
      await seedUser(fs, student);

      // ----------------------------------------------------------------------
      // 3️⃣  Pump the ChangeRoomScreen inside the test harness.
      // ----------------------------------------------------------------------
      final env = await pumpApp(
        tester,
        const ChangeRoomScreen(),
        user: student,
        firestore: fs,
        // a mock auth is not needed for this test, but pumpApp expects one;
        // we give it a default instance.
        auth: MockFirebaseAuth(mockUser: MockUser(uid: student.uid)),
      );

      // ----------------------------------------------------------------------
      // 4️⃣  Verify that the block and room fields are pre‑filled with the
      //     student's own values.
      // ----------------------------------------------------------------------
      // Block field
      final blockFinder = find.byKey(const Key('change_room_block'));
      expect(blockFinder, findsOneWidget);
      final blockField = tester.widget<TextFormField>(blockFinder);
      final blockValue = blockField.initialValue ??
          blockField.controller?.text ??
          '';
      expect(blockValue, equals('B'));

      // Room field
      final roomFinder = find.byKey(const Key('change_room_room'));
      expect(roomFinder, findsOneWidget);
      final roomField = tester.widget<TextFormField>(roomFinder);
      final roomValue = roomField.initialValue ??
          roomField.controller?.text ??
          '';
      expect(roomValue, equals('201'));

      // ----------------------------------------------------------------------
      // 5️⃣  (Optional) ensure no unexpected navigation happened.
      // ----------------------------------------------------------------------
      expect(env.provider.currentUser?.uid, equals(student.uid));
    },
  );
}
