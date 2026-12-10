import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:newhms/features/home/home_screen.dart';
import 'package:newhms/models/user_model.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/seed_user.dart'; // assumes a helper that writes a user to Firestore
import '../../../helpers/test_users.dart'; // assumes testStudent is exported from here

void main() {
  testWidgets(
    'TC28 – Student taps Create Staff and sees access‑denied snackbar',
    (WidgetTester tester) async {
      // ----------------------------------------------------------------------
      // 1️⃣  Prepare a fake Firestore with a logged‑in student user.
      // ----------------------------------------------------------------------
      final FakeFirebaseFirestore fs = FakeFirebaseFirestore();
      await seedUser(fs, testStudent); // writes testStudent to the 'users' collection

      // ----------------------------------------------------------------------
      // 2️⃣  Pump the Dashboard (HomeScreen) with the student user.
      // ----------------------------------------------------------------------
      // pumpApp returns an environment object; we only need the widget tree.
      await pumpApp(
        tester,
        const HomeScreen(),
        firestore: fs,
        user: testStudent,
      );

      // Let any initial async work settle.
      await tester.pumpAndSettle();

      // ----------------------------------------------------------------------
      // 3️⃣  Find the "Create Staff" category card and tap it.
      // ----------------------------------------------------------------------
      // CategoryCard displays its label as plain text, preserving the line‑break.
      final Finder createStaffCard = find.text('Create\nStaff');
      expect(createStaffCard, findsOneWidget,
          reason: 'Create Staff card should be present on the dashboard');

      // Ensure the widget is visible before tapping (it may be below the fold).
      await tester.ensureVisible(createStaffCard);
      await tester.tap(createStaffCard);
      await tester.pump(); // start the SnackBar animation
      await tester.pumpAndSettle(); // wait for the SnackBar to appear

      // ----------------------------------------------------------------------
      // 4️⃣  Verify the access‑denied message is shown.
      // ----------------------------------------------------------------------
      expect(
        find.text('You do not have access to this feature'),
        findsOneWidget,
        reason:
            'A student should not be able to open the Create Staff screen; a SnackBar with the error message must appear.',
      );
    },
  );
}
