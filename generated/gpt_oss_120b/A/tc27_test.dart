import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/home/home_screen.dart';
import '../../../helpers/pump_app.dart';
import 'package:newhms/models/user_model.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';

void main() {
  testWidgets('TC27 - Student cannot access Staff Members from Dashboard',
      (WidgetTester tester) async {
    // Arrange: show the Dashboard (HomeScreen) with a logged‑in student.
    final env = await pumpApp(
      tester,
      const HomeScreen(),
      user: testStudent, // ready‑made student user (role: student)
    );

    // Act: tap the "Staff Members" option on the dashboard.
    final staffMembersFinder = find.text('Staff Members');
    await tester.ensureVisible(staffMembersFinder);
    await tester.tap(staffMembersFinder);
    await tester.pumpAndSettle();

    // Assert: the access‑denied message is shown.
    expect(
      find.text('You do not have access to this feature'),
      findsOneWidget,
    );
  });
}
