import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore_mocks/cloud_firestore_mocks.dart';
import 'package:newhms/models/user_model.dart';
import 'package:newhms/features/dashboard/screens/dashboard_screen.dart';
import 'package:newhms/features/staff/screens/create_staff_screen.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/seed.dart';
import '../../../helpers/test_users.dart';

void main() {
  testWidgets(
    'TC29: Admin taps Create Staff and is taken to the Create Staff screen',
    (WidgetTester tester) async {
      // ----------------------------------------------------------------------
      // Arrange – prepare a fake Firestore with the admin user already stored.
      // ----------------------------------------------------------------------
      final FakeFirebaseFirestore fs = FakeFirebaseFirestore();
      await seedUser(fs, testAdmin); // writes testAdmin to the 'users' collection

      // ----------------------------------------------------------------------
      // Act – render the Dashboard screen as the logged‑in admin.
      // ----------------------------------------------------------------------
      await pumpApp(
        tester,
        const DashboardScreen(),
        user: testAdmin,
        firestore: fs,
      );

      // The Dashboard should contain a button (or tappable widget) labelled
      // “Create Staff”. Find it by its visible text.
      final Finder createStaffButton = find.text('Create Staff');
      expect(createStaffButton, findsOneWidget,
          reason: 'Create Staff button must be present for admin users');

      // Ensure the button is on‑screen (forms may be scrollable).
      await tester.ensureVisible(createStaffButton);
      await tester.tap(createStaffButton);
      await tester.pumpAndSettle();

      // ----------------------------------------------------------------------
      // Assert – the Create Staff screen is now displayed.
      // ----------------------------------------------------------------------
      // The Create Staff screen contains a submit button identified by the key
      // 'create_staff_button' (see the project’s key conventions).
      expect(
        find.byKey(const Key('create_staff_button')),
        findsOneWidget,
        reason: 'After tapping Create Staff the Create Staff screen should appear',
      );
    },
  );
}
