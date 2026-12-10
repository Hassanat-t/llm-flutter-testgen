import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/home/home_screen.dart';
import 'package:newhms/features/admin/screen/issue_details_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC30: Staff user taps "All Issues" on Dashboard and is taken to the Issues screen',
    (WidgetTester tester) async {
      // Arrange: render the HomeScreen with a logged‑in staff user.
      final env = await pumpApp(
        tester,
        const HomeScreen(),
        user: testStaff, // provided by pump_app.dart
      );

      // Verify the dashboard is displayed.
      expect(find.text('Dashboard'), findsOneWidget);

      // Act: locate the "All Issues" category card and tap it.
      final allIssuesFinder = find.text('All\nIssues');
      expect(allIssuesFinder, findsOneWidget);

      // The card may be off‑screen in a scroll view.
      await tester.ensureVisible(allIssuesFinder);
      await tester.tap(allIssuesFinder);
      await tester.pumpAndSettle();

      // Assert: the IssueScreen is now in the widget tree.
      expect(find.byType(IssueScreen), findsOneWidget);
    },
  );
}
