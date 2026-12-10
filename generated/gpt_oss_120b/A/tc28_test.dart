import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:newhms/features/home/home_screen.dart';
import 'package:newhms/models/user_model.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC28 – Student cannot access Create Staff from Dashboard',
    (WidgetTester tester) async {
      // ------------------------------------------------------------
      // Arrange – create a fake Firestore and seed the logged‑in student
      // ------------------------------------------------------------
      final FakeFirebaseFirestore fs = FakeFirebaseFirestore();
      await seedUser(fs, testStudent); // writes the student to 'users' collection

      // ------------------------------------------------------------
      // Act – pump the Dashboard (HomeScreen) with the student user
      // ------------------------------------------------------------
      await pumpApp(
        tester,
        const HomeScreen(),
        user: testStudent,
        firestore: fs,
      );

      // ------------------------------------------------------------
      // Find the "Create Staff" button (it is a text button on the UI)
      // ------------------------------------------------------------
      final Finder createStaffButton = find.text('Create Staff');
      await tester.ensureVisible(createStaffButton);
      await tester.tap(createStaffButton);
      await tester.pumpAndSettle();

      // ------------------------------------------------------------
      // Assert – the access‑denied message is shown
      // ------------------------------------------------------------
      expect(
        find.text('You do not have access to this feature'),
        findsOneWidget,
      );
    },
  );
}
