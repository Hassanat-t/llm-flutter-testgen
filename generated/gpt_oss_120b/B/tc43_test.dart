import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:newhms/features/student/screen/raise_issue_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC43 – Raise Issue: shows "User data not loaded." when provider has no user',
    (WidgetTester tester) async {
      // ----------------------------------------------------------------------
      // Arrange – set up a fake Firestore and pump the screen with NO user
      // ----------------------------------------------------------------------
      final fakeFirestore = FakeFirebaseFirestore();

      // No user is seeded; the UserProvider will have `user == null`.
      await pumpApp(
        tester,
        const RaiseIssueScreen(),
        firestore: fakeFirestore,
      );

      // ----------------------------------------------------------------------
      // Act – fill the form fields and submit
      // ----------------------------------------------------------------------
      // 1. Choose an issue type from the dropdown.
      final dropdownFinder = find.byKey(const Key('raise_issue_type'));
      await tester.ensureVisible(dropdownFinder);
      await tester.tap(dropdownFinder);
      await tester.pumpAndSettle(); // wait for the dropdown menu to appear

      // Select the first option ("Bathroom").
      await tester.tap(find.text('Bathroom').last);
      await tester.pumpAndSettle();

      // 2. Enter a comment.
      const commentText = 'Leaking faucet in the bathroom';
      await tester.enterText(
        find.byKey(const Key('raise_issue_comment')),
        commentText,
      );
      await tester.pumpAndSettle();

      // 3. Tap the Submit button.
      final submitButtonFinder = find.byKey(const Key('raise_issue_submit'));
      await tester.ensureVisible(submitButtonFinder);
      await tester.tap(submitButtonFinder);
      await tester.pumpAndSettle(); // wait for SnackBar animation & async work

      // ----------------------------------------------------------------------
      // Assert – SnackBar is shown and no issue document is created
      // ----------------------------------------------------------------------
      expect(
        find.text('User data not loaded.'),
        findsOneWidget,
        reason: 'The screen should warn when the user is not loaded.',
      );

      // Verify that the 'issues' collection is still empty.
      final issuesSnapshot = await fakeFirestore.collection('issues').get();
      expect(issuesSnapshot.docs, isEmpty,
          reason: 'No issue should be written when user data is missing.');
    },
  );
}
