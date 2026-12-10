import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/admin/screen/issue_details_screen.dart';
import 'package:newhms/features/home/home_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC30 - Staff can navigate to All Issues screen from Dashboard', (WidgetTester tester) async {
    await pumpApp(
      tester,
      const HomeScreen(),
      user: testStaff,
    );

    final allIssuesButton = find.text('All Issues');
    expect(allIssuesButton, findsOneWidget);

    await tester.ensureVisible(allIssuesButton);
    await tester.tap(allIssuesButton);
    await tester.pumpAndSettle();

    expect(find.byType(IssueScreen), findsOneWidget);
  });
}
