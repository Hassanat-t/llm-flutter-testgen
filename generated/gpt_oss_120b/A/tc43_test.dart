import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/student/screen/raise_issue_screen.dart';
import 'package:newhms/helpers/pump_app.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';

void main() {
  testWidgets(
    'TC43 – Raise Issue: shows "User data not loaded." when provider has no user',
    (WidgetTester tester) async {
      // ----------------------------------------------------------------------
      // Arrange – create a fake Firestore (empty) and pump the screen **without**
      // a user in the UserProvider.
      // ----------------------------------------------------------------------
      final FakeFirebaseFirestore fakeFs = FakeFirebaseFirestore();

      // No `user:` argument → provider's user is null.
      final env = await pumpApp(
        tester,
        const RaiseIssueScreen(),
        firestore: fakeFs,
      );

      // ----------------------------------------------------------------------
      // Act – fill the form fields and submit.
      // ----------------------------------------------------------------------
      // Issue type field
      final Finder typeField = find.byKey(const Key('raise_issue_type'));
      await tester.ensureVisible(typeField);
      await tester.enterText(typeField, 'Plumbing');

      // Issue comment field
      final Finder commentField = find.byKey(const Key('raise_issue_comment'));
      await tester.ensureVisible(commentField);
      await tester.enterText(commentField, 'Leaking pipe in bathroom');

      // Submit button
      final Finder submitBtn = find.byKey(const Key('raise_issue_submit'));
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);

      // Wait for any async work (SnackBar, navigation, etc.)
      await tester.pumpAndSettle();

      // ----------------------------------------------------------------------
      // Assert – error message is shown and no issue document was created.
      // ----------------------------------------------------------------------
      expect(find.text('User data not loaded.'), findsOneWidget,
          reason: 'The screen should inform the user that provider data is missing.');

      // Verify that the 'issues' collection is still empty.
      final issuesSnapshot = await fakeFs.collection('issues').get();
      expect(issuesSnapshot.docs, isEmpty,
          reason: 'No issue should be written when user data is not loaded.');
    },
  );
}
