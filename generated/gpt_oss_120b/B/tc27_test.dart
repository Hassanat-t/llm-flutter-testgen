import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/home/home_screen.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/users.dart'; // contains testStudent, testStaff, testAdmin

void main() {
  testWidgets(
    'TC27 – Student taps Staff Members and receives access‑denied snackbar',
    (WidgetTester tester) async {
      // -------------------------------------------------
      // Arrange – render the Dashboard with a logged‑in student
      // -------------------------------------------------
      // pumpApp wraps the widget in MaterialApp, ScreenUtilInit,
      // a UserProvider (pre‑filled with the supplied user) and
      // configures fake Firebase services.
      await pumpApp(tester, const HomeScreen(), user: testStudent);

      // -------------------------------------------------
      // Act – tap the "Staff Members" category card
      // -------------------------------------------------
      // The card displays the text 'Staff\nMembers'.
      final staffCardFinder = find.text('Staff\nMembers');
      expect(staffCardFinder, findsOneWidget,
          reason: 'The Staff Members card should be present on the dashboard');

      // Ensure the widget is visible before tapping (forms may be off‑screen)
      await tester.ensureVisible(staffCardFinder);
      await tester.tap(staffCardFinder);
      // Wait for any async navigation / snackbar animation to settle
      await tester.pumpAndSettle();

      // -------------------------------------------------
      // Assert – a red snackbar with the correct message appears
      // -------------------------------------------------
      expect(
        find.text('You do not have access to this feature'),
        findsOneWidget,
        reason:
            'Students are not allowed to view Staff Members, so the snackbar must be shown',
      );
    },
  );
}
