import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:newhms/features/home/home_screen.dart';
import 'package:newhms/models/user_model.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/users.dart';
import '../../../helpers/seed.dart';

void main() {
  testWidgets(
    'TC24 – Dashboard shows title and the logged‑in student details',
    (WidgetTester tester) async {
      // --------------------------------------------------------------
      // 1️⃣  Prepare a fake Firestore and seed it with the test student.
      // --------------------------------------------------------------
      final FakeFirebaseFirestore fakeFs = FakeFirebaseFirestore();
      await seedUser(fakeFs, testStudent); // writes the user doc to 'users'

      // --------------------------------------------------------------
      // 2️⃣  Pump the HomeScreen (Dashboard) with the student already logged‑in.
      // --------------------------------------------------------------
      // pumpApp returns an environment object that contains the auth &
      // firestore instances, but we only need the widget tree for assertions.
      await pumpApp(
        tester,
        const HomeScreen(),
        user: testStudent,
        firestore: fakeFs,
      );

      // Let any async work (e.g. Provider loadUser) settle.
      await tester.pumpAndSettle();

      // --------------------------------------------------------------
      // 3️⃣  Verify UI elements.
      // --------------------------------------------------------------

      // AppBar title
      expect(find.text('Dashboard'), findsOneWidget);

      // Student name (first + last)
      final String fullName =
          '${testStudent.firstName} ${testStudent.lastName}'.toTitleCase();
      expect(find.text(fullName), findsOneWidget);

      // Room number
      expect(
        find.textContaining('Room No. : ${testStudent.room ?? 'N/A'}'),
        findsOneWidget,
      );

      // Block number (note the double space after the colon in the source)
      expect(
        find.textContaining('Block No. :  ${testStudent.block ?? 'N/A'}'),
        findsOneWidget,
      );
    },
  );
}
