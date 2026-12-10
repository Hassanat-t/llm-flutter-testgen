import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import '../../../helpers/pump_app.dart';
import 'package:newhms/features/dashboard/screens/dashboard_screen.dart';
import 'package:newhms/features/issues/screens/issues_screen.dart';

void main() {
  testWidgets(
    'TC30: Staff taps All Issues and is taken to the Issues screen',
    (WidgetTester tester) async {
      // Arrange: show the Dashboard screen with a logged‑in staff user.
      await pumpApp(tester, const DashboardScreen(), user: testStaff);

      // Act: locate the "All Issues" button (by its visible text) and tap it.
      final allIssuesButton = find.text('All Issues');
      expect(allIssuesButton, findsOneWidget);
      await tester.tap(allIssuesButton);
      await tester.pumpAndSettle();

      // Assert: the Issues screen is now displayed.
      expect(find.byType(IssuesScreen), findsOneWidget);
      // Additionally, verify a piece of UI unique to the Issues screen.
      expect(find.text('Issues'), findsOneWidget);
    },
  );
}
