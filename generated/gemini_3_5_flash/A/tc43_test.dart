import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/student/screen/raise_issue_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC43 - Raise Issue when user data is not loaded in provider',
      (WidgetTester tester) async {
    // Pump RaiseIssueScreen without loading user data into the provider (user: null)
    final env = await pumpApp(
      tester,
      const RaiseIssueScreen(),
      user: null,
    );

    // Fill the issue type field
    final typeFinder = find.byKey(const Key('raise_issue_type'));
    if (typeFinder.evaluate().isNotEmpty) {
      await tester.ensureVisible(typeFinder);
      try {
        await tester.enterText(typeFinder, 'Plumbing');
      } catch (_) {
        await tester.tap(typeFinder);
        await tester.pumpAndSettle();
        final itemFinder = find.text('Plumbing');
        if (itemFinder.evaluate().isNotEmpty) {
          await tester.tap(itemFinder.last);
          await tester.pumpAndSettle();
        }
      }
    }

    // Fill the comment field
    final commentFinder = find.byKey(const Key('raise_issue_comment'));
    if (commentFinder.evaluate().isNotEmpty) {
      await tester.ensureVisible(commentFinder);
      await tester.enterText(commentFinder, 'Water leakage in room');
      await tester.pumpAndSettle();
    }

    // Tap Submit
    final submitFinder = find.byKey(const Key('raise_issue_submit'));
    await tester.ensureVisible(submitFinder);
    await tester.tap(submitFinder);
    await tester.pumpAndSettle();

    // Verify error message is shown
    expect(find.text('User data not loaded.'), findsOneWidget);

    // Verify no issue was submitted to Firestore
    final issuesSnapshot = await env.firestore.collection('issues').get();
    expect(issuesSnapshot.docs.isEmpty, isTrue);
  });
}
