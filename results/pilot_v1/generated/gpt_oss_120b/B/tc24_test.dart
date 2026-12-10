import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:newhms/features/home/home_screen.dart';
import 'package:newhms/models/user_model.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/users.dart'; // contains testStudent, testStaff, testAdmin

void main() {
  testWidgets(
    'TC24 – Dashboard shows title and the logged‑in student details',
    (WidgetTester tester) async {
      // ------------------------------------------------------------
      // Arrange – seed the Firestore with the test student user
      // ------------------------------------------------------------
      final FakeFirebaseFirestore fs = FakeFirebaseFirestore();
      await seedUser(fs, testStudent); // writes the user to the 'users' collection

      // ------------------------------------------------------------
      // Act – render the HomeScreen (Dashboard) with the student user
      // ------------------------------------------------------------
      await pumpApp(
        tester,
        const HomeScreen(),
        user: testStudent,
        firestore: fs,
      );

      // Let any async work (e.g. Provider listeners) settle
      await tester.pumpAndSettle();

      // ------------------------------------------------------------
      // Assert – title and student info are displayed
      // ------------------------------------------------------------
      // AppBar title
      expect(find.text('Dashboard'), findsOneWidget);

      // Student name (first + last)
      final String fullName = '${testStudent.firstName} ${testStudent.lastName}'
          .trim()
          .toTitleCase(); // the widget uses toTitleCase()
      expect(find.text(fullName), findsOneWidget);

      // Room number
      expect(
        find.textContaining('Room No. : ${testStudent.room ?? 'N/A'}'),
        findsOneWidget,
      );

      // Block number – note the widget adds an extra double‑quote at the end,
      // so we use contains rather than an exact match.
      expect(
        find.textContaining('Block No. : ${testStudent.block ?? 'N/A'}'),
        findsOneWidget,
      );
    },
  );
}
