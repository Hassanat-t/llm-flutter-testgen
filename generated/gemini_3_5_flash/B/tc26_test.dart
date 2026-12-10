import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/admin/screen/issue_details_screen.dart';
import 'package:newhms/features/home/home_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC26 - Student tapping All Issues shows access denied message and does not navigate', (WidgetTester tester) async {
    await pumpApp(tester, const HomeScreen(), user: testStudent);
    await tester.pumpAndSettle();

    final allIssuesFinder = find.text('All\nIssues');
    expect(allIssuesFinder, findsOneWidget);

    await tester.ensureVisible(allIssuesFinder);
    await tester.tap(allIssuesFinder);
    await tester.pumpAndSettle();

    expect(find.text('You do not have access to this feature'), findsOneWidget);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(IssueScreen), findsNothing);
  });
}
