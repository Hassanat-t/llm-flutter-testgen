import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/student/screen/raise_issue_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC39 - Fill all fields except Comment shows "Comment is required"', (WidgetTester tester) async {
    await pumpApp(
      tester,
      const RaiseIssueScreen(),
      user: testStudent,
    );

    final typeFinder = find.byKey(const Key('raise_issue_type'));
    if (typeFinder.evaluate().isNotEmpty) {
      await tester.ensureVisible(typeFinder);
      await tester.tap(typeFinder);
      await tester.pumpAndSettle();

      final dropdownItem = find.byType(DropdownMenuItem<String>).first;
      if (dropdownItem.evaluate().isNotEmpty) {
        await tester.tap(dropdownItem);
        await tester.pumpAndSettle();
      } else {
        await tester.enterText(typeFinder, 'Plumbing');
        await tester.pumpAndSettle();
      }
    }

    final submitButton = find.byKey(const Key('raise_issue_submit'));
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(find.text('Comment is required'), findsOneWidget);
  });
}
