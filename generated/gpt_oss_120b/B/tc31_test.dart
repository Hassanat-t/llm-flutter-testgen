import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/home/home_screen.dart';
import 'package:newhms/models/user_model.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC31 – Staff user taps "Create Staff" and receives access‑denied snackbar',
    (WidgetTester tester) async {
      // ----------------------------------------------------------------------
      // Arrange – a logged‑in staff member
      // ----------------------------------------------------------------------
      const staffUser = UserModel(
        uid: 'staff_001',
        email: 'staff@example.com',
        firstName: 'John',
        lastName: 'Doe',
        username: 'jdoe',
        role: 'staff',
        isActive: true,
        block: 'Bowlsant1',
        room: 'B1-05',
        phoneNumber: '1234567890',
      );

      // Pump the Dashboard (HomeScreen) with the staff user.
      // pumpApp wraps the widget in MaterialApp, ScreenUtilInit, and a
      // UserProvider that already contains the supplied user.
      await pumpApp(tester, const HomeScreen(), user: staffUser);
      await tester.pumpAndSettle();

      // ----------------------------------------------------------------------
      // Act – tap the "Create Staff" category card
      // ----------------------------------------------------------------------
      // The CategoryCard displays the category string exactly as defined:
      // 'Create\nStaff'.  We locate it by that text.
      final createStaffFinder = find.text('Create\nStaff');
      expect(createStaffFinder, findsOneWidget,
          reason: 'Create Staff card should be present on the dashboard');

      await tester.ensureVisible(createStaffFinder);
      await tester.tap(createStaffFinder);
      // The tap triggers a SnackBar; give the framework time to build it.
      await tester.pump(); // start the animation
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      // ----------------------------------------------------------------------
      // Assert – the access‑denied SnackBar is shown
      // ----------------------------------------------------------------------
      expect(
        find.text('You do not have access to this feature'),
        findsOneWidget,
        reason:
            'Staff should not be allowed to open the Create Staff screen, '
            'so a SnackBar with the proper message must appear.',
      );
    },
  );
}
