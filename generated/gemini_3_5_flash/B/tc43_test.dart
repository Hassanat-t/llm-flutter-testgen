import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/student/screen/raise_issue_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC43 - User data not loaded error when submitting issue', (WidgetTester tester) async {
    // Pump app without passing a user so UserProvider holds null
    final env = await pumpApp(tester, const RaiseIssueScreen());

    // Select an issue type from dropdown
    final dropdownFinder = find.byKey(const Key('raise_issue_type'));
    await tester.ensureVisible(dropdownFinder);
    await tester.tap(dropdownFinder);
    await tester.pumpAndSettle();

    final itemFinder = find.text('Bathroom').last;
    await tester.tap(itemFinder);
    await tester.pumpAndSettle();

    // Enter comment
    final commentFinder = find.byKey(const Key('raise_issue_comment'));
    await tester.ensureVisible(commentFinder);
    await tester.enterText(commentFinder, 'The shower tap is leaking.');
    await tester.pumpAndSettle();

    // Tap submit button
    final submitFinder = find.byKey(const Key('raise_issue_submit'));
    await tester.ensureVisible(submitFinder);
    await tester.tap(submitFinder);
    await tester.pumpAndSettle();

    // Verify expected SnackBar is shown and no issue was written to Firestore
    expect(find.text('User data not loaded.'), findsOneWidget);

    final issuesDocs = await env.firestore.collection('issues').get();
    expect(issuesDocs.docs.isEmpty, isTrue);
  });
}
