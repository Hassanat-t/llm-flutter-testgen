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
      // Arrange – create a staff user and pump the HomeScreen inside the test
      // ----------------------------------------------------------------------
      final testStaff = UserModel(
        uid: 'staff123',
        email: 'staff@example.com',
        firstName: 'Staff',
        lastName: 'Member',
        username: 'staffuser',
        role: 'staff',
        isActive: true,
        block: 'Bowlsant1',
        room: 'B1-01',
        phoneNumber: '1234567890',
      );

      // pumpApp wraps the widget in MaterialApp, ScreenUtilInit, UserProvider,
      // and provides fake Firebase services.
      await pumpApp(tester, const HomeScreen(), user: testStaff);

      // ----------------------------------------------------------------------
      // Act – locate the "Create Staff" category card and tap it
      // ----------------------------------------------------------------------
      // The CategoryCard displays the category string with a newline.
      final createStaffFinder = find.text('Create\nStaff');

      // The card may be off‑screen in the scroll view; make sure it is visible.
      await tester.ensureVisible(createStaffFinder);
      await tester.tap(createStaffFinder);
      // Wait for the SnackBar animation and any async work to finish.
      await tester.pumpAndSettle();

      // ----------------------------------------------------------------------
      // Assert – the access‑denied SnackBar is shown
      // ----------------------------------------------------------------------
      expect(
        find.text('You do not have access to this feature'),
        findsOneWidget,
      );
    },
  );
}
