import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:newhms/models/user_model.dart';
import 'package:newhms/features/home/home_screen.dart';
import 'package:newhms/features/student/screen/profile_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC32 – Dashboard: tapping the profile icon navigates to the Profile screen',
    (WidgetTester tester) async {
      // ----------------------------------------------------------------------
      // Arrange – seed a logged‑in user (any role works, we use testStudent)
      // ----------------------------------------------------------------------
      final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();
      await seedUser(firestore, testStudent); // writes the user to 'users' collection

      // ----------------------------------------------------------------------
      // Act – pump the Dashboard (HomeScreen) with the seeded user
      // ----------------------------------------------------------------------
      await pumpApp(
        tester,
        const HomeScreen(),
        user: testStudent,
        firestore: firestore,
      );

      // The profile icon is placed in the AppBar.  In the app it is an
      // IconButton that uses `Icons.person`.  Locate it by that icon.
      final Finder profileIcon = find.byIcon(Icons.person);

      // Ensure the icon is present before interacting.
      expect(profileIcon, findsOneWidget);

      // Tap the icon and wait for navigation animations / async work.
      await tester.tap(profileIcon);
      await tester.pumpAndSettle();

      // ----------------------------------------------------------------------
      // Assert – the ProfileScreen is now displayed.
      // ----------------------------------------------------------------------
      expect(find.byType(ProfileScreen), findsOneWidget);
    },
  );
}
