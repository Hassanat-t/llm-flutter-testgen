import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/student/screen/raise_issue_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC41 - Raise Issue screen shows student block as read-only text', (WidgetTester tester) async {
    await pumpApp(
      tester,
      const RaiseIssueScreen(),
      user: testStudent,
    );

    await tester.pumpAndSettle();

    // Verify that the block number "Bowlsant1" is displayed as read-only text for the student
    expect(find.text('Bowlsant1'), findsOneWidget);
  });
}
