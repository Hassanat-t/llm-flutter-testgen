// test/generated/raise_issue/student/raise_issue_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/student/screen/raise_issue_screen.dart';
import 'package:newhms/models/user_model.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import '../../../helpers/pump_app.dart';

// Helpers that exist in the project (assumed)
Future<void> seedUser(FakeFirebaseFirestore fs, UserModel user) async {
  await fs.collection('users').doc(user.uid).set(user.toJson());
}

void main() {
  testWidgets(
    'TC38 – Raise Issue screen shows all required fields for a student',
    (WidgetTester tester) async {
      // --------------------------------------------------------------
      // Arrange – create a fake Firestore and seed the logged‑in student
      // --------------------------------------------------------------
      final FakeFirebaseFirestore fs = FakeFirebaseFirestore();
      await seedUser(fs, testStudent); // testStudent is a ready‑made UserModel

      // --------------------------------------------------------------
      // Act – pump the RaiseIssueScreen with the student user
      // --------------------------------------------------------------
      await pumpApp(
        tester,
        const RaiseIssueScreen(),
        user: testStudent,
        firestore: fs,
      );
      // Let any async UI work finish
      await tester.pumpAndSettle();

      // --------------------------------------------------------------
      // Assert – all expected UI elements are present
      // --------------------------------------------------------------

      // Static labels (found by visible text)
      expect(find.text('Room Number'), findsOneWidget);
      expect(find.text('Block Number'), findsOneWidget);
      expect(find.text('Your Email ID'), findsOneWidget);
      expect(find.text('Phone Number'), findsOneWidget);
      expect(find.text('Issue you are facing?'), findsOneWidget);

      // Comment field – identified by its key
      expect(find.byKey(const Key('raise_issue_comment')), findsOneWidget);

      // Submit button – identified by its key
      expect(find.byKey(const Key('raise_issue_submit')), findsOneWidget);
    },
  );
}
