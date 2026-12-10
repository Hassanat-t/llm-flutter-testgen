import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/student/screen/raise_issue_screen.dart';
import 'package:newhms/models/user_model.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/users.dart'; // contains testStudent, testStaff, testAdmin

void main() {
  testWidgets('TC41 – Raise Issue shows student block as read‑only text',
      (WidgetTester tester) async {
    // Arrange: pump the Raise Issue screen with a logged‑in student.
    final env = await pumpApp(
      tester,
      const RaiseIssueScreen(),
      user: testStudent, // role: student, block: Bowlsant1
    );

    // Act: let the widget settle.
    await tester.pumpAndSettle();

    // Assert: the block number "Bowlsant1" is displayed as plain text.
    final blockTextFinder = find.text('Bowlsant1');
    expect(blockTextFinder, findsOneWidget,
        reason: 'The student\'s block should be shown on the screen');

    // Additionally ensure that the displayed widget is a Text (read‑only) and not an
    // editable field such as TextFormField.
    final widget = tester.widget(blockTextFinder);
    expect(widget, isA<Text>(),
        reason: 'Block number must be rendered with a Text widget, not an input field');

    // Verify that no TextFormField contains the block value (i.e. it is not editable).
    final editableFields = find.byType(TextFormField);
    for (final element in editableFields.evaluate()) {
      final field = element.widget as TextFormField;
      final controller = field.controller;
      if (controller != null && controller.text == 'Bowlsant1') {
        fail('Block number is present in an editable TextFormField, but should be read‑only');
      }
    }

    // Clean up (optional, env is not used further).
    env.auth.signOut();
  });
}
