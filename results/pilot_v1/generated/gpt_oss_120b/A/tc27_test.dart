import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/dashboard/screens/dashboard_screen.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/users.dart';

void main() {
  testWidgets(
    'TC27 – Student taps Staff Members on Dashboard and sees access‑denied message',
    (WidgetTester tester) async {
      // Arrange: render the Dashboard for a logged‑in student.
      await pumpApp(tester, const DashboardScreen(), user: testStudent);

      // Act: locate the “Staff Members” button, make sure it’s visible and tap it.
      final staffButton = find.text('Staff Members');
      await tester.ensureVisible(staffButton);
      await tester.tap(staffButton);
      await tester.pumpAndSettle();

      // Assert: the expected error SnackBar / dialog is displayed.
      expect(
        find.text('You do not have access to this feature'),
        findsOneWidget,
      );
    },
  );
}
