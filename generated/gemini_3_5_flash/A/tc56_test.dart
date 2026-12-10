import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/admin/screen/issue_details_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC56 - Resolve issue displays success message', (WidgetTester tester) async {
    final fs = FakeFirebaseFirestore();
    await seedUser(fs, testStaff);

    // Precondition: One open issue exists
    await fs.collection('issues').add({
      'type': 'Plumbing',
      'comment': 'Water leak in room',
      'status': 'open',
      'isResolved': false,
      'createdAt': DateTime.now(),
      'block': 'Bowlsant1',
      'room': 'B1-05',
    });

    await pumpApp(
      tester,
      const IssueScreen(),
      user: testStaff,
      firestore: fs,
    );

    await tester.pumpAndSettle();

    // Locate and tap the Resolve button for the open issue
    final resolveButton = find.text('Resolve');
    final buttonToTap = resolveButton.evaluate().isNotEmpty
        ? resolveButton
        : find.textContaining('Resolve').first;

    await tester.ensureVisible(buttonToTap);
    await tester.tap(buttonToTap);
    await tester.pumpAndSettle();

    // Expected result: "Issue marked as resolved" is shown
    expect(find.textContaining('Issue marked as resolved'), findsOneWidget);
  });
}
