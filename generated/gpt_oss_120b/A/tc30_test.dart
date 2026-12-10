import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import '../../../helpers/pump_app.dart';
import 'package:newhms/features/home/home_screen.dart';
import 'package:newhms/features/admin/screen/issue_details_screen.dart';

void main() {
  testWidgets(
    'TC30 - Staff can navigate to Issues screen from Dashboard',
    (WidgetTester tester) async {
      // ----------------------------------------------------------------------
      // Arrange – create a fake Firestore and seed the staff user.
      // ----------------------------------------------------------------------
      final FakeFirebaseFirestore fs = FakeFirebaseFirestore();
      await seedUser(fs, testStaff); // testStaff is a ready‑made UserModel

      // ----------------------------------------------------------------------
      // Act – pump the Dashboard (HomeScreen) with the staff user.
      // ----------------------------------------------------------------------
      await pumpApp(
        tester,
        const HomeScreen(),
        user: testStaff,
        firestore: fs,
      );

      // ----------------------------------------------------------------------
      // Find the "All Issues" navigation element.
      // The UI uses the literal text “All Issues” for the button/list‑tile.
      // ----------------------------------------------------------------------
      final Finder allIssuesFinder = find.text('All Issues');

      // Ensure the widget is visible (it may be inside a scroll view).
      await tester.ensureVisible(allIssuesFinder);
      await tester.pumpAndSettle();

      // Tap the navigation element.
      await tester.tap(allIssuesFinder);
      await tester.pumpAndSettle();

      // ----------------------------------------------------------------------
      // Assert – the IssueScreen should now be in the widget tree.
      // ----------------------------------------------------------------------
      expect(find.byType(IssueScreen), findsOneWidget);
    },
  );
}
