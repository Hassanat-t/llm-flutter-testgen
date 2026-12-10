import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/models/user_model.dart';
import 'package:newhms/features/home/home_screen.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC33 - Student taps Hostel Fee and sees fee details',
      (WidgetTester tester) async {
    // -----------------------------------------------------------------------
    // Arrange – set up fake Firestore with a student user and fee data.
    // -----------------------------------------------------------------------
    final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();

    // Seed the logged‑in student user.
    await seedUser(firestore, testStudent);

    // Seed fee details for this student (uid is testStudent.uid).
    await firestore
        .collection('fees')
        .doc(testStudent.uid)
        .set({'amountDue': 100, 'totalPaid': 200});

    // -----------------------------------------------------------------------
    // Act – pump the Dashboard (HomeScreen) as the student and tap the button.
    // -----------------------------------------------------------------------
    // pumpApp wraps the widget in MaterialApp, ScreenUtilInit, UserProvider, etc.
    await pumpApp(tester, const HomeScreen(), user: testStudent,
        firestore: firestore);

    // Verify the Dashboard shows the "Hostel Fee" entry.
    final feeButtonFinder = find.text('Hostel Fee');
    expect(feeButtonFinder, findsOneWidget);

    // Tap the button and wait for navigation/async work to settle.
    await tester.tap(feeButtonFinder);
    await tester.pumpAndSettle();

    // -----------------------------------------------------------------------
    // Assert – the Hostel Fee screen is displayed with the correct details.
    // -----------------------------------------------------------------------
    // The fee screen is expected to show the amount due that we seeded.
    expect(find.text('Amount Due: \$100'), findsOneWidget);
    expect(find.text('Total Paid: \$200'), findsOneWidget);
  });
}
