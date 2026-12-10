import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/admin/screen/issue_details_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC56 - Tap Resolve on an open issue displays confirmation snackbar', (WidgetTester tester) async {
    final fs = FakeFirebaseFirestore();

    // Preconditions: One open issue exists
    await fs.collection('issues').add({
      'uid': testStudent.uid,
      'studentEmail': testStudent.email,
      'issueType': 'Plumbing',
      'comment': 'Water leaking from sink tap',
      'roomNumber': 'B1-05',
      'block': 'Bowlsant1',
      'contactNumber': '1234567890',
      'timestamp': Timestamp.now(),
    });

    // Open All Issues screen as Staff
    await pumpApp(
      tester,
      const IssueScreen(),
      user: testStaff,
      firestore: fs,
    );

    await tester.pumpAndSettle();

    // Find and tap the Resolve button
    final resolveButton = find.widgetWithText(ElevatedButton, 'Resolve');
    expect(resolveButton, findsOneWidget);

    await tester.ensureVisible(resolveButton);
    await tester.tap(resolveButton);
    await tester.pumpAndSettle();

    // Expected result: "Issue marked as resolved" is shown
    expect(find.text('Issue marked as resolved'), findsOneWidget);
  });
}
