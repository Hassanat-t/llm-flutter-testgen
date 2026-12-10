import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/home/home_screen.dart';
import 'package:newhms/models/user_model.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC26 – Student cannot access All Issues from Dashboard',
      (WidgetTester tester) async {
    // -----------------------------------------------------------------------
    // Arrange – create a student user and seed it in the fake Firestore.
    // -----------------------------------------------------------------------
    final testStudent = UserModel(
      uid: 'stu123',
      email: 'student@example.com',
      firstName: 'John',
      lastName: 'Doe',
      username: 'jdoe',
      role: 'student',
      isActive: true,
      block: 'Bowlsant1',
      room: 'B1-05',
      phoneNumber: '1234567890',
    );

    final fs = FakeFirebaseFirestore();
    await fs
        .collection('users')
        .doc(testStudent.uid)
        .set(testStudent.toMap());

    // -----------------------------------------------------------------------
    // Act – pump the Dashboard (HomeScreen) with the student user.
    // -----------------------------------------------------------------------
    await pumpApp(tester, const HomeScreen(),
        firestore: fs, user: testStudent);

    // Verify the dashboard is displayed.
    expect(find.text('Dashboard'), findsOneWidget);

    // Find the "All Issues" category card.
    final allIssuesFinder = find.text('All\nIssues');
    expect(allIssuesFinder, findsOneWidget);

    // Ensure the card is visible (it is inside a scroll view).
    await tester.ensureVisible(allIssuesFinder);
    await tester.tap(allIssuesFinder);
    await tester.pumpAndSettle();

    // -----------------------------------------------------------------------
    // Assert – a snackbar with the access‑denied message is shown and we stay
    // on the same screen.
    // -----------------------------------------------------------------------
    expect(find.text('You do not have access to this feature'), findsOneWidget);
    // The Dashboard title should still be present, meaning navigation did not occur.
    expect(find.text('Dashboard'), findsOneWidget);
  });
}
