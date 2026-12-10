import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/student/screen/raise_issue_screen.dart';
import '../../../helpers/pump_app.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:mock_exceptions/mock_exceptions.dart';
import 'package:firebase_core/firebase_core.dart';

void main() {
  testWidgets('TC44 – Raise Issue – Firestore write failure shows error SnackBar',
      (WidgetTester tester) async {
    // -----------------------------------------------------------------------
    // Arrange – set up a fake Firestore that throws on `add` to the `issues`
    // collection, and seed the test student user.
    // -----------------------------------------------------------------------
    final FakeFirebaseFirestore fakeFs = FakeFirebaseFirestore();

    // Seed the user document that UserProvider will load.
    await seedUser(fakeFs, testStudent);

    // Make the `add` call on the `issues` collection throw an exception.
    whenCalling(Invocation.method(#add, null))
        .on(fakeFs.collection('issues'))
        .thenThrow(FirebaseException(
          plugin: 'cloud_firestore',
          code: 'unavailable',
          message: 'Write failed',
        ));

    // Pump the RaiseIssueScreen with the student user and the faulty Firestore.
    await pumpApp(
      tester,
      const RaiseIssueScreen(),
      user: testStudent,
      firestore: fakeFs,
    );

    // -----------------------------------------------------------------------
    // Act – fill the form and submit.
    // -----------------------------------------------------------------------
    // Select an issue type from the dropdown.
    await tester.tap(find.byKey(const Key('raise_issue_type')));
    await tester.pumpAndSettle(); // wait for the dropdown menu to appear
    await tester.tap(find.text('Bathroom').first);
    await tester.pumpAndSettle();

    // Enter a comment.
    const String comment = 'Leaking pipe in the bathroom';
    await tester.enterText(
      find.byKey(const Key('raise_issue_comment')),
      comment,
    );

    // Ensure the submit button is visible (it already is, but keep pattern).
    await tester.ensureVisible(find.byKey(const Key('raise_issue_submit')));
    await tester.tap(find.byKey(const Key('raise_issue_submit')));
    await tester.pumpAndSettle(); // wait for async work & SnackBar

    // -----------------------------------------------------------------------
    // Assert – the failure SnackBar is shown.
    // -----------------------------------------------------------------------
    expect(find.text('Failed to submit issue.'), findsOneWidget);
  });
}
