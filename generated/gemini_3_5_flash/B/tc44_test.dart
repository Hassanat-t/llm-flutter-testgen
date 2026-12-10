import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exceptions/mock_exceptions.dart';
import 'package:newhms/features/student/screen/raise_issue_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC44 - Raise Issue fails when Firestore write fails', (WidgetTester tester) async {
    final fs = FakeFirebaseFirestore();
    await seedUser(fs, testStudent);

    whenCalling(Invocation.method(#add, null))
        .on(fs.collection('issues'))
        .thenThrow(FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'));

    await pumpApp(
      tester,
      const RaiseIssueScreen(),
      user: testStudent,
      firestore: fs,
    );

    // Select issue type
    final issueTypeDropdown = find.byKey(const Key('raise_issue_type'));
    await tester.ensureVisible(issueTypeDropdown);
    await tester.tap(issueTypeDropdown);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Bathroom').last);
    await tester.pumpAndSettle();

    // Enter comment
    final commentField = find.byKey(const Key('raise_issue_comment'));
    await tester.ensureVisible(commentField);
    await tester.enterText(commentField, 'Tap is leaking continuously');
    await tester.pump();

    // Tap submit button
    final submitButton = find.byKey(const Key('raise_issue_submit'));
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    // Verify error message snackbar
    expect(find.text('Failed to submit issue.'), findsOneWidget);
  });
}
