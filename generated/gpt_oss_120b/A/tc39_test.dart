import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import '../../../helpers/pump_app.dart';
import 'package:newhms/features/student/screen/raise_issue_screen.dart';

void main() {
  testWidgets('TC39 – Raise Issue: show error when comment is missing',
      (WidgetTester tester) async {
    // Arrange: create a fake Firestore and seed the logged‑in student user.
    final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();
    await seedUser(firestore, testStudent);

    // Act: pump the RaiseIssueScreen with the student user.
    await pumpApp(
      tester,
      const RaiseIssueScreen(),
      user: testStudent,
      firestore: firestore,
    );

    // Fill all required fields except the comment.
    await tester.enterText(
      find.byKey(const Key('raise_issue_type')),
      'Plumbing',
    );

    // Ensure the submit button is visible (in case it is below the fold).
    await tester.ensureVisible(find.byKey(const Key('raise_issue_submit')));

    // Tap the submit button.
    await tester.tap(find.byKey(const Key('raise_issue_submit')));
    await tester.pumpAndSettle();

    // Assert: the validation message for the missing comment is shown.
    expect(find.text('Comment is required'), findsOneWidget);
  });
}
