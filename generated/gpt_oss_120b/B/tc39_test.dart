import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/student/screen/raise_issue_screen.dart';
import 'package:newhms/models/user_model.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/seed.dart'; // assumes a helper that provides seedUser & testStudent

void main() {
  testWidgets('TC39 – Raise Issue: shows validation when comment is empty',
      (WidgetTester tester) async {
    // -----------------------------------------------------------------------
    // Arrange – prepare fake Firestore with a logged‑in student user
    // -----------------------------------------------------------------------
    final FakeFirebaseFirestore fs = FakeFirebaseFirestore();
    // testStudent is a ready‑made UserModel (role: student, block: Bowlsant1, room: B1-05)
    await seedUser(fs, testStudent);

    // -----------------------------------------------------------------------
    // Act – pump the screen inside the test app environment
    // -----------------------------------------------------------------------
    final env = await pumpApp(
      tester,
      const RaiseIssueScreen(),
      user: testStudent,
      firestore: fs,
    );

    // -----------------------------------------------------------------------
    // Fill required fields except the comment
    // -----------------------------------------------------------------------
    // 1. Select an issue type from the dropdown
    final Finder issueDropdown = find.byKey(const Key('raise_issue_type'));
    await tester.ensureVisible(issueDropdown);
    await tester.tap(issueDropdown);
    await tester.pumpAndSettle(); // open the dropdown menu

    // Choose the first option (e.g., 'Bathroom')
    await tester.tap(find.text('Bathroom').last);
    await tester.pumpAndSettle();

    // 2. Ensure the comment field is empty (it is by default)
    final Finder commentField = find.byKey(const Key('raise_issue_comment'));
    await tester.ensureVisible(commentField);
    expect(tester.widget<TextFormField>(commentField).controller!.text, isEmpty);

    // -----------------------------------------------------------------------
    // Submit the form
    // -----------------------------------------------------------------------
    final Finder submitButton = find.byKey(const Key('raise_issue_submit'));
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    // -----------------------------------------------------------------------
    // Assert – validation message appears
    // -----------------------------------------------------------------------
    expect(find.text('Comment is required'), findsOneWidget);
  });
}
