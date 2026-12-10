// test/generated/raise_issue/student/tc42_raise_issue_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:newhms/features/student/screen/raise_issue_screen.dart';
import 'package:newhms/models/user_model.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/seed_user.dart';
import '../../../helpers/users.dart';

void main() {
  testWidgets('TC42 – Student can raise an issue', (WidgetTester tester) async {
    // -----------------------------------------------------------------------
    // Arrange – set up fake Firestore and seed the logged‑in student user.
    // -----------------------------------------------------------------------
    final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();
    await seedUser(firestore, testStudent); // writes testStudent to 'users'

    // Pump the Raise Issue screen with the student user.
    final env = await pumpApp(
      tester,
      const RaiseIssueScreen(),
      user: testStudent,
      firestore: firestore,
    );

    // -----------------------------------------------------------------------
    // Act – fill the form fields and submit.
    // -----------------------------------------------------------------------
    // Issue type
    final Finder typeField = find.byKey(const Key('raise_issue_type'));
    await tester.ensureVisible(typeField);
    await tester.enterText(typeField, 'Plumbing');

    // Issue comment
    final Finder commentField = find.byKey(const Key('raise_issue_comment'));
    await tester.ensureVisible(commentField);
    await tester.enterText(commentField, 'Leaking faucet in bathroom');

    // Submit button
    final Finder submitButton = find.byKey(const Key('raise_issue_submit'));
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle(); // wait for async work, SnackBar, navigation

    // -----------------------------------------------------------------------
    // Assert – SnackBar is shown and a document is added to Firestore.
    // -----------------------------------------------------------------------
    // 1. Success message
    expect(find.text('Issue submitted successfully!'), findsOneWidget);

    // 2. One document exists in the 'issues' collection with the expected data.
    final QuerySnapshot<Map<String, dynamic>> snapshot =
        await firestore.collection('issues').get();

    expect(snapshot.docs, hasLength(1));

    final Map<String, dynamic> data = snapshot.docs.first.data();

    // Basic sanity checks – the fields we sent should be stored.
    expect(data['type'], equals('Plumbing'));
    expect(data['comment'], equals('Leaking faucet in bathroom'));

    // The issue should be linked to the current student (uid field name may vary).
    // Adjust the key name if the implementation uses a different one.
    expect(data['studentId'] ?? data['uid'] ?? data['userId'],
        equals(testStudent.uid));
  });
}
