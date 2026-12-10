import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/student/screen/raise_issue_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC42: Raise issue with valid data submits issue successfully', (WidgetTester tester) async {
    final fs = FakeFirebaseFirestore();
    await seedUser(fs, testStudent);

    await pumpApp(
      tester,
      const RaiseIssueScreen(),
      firestore: fs,
      user: testStudent,
    );

    final typeFinder = find.byKey(const Key('raise_issue_type'));
    final commentFinder = find.byKey(const Key('raise_issue_comment'));
    final submitFinder = find.byKey(const Key('raise_issue_submit'));

    await tester.enterText(typeFinder, 'Plumbing');
    await tester.enterText(commentFinder, 'Water pipe is leaking in room B1-05');
    await tester.pump();

    await tester.ensureVisible(submitFinder);
    await tester.tap(submitFinder);
    await tester.pumpAndSettle();

    expect(find.text('Issue submitted successfully!'), findsOneWidget);

    final snapshot = await fs.collection('issues').get();
    expect(snapshot.docs.length, 1);
  });
}
