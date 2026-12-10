import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/home/home_screen.dart';
import 'package:newhms/features/admin/screen/issue_details_screen.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:newhms/models/user_model.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/users.dart'; // contains testStaff, testStudent, testAdmin

void main() {
  testWidgets(
    'TC30 – Staff user taps "All Issues" on Dashboard and is taken to the Issues screen',
    (WidgetTester tester) async {
      // ----------------------------------------------------------------------
      // 1️⃣  Prepare a fake Firestore and seed the staff user document.
      // ----------------------------------------------------------------------
      final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();
      await seedUser(firestore, testStaff); // writes testStaff to 'users' collection

      // ----------------------------------------------------------------------
      // 2️⃣  Pump the Dashboard (HomeScreen) with the staff user already logged
      //     in. pumpApp wraps the widget in MaterialApp, ScreenUtilInit and a
      //     UserProvider that already holds `testStaff`.
      // ----------------------------------------------------------------------
      final env = await pumpApp(
        tester,
        const HomeScreen(),
        user: testStaff,
        firestore: firestore,
      );

      // ----------------------------------------------------------------------
      // 3️⃣  Find the "All Issues" category card.
      //     The CategoryCard displays the text 'All\nIssues'.
      // ----------------------------------------------------------------------
      final Finder allIssuesCard = find.text('All\nIssues');

      // Ensure the widget is present.
      expect(allIssuesCard, findsOneWidget);

      // If the card is off‑screen (it isn’t in this layout, but we follow the
      // convention for long forms).
      await tester.ensureVisible(allIssuesCard);

      // ----------------------------------------------------------------------
      // 4️⃣  Tap the card and wait for navigation to settle.
      // ----------------------------------------------------------------------
      await tester.tap(allIssuesCard);
      await tester.pumpAndSettle();

      // ----------------------------------------------------------------------
      // 5️⃣  Verify that the Issues screen is now displayed.
      // ----------------------------------------------------------------------
      expect(find.byType(IssueScreen), findsOneWidget);
      // The Dashboard should no longer be in the widget tree.
      expect(find.byType(HomeScreen), findsNothing);
    },
  );
}
