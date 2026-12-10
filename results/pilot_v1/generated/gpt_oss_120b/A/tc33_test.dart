import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/dashboard/screens/dashboard_screen.dart';
import 'package:newhms/features/fees/screens/hostel_fee_screen.dart';
import 'package:newhms/models/user_model.dart';
import 'package:cloud_firestore_mocks/cloud_firestore_mocks.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC33 – Student taps "Hostel Fee" and sees his fee details',
    (WidgetTester tester) async {
      // --------------------------------------------------------------
      // Arrange – create a fake Firestore, seed the logged‑in student
      // and his fee data.
      // --------------------------------------------------------------
      final fs = FakeFirebaseFirestore();

      // Seed the student user (testStudent is a ready‑made UserModel).
      await seedUser(fs, testStudent);

      // Seed fee information for this student.
      await fs
          .collection('fees')
          .doc(testStudent.uid)
          .set({
            'amount': 5000,
            'status': 'unpaid',
            'description': 'Hostel fee for 2024‑2025',
          })
          .then((_) => null);

      // --------------------------------------------------------------
      // Act – pump the Dashboard screen as the logged‑in student.
      // --------------------------------------------------------------
      final env = await pumpApp(
        tester,
        const DashboardScreen(),
        firestore: fs,
        user: testStudent,
      );
      await tester.pumpAndSettle();

      // Find the "Hostel Fee" button (identified by its visible text).
      final hostelFeeButton = find.text('Hostel Fee');
      expect(hostelFeeButton, findsOneWidget);

      // Ensure the button is visible (in case it scrolls off‑screen) and tap it.
      await tester.ensureVisible(hostelFeeButton);
      await tester.tap(hostelFeeButton);
      await tester.pumpAndSettle();

      // --------------------------------------------------------------
      // Assert – the Hostel Fee screen is shown and displays the fee.
      // --------------------------------------------------------------
      // The new screen should be of type HostelFeeScreen.
      expect(find.byType(HostelFeeScreen), findsOneWidget);

      // Verify that the seeded fee details appear on the screen.
      expect(find.text('5000'), findsOneWidget);
      expect(find.text('unpaid'), findsOneWidget);
      expect(find.text('Hostel fee for 2024‑2025'), findsOneWidget);
    },
  );
}
