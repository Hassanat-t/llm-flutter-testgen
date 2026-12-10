import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/home/home_screen.dart';
import 'package:newhms/features/admin/screen/issue_details_screen.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC26 – Student taps "All Issues" and receives access‑denied message',
    (WidgetTester tester) async {
      // ----------------------------------------------------------------------
      // Arrange – seed a student user in the fake Firestore and pump the UI.
      // ----------------------------------------------------------------------
      final FakeFirebaseFirestore fs = FakeFirebaseFirestore();
      await seedUser(fs, testStudent); // testStudent is a ready‑made student user
      await pumpApp(
        tester,
        const HomeScreen(),
        user: testStudent,
        firestore: fs,
      );

      // ----------------------------------------------------------------------
      // Act – locate the "All Issues" category card and tap it.
      // ----------------------------------------------------------------------
      final Finder allIssuesCard = find.text('All\nIssues');
      expect(allIssuesCard, findsOneWidget,
          reason: 'The "All Issues" card should be present on the dashboard');

      // The card may be below the fold in some screen sizes; ensure it is visible.
      await tester.ensureVisible(allIssuesCard);
      await tester.tap(allIssuesCard);
      // Let the UI settle (SnackBar animation, etc.).
      await tester.pump(); // start the SnackBar animation
      await tester.pump(const Duration(seconds: 1)); // give it time to appear

      // ----------------------------------------------------------------------
      // Assert – the access‑denied SnackBar is shown and navigation does not occur.
      // ----------------------------------------------------------------------
      expect(
        find.text('You do not have access to this feature'),
        findsOneWidget,
        reason:
            'A SnackBar with the expected message should be displayed for a student',
      );

      // The HomeScreen should still be in the widget tree.
      expect(find.byType(HomeScreen), findsOneWidget,
          reason: 'The dashboard must remain visible');

      // The IssueScreen (the target of a successful navigation) must NOT be present.
      expect(find.byType(IssueScreen), findsNothing,
          reason: 'Navigation to IssueScreen should not happen for a student');
    },
  );
}
