import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/admin/screen/issue_details_screen.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC55 - All Issues shows "No issues found." for staff when there are no issues',
    (WidgetTester tester) async {
      // Arrange: create a fake Firestore and seed the staff user.
      final FakeFirebaseFirestore fs = FakeFirebaseFirestore();
      await seedUser(fs, testStaff); // testStaff is a ready‑made UserModel (role: staff)

      // Act: pump the IssueScreen as the staff user.
      await pumpApp(
        tester,
        const IssueScreen(),
        user: testStaff,
        firestore: fs,
      );

      // Allow any async work (e.g., Firestore reads) to complete.
      await tester.pumpAndSettle();

      // Assert: the empty‑state message is shown.
      expect(find.text('No issues found.'), findsOneWidget);
    },
  );
}
