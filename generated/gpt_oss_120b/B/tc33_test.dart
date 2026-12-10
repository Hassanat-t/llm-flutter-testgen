import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/home/home_screen.dart';
import 'package:newhms/features/student/screen/hostel_fee.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/users.dart';
import '../../../helpers/seed.dart';

void main() {
  testWidgets(
    'TC33 – Student taps Hostel Fee and the Hostel Fee screen opens showing fee details',
    (WidgetTester tester) async {
      // -------------------------------------------------
      // Arrange – set up a fake Firestore with the test student
      // -------------------------------------------------
      final FakeFirebaseFirestore fs = FakeFirebaseFirestore();
      await seedUser(fs, testStudent); // writes the student to the 'users' collection

      // -------------------------------------------------
      // Act – pump the Dashboard (HomeScreen) as the logged‑in student
      // -------------------------------------------------
      final env = await pumpApp(
        tester,
        const HomeScreen(),
        user: testStudent,
        firestore: fs,
      );

      // Verify the dashboard is displayed
      expect(find.text('Dashboard'), findsOneWidget);

      // -------------------------------------------------
      // Find the "Hostel Fee" category card and tap it
      // -------------------------------------------------
      // The CategoryCard shows the category string with a line‑break.
      final hostelFeeCard = find.text('Hostel\nFee');
      expect(hostelFeeCard, findsOneWidget);

      // Ensure the card is visible (it may be below the fold)
      await tester.ensureVisible(hostelFeeCard);
      await tester.tap(hostelFeeCard);
      await tester.pumpAndSettle();

      // -------------------------------------------------
      // Assert – the HostelFee screen is now in the widget tree
      // -------------------------------------------------
      expect(find.byType(HostelFee), findsOneWidget);

      // The fee screen is expected to display some fee‑related text.
      // We look for any widget containing the word "Fee" to confirm.
      expect(find.textContaining('Fee'), findsWidgets);
    },
  );
}
