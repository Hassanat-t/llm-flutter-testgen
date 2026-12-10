import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:newhms/features/home/home_screen.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/seed_user.dart';
import '../../../helpers/users.dart';

void main() {
  testWidgets(
    'TC31 - Staff member sees access‑denied message when tapping Create Staff on Dashboard',
    (WidgetTester tester) async {
      // Arrange: create a fake Firestore and seed the logged‑in staff user.
      final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();
      await seedUser(firestore, testStaff);

      // Act: pump the Dashboard (HomeScreen) with the staff user.
      await pumpApp(
        tester,
        const HomeScreen(),
        user: testStaff,
        firestore: firestore,
      );

      // The Dashboard should contain a button (or menu item) labelled “Create Staff”.
      final Finder createStaffButton = find.text('Create Staff');
      expect(createStaffButton, findsOneWidget,
          reason: 'Create Staff button must be present for the test.');

      // Tap the button.
      await tester.tap(createStaffButton);
      await tester.pumpAndSettle();

      // Assert: an access‑denied message is shown.
      expect(
        find.text('You do not have access to this feature'),
        findsOneWidget,
        reason:
            'Staff users should not be allowed to open the Create Staff screen.',
      );
    },
  );
}
