import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/home/home_screen.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/users.dart'; // contains testStudent

void main() {
  testWidgets('TC26 – Student cannot access All Issues from Dashboard',
      (WidgetTester tester) async {
    // Arrange: show the Dashboard (HomeScreen) with a logged‑in student.
    await pumpApp(tester, const HomeScreen(), user: testStudent);

    // Verify the Dashboard is displayed.
    expect(find.byType(HomeScreen), findsOneWidget);

    // Act: tap the "All Issues" button (or list tile) on the Dashboard.
    final allIssuesFinder = find.text('All Issues');
    expect(allIssuesFinder, findsOneWidget,
        reason: 'The Dashboard should contain an "All Issues" option.');
    await tester.ensureVisible(allIssuesFinder);
    await tester.tap(allIssuesFinder);
    await tester.pumpAndSettle();

    // Assert: an access‑denied message is shown.
    expect(find.text('You do not have access to this feature'), findsOneWidget,
        reason:
            'Students should see a warning when trying to open the All Issues screen.');

    // Assert: the screen has not changed – the Dashboard is still present.
    expect(find.byType(HomeScreen), findsOneWidget,
        reason: 'The app should remain on the Dashboard after the denied navigation.');
  });
}
