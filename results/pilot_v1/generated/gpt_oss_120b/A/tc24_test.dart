import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:newhms/helpers/pump_app.dart';
import 'package:newhms/helpers/seed.dart'; // contains `seedUser`
import 'package:newhms/models/user_model.dart';
import 'package:newhms/features/dashboard/screens/dashboard_screen.dart';
import 'package:newhms/helpers/test_users.dart';

void main() {
  testWidgets(
    'TC24 – Dashboard shows title and the logged‑in student information',
    (WidgetTester tester) async {
      // ----------------------------------------------------------------------
      // Arrange – create a fake Firestore instance and seed the test student.
      // ----------------------------------------------------------------------
      final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();
      await seedUser(firestore, testStudent);

      // ----------------------------------------------------------------------
      // Act – pump the Dashboard screen as the logged‑in student.
      // ----------------------------------------------------------------------
      await pumpApp(
        tester,
        const DashboardScreen(),
        user: testStudent,
        firestore: firestore,
      );
      // Wait for any async work (e.g. Firestore reads, animations) to finish.
      await tester.pumpAndSettle();

      // ----------------------------------------------------------------------
      // Assert – the UI displays the expected title and student details.
      // ----------------------------------------------------------------------
      // Title
      expect(find.text('Dashboard'), findsOneWidget);

      // Student's first name
      expect(find.text(testStudent.firstName), findsOneWidget);

      // Block number (e.g. "Block Bowlsant1")
      expect(find.textContaining('Block ${testStudent.block}'), findsOneWidget);

      // Room number (e.g. "Room B1-05")
      expect(find.textContaining('Room ${testStudent.room}'), findsOneWidget);
    },
  );
}
