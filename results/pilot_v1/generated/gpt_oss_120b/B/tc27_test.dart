import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/home/home_screen.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/users.dart'; // contains testStudent, testStaff, testAdmin

void main() {
  testWidgets(
    'TC27 – Student taps "Staff Members" and sees access‑denied snackbar',
    (WidgetTester tester) async {
      // Arrange: pump the Dashboard (HomeScreen) with a logged‑in student.
      await pumpApp(tester, const HomeScreen(), user: testStudent);

      // Act: locate the "Staff Members" category card and tap it.
      final staffCardFinder = find.text('Staff\nMembers');
      // The card may be off‑screen; ensure it is visible before tapping.
      await tester.ensureVisible(staffCardFinder);
      await tester.tap(staffCardFinder);
      // Wait for any async work (SnackBar animation, navigation) to settle.
      await tester.pumpAndSettle();

      // Assert: a SnackBar with the expected message is shown.
      expect(
        find.text('You do not have access to this feature'),
        findsOneWidget,
      );
    },
  );
}
