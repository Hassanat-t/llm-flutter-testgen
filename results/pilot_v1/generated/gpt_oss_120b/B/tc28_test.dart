import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/home/home_screen.dart';
import 'package:newhms/models/user_model.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/users.dart';

void main() {
  testWidgets('TC28 - Student cannot access Create Staff feature',
      (WidgetTester tester) async {
    // Arrange: pump the HomeScreen with a logged‑in student user.
    final env = await pumpApp(
      tester,
      const HomeScreen(),
      user: testStudent, // role: 'student'
    );

    // Act: locate the "Create Staff" category card and tap it.
    // The card displays the text 'Create\nStaff'.
    final createStaffFinder = find.text('Create\nStaff');
    expect(createStaffFinder, findsOneWidget,
        reason: 'Create Staff card should be present on the dashboard');

    // The card may be below the initial viewport, ensure it is visible.
    await tester.ensureVisible(createStaffFinder);
    await tester.tap(createStaffFinder);
    await tester.pumpAndSettle();

    // Assert: a SnackBar with the expected access‑denied message is shown.
    expect(find.text('You do not have access to this feature'), findsOneWidget,
        reason:
            'Student role should see an access‑denied SnackBar when tapping Create Staff');
  });
}
