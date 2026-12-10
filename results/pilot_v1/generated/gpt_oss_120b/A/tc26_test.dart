import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/dashboard/screens/dashboard_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC26 - Student taps "All Issues" on Dashboard and receives access denied message',
    (WidgetTester tester) async {
      // Arrange: render the Dashboard screen with a logged‑in student user.
      final env = await pumpApp(
        tester,
        const DashboardScreen(),
        user: testStudent, // provided by pump_app.dart
      );

      // Verify the Dashboard is displayed.
      expect(find.byType(DashboardScreen), findsOneWidget);

      // Act: locate and tap the "All Issues" button.
      final allIssuesButton = find.text('All Issues');
      expect(allIssuesButton, findsOneWidget);
      await tester.ensureVisible(allIssuesButton);
      await tester.tap(allIssuesButton);
      await tester.pumpAndSettle();

      // Assert: the access‑denied message is shown.
      expect(
        find.text('You do not have access to this feature'),
        findsOneWidget,
      );

      // Assert: the screen has not navigated away from the Dashboard.
      expect(find.byType(DashboardScreen), findsOneWidget);
    },
  );
}
