import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/student/screen/raise_issue_screen.dart';
import 'package:newhms/models/user_model.dart';
import '../../../helpers/pump_app.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:mock_exceptions/mock_exceptions.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() {
  testWidgets(
    'TC44 – Raise Issue submission fails shows error message',
    (WidgetTester tester) async {
      // ---------- Arrange ----------
      // Fake Firestore instance
      final FakeFirebaseFirestore fs = FakeFirebaseFirestore();

      // Seed the logged‑in student user (provided by helpers)
      await seedUser(fs, testStudent);

      // Force a write failure on the 'issues' collection
      final CollectionReference issuesRef = fs.collection('issues');
      whenCalling(Invocation.method(#add, null))
          .on(issuesRef)
          .thenThrow(
            FirebaseException(
              plugin: 'cloud_firestore',
              code: 'unavailable',
              message: 'Write failed',
            ),
          );

      // ---------- Act ----------
      // Pump the Raise Issue screen as the test student
      await pumpApp(
        tester,
        const RaiseIssueScreen(),
        user: testStudent,
        firestore: fs,
      );

      // Fill in the form fields
      await tester.enterText(
        find.byKey(const Key('raise_issue_type')),
        'Maintenance',
      );
      await tester.enterText(
        find.byKey(const Key('raise_issue_comment')),
        'Leaky faucet in bathroom',
      );

      // Ensure the submit button is visible (forms may scroll)
      await tester.ensureVisible(
        find.byKey(const Key('raise_issue_submit')),
      );

      // Tap the submit button
      await tester.tap(find.byKey(const Key('raise_issue_submit')));
      await tester.pumpAndSettle();

      // ---------- Assert ----------
      // The expected error message should be displayed
      expect(find.text('Failed to submit issue.'), findsOneWidget);
    },
  );
}
