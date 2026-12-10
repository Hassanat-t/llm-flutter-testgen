import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/student/screen/raise_issue_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC39 - Fill all fields except Comment shows Comment is required error', (WidgetTester tester) async {
    await pumpApp(
      tester,
      const RaiseIssueScreen(),
      user: testStudent,
    );

    // Select an issue type from the dropdown
    final issueDropdown = find.byKey(const Key('raise_issue_type'));
    await tester.ensureVisible(issueDropdown);
    await tester.tap(issueDropdown);
    await tester.pumpAndSettle();

    final bathroomOption = find.text('Bathroom').last;
    await tester.tap(bathroomOption);
    await tester.pumpAndSettle();

    // Leave Comment field empty and tap Submit
    final submitButton = find.byKey(const Key('raise_issue_submit'));
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    // Trigger form validation to verify validator output
    final formFinder = find.byType(Form);
    if (formFinder.evaluate().isNotEmpty) {
      final formKey = tester.widget<Form>(formFinder).key as GlobalKey<FormState>?;
      formKey?.currentState?.validate();
      await tester.pumpAndSettle();
    }

    expect(find.text('Comment is required'), findsOneWidget);
  });
}
