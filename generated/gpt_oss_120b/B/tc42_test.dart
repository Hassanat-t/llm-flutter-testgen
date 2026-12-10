import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/seed.dart';
import '../../../helpers/test_users.dart';
import 'package:newhms/features/student/screen/raise_issue_screen.dart';
import 'package:newhms/models/user_model.dart';

void main() {
  testWidgets(
    'TC42 – Student can raise an issue successfully',
    (WidgetTester tester) async {
      // ------------------------------------------------------------
      // Arrange – set up a fake Firestore and seed the logged‑in user
      // ------------------------------------------------------------
      final FakeFirebaseFirestore fakeFs = FakeFirebaseFirestore();
      await seedUser(fakeFs, testStudent); // writes the user doc to 'users'

      // ------------------------------------------------------------
      // Act – pump the RaiseIssueScreen with the test student
      // ------------------------------------------------------------
      final env = await pumpApp(
        tester,
        const RaiseIssueScreen(),
        user: testStudent,
        firestore: fakeFs,
      );

      // ------------------------------------------------------------
      // Fill the form
      // ------------------------------------------------------------
      // 1. Choose an issue type from the dropdown
      const String selectedIssue = 'Bathroom';
      final Finder issueDropdown = find.byKey(const Key('raise_issue_type'));
      await tester.ensureVisible(issueDropdown);
      await tester.tap(issueDropdown);
      await tester.pumpAndSettle(); // open the dropdown menu
      await tester.tap(find.text(selectedIssue).last);
      await tester.pumpAndSettle();

      // 2. Enter a comment
      const String comment = 'Leaking faucet in bathroom';
      final Finder commentField = find.byKey(const Key('raise_issue_comment'));
      await tester.ensureVisible(commentField);
      await tester.enterText(commentField, comment);
      await tester.pumpAndSettle();

      // 3. Submit the form
      final Finder submitButton = find.byKey(const Key('raise_issue_submit'));
      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      // ------------------------------------------------------------
      // Assert – success SnackBar is shown
      // ------------------------------------------------------------
      expect(find.text('Issue submitted successfully!'), findsOneWidget);

      // ------------------------------------------------------------
      // Assert – a document was added to the 'issues' collection
      // ------------------------------------------------------------
      final QuerySnapshot<Map<String, dynamic>> snapshot =
          await env.firestore.collection('issues').get();

      expect(snapshot.docs, hasLength(1));

      final Map<String, dynamic> data = snapshot.docs.first.data();

      expect(data['uid'], testStudent.uid);
      expect(data['roomNumber'], testStudent.room);
      expect(data['block'], testStudent.block);
      expect(data['studentEmail'], testStudent.email);
      expect(data['contactNumber'], testStudent.phoneNumber);
      expect(data['issueType'], selectedIssue);
      expect(data['comment'], comment);
    },
  );
}
