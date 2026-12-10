import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exceptions/mock_exceptions.dart';
import 'package:newhms/features/student/screen/raise_issue_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC44 - Raise Issue shows failure message when Firestore write fails', (WidgetTester tester) async {
    final fs = FakeFirebaseFirestore();
    await seedUser(fs, testStudent);

    whenCalling(Invocation.method(#add, null))
        .on(fs.collection('issues'))
        .thenThrow(FirebaseException(
          plugin: 'cloud_firestore',
          code: 'permission-denied',
          message: 'Failed to submit issue.',
        ));

    await pumpApp(
      tester,
      const RaiseIssueScreen(),
      user: testStudent,
      firestore: fs,
    );

    final typeFinder = find.byKey(const Key('raise_issue_type'));
    await tester.ensureVisible(typeFinder);
    try {
      await tester.enterText(typeFinder, 'Plumbing');
    } catch (_) {
      await tester.tap(typeFinder);
      await tester.pumpAndSettle();
      final menuItem = find.byType(DropdownMenuItem).first;
      if (menuItem.evaluate().isNotEmpty) {
        await tester.tap(menuItem);
        await tester.pumpAndSettle();
      }
    }

    final commentFinder = find.byKey(const Key('raise_issue_comment'));
    await tester.ensureVisible(commentFinder);
    await tester.enterText(commentFinder, 'Water pipe leakage in bathroom.');
    await tester.pumpAndSettle();

    final submitFinder = find.byKey(const Key('raise_issue_submit'));
    await tester.ensureVisible(submitFinder);
    await tester.tap(submitFinder);
    await tester.pumpAndSettle();

    expect(find.textContaining('Failed to submit issue.'), findsOneWidget);
  });
}
