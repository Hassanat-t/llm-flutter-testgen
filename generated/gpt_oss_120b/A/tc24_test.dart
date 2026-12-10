// test/generated/dashboard/student/dashboard_student_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/home/home_screen.dart';
import 'package:newhms/models/user_model.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/seed_user.dart';

void main() {
  testWidgets('TC24 – Dashboard shows student name, room and block',
      (WidgetTester tester) async {
    // Arrange: create a fake Firestore and seed the logged‑in student.
    final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();
    await seedUser(firestore, testStudent);

    // Act: pump the Dashboard (HomeScreen) with the test student.
    await pumpApp(
      tester,
      const HomeScreen(),
      user: testStudent,
      firestore: firestore,
    );

    // Allow any async UI work (e.g., Firestore reads) to settle.
    await tester.pumpAndSettle();

    // Assert: the title and the student's details are displayed.
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.textContaining(testStudent.firstName), findsOneWidget);
    expect(find.textContaining(testStudent.room), findsOneWidget);
    expect(find.textContaining(testStudent.block), findsOneWidget);
  });
}
