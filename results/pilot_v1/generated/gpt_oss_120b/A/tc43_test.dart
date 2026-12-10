// test/generated/issue/raise_issue/tc43_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/issue/screens/raise_issue_screen.dart';
import 'package:newhms/models/user_model.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/test_users.dart';

void main() {
  testWidgets('TC43 – Raise Issue – shows error when user data not loaded',
      (WidgetTester tester) async {
    // -----------------------------------------------------------------------
    // Arrange – create a fake Firestore but do NOT seed the user document.
    // -----------------------------------------------------------------------
    final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();

    // Pump the Raise Issue screen **without** providing a user to the provider.
    // The `user` argument is intentionally left null to simulate "user data not
    // loaded".
    await pumpApp(
      tester,
      const RaiseIssueScreen(),
      firestore: firestore,
      user: null, // <-- no user in UserProvider
    );

    // -----------------------------------------------------------------------
    // Act – fill the form fields and submit.
    // -----------------------------------------------------------------------
    // Issue type (assumed to be a simple TextField for the test)
    await tester.ensureVisible(find.byKey(const Key('raise_issue_type')));
    await tester.enterText(
        find.byKey(const Key('raise_issue_type')), 'Plumbing');

    // Issue comment
    await tester.ensureVisible(find.byKey(const Key('raise_issue_comment')));
    await tester.enterText(
        find.byKey(const Key('raise_issue_comment')),
        'Leaking pipe in the bathroom');

    // Submit button
    await tester.ensureVisible(find.byKey(const Key('raise_issue_submit')));
    await tester.tap(find.byKey(const Key('raise_issue_submit')));
    await tester.pumpAndSettle();

    // -----------------------------------------------------------------------
    // Assert – error message is shown and no issue document was created.
    // -----------------------------------------------------------------------
    // The UI should display the exact error text.
    expect(find.text('User data not loaded.'), findsOneWidget);

    // Verify that the 'issues' collection is still empty.
    final issuesSnapshot = await firestore.collection('issues').get();
    expect(issuesSnapshot.docs, isEmpty);
  });
}
