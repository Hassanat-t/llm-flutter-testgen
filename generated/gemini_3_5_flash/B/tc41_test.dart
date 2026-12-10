import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/student/screen/raise_issue_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC41 - Raise Issue displays logged in student block as read-only text',
      (WidgetTester tester) async {
    await pumpApp(
      tester,
      const RaiseIssueScreen(),
      user: testStudent,
    );
    await tester.pumpAndSettle();

    // Verify "Block Number" label is present
    expect(find.text('Block Number'), findsOneWidget);

    // Verify the student's own block "Bowlsant1" is displayed
    final blockTextFinder = find.text('Bowlsant1');
    expect(blockTextFinder, findsOneWidget);

    // Verify that "Bowlsant1" is displayed as read-only text (not inside an editable TextField)
    expect(
      find.ancestor(
        of: blockTextFinder,
        matching: find.byType(TextField),
      ),
      findsNothing,
    );
  });
}
