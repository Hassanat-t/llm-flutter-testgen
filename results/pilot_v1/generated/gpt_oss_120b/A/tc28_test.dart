import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import '../../../helpers/pump_app.dart';
import 'package:newhms/models/user_model.dart';
import 'package:newhms/features/dashboard/screens/dashboard_screen.dart';

void main() {
  testWidgets('TC28 - Student cannot access Create Staff', (WidgetTester tester) async {
    // Arrange: display the Dashboard for a student user.
    final env = await pumpApp(
      tester,
      const DashboardScreen(),
      user: testStudent,
    );

    // Act: tap the "Create Staff" button.
    final createStaffButton = find.text('Create Staff');
    expect(createStaffButton, findsOneWidget);
    await tester.tap(createStaffButton);
    await tester.pumpAndSettle();

    // Assert: the access‑denied message is shown.
    expect(
      find.text('You do not have access to this feature'),
      findsOneWidget,
    );
  });
}
