import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/student/screen/raise_issue_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC42 - Raise Issue successfully adds document to issues collection', (WidgetTester tester) async {
    final env = await pumpApp(
      tester,
      const RaiseIssueScreen(),
      user: testStudent,
    );

    // Select an issue type from the dropdown
    final issueDropdownFinder = find.byKey(const Key('raise_issue_type'));
    await tester.ensureVisible(issueDropdownFinder);
    await tester.tap(issueDropdownFinder);
    await tester.pumpAndSettle();

    final issueItemFinder = find.text('Bathroom').last;
    await tester.tap(issueItemFinder);
    await tester.pumpAndSettle();

    // Enter comment
    final commentFieldFinder = find.byKey(const Key('raise_issue_comment'));
    await tester.ensureVisible(commentFieldFinder);
    await tester.enterText(commentFieldFinder, 'The tap is leaking continuous water.');
    await tester.pumpAndSettle();

    // Tap Submit
    final submitButtonFinder = find.byKey(const Key('raise_issue_submit'));
    await tester.ensureVisible(submitButtonFinder);
    await tester.tap(submitButtonFinder);
    await tester.pumpAndSettle();

    // Verify expected result
    expect(find.text('Issue submitted successfully!'), findsOneWidget);

    // Verify document added to Firestore issues collection
    final issuesSnapshot = await env.firestore.collection('issues').get();
    expect(issuesSnapshot.docs.length, 1);

    final issueData = issuesSnapshot.docs.first.data();
    expect(issueData['uid'], testStudent.uid);
    expect(issueData['issueType'], 'Bathroom');
    expect(issueData['comment'], 'The tap is leaking continuous water.');
  });
}
