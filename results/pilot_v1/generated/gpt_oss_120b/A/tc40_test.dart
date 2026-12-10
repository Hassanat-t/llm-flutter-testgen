import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/issue/screens/raise_issue_screen.dart';
import 'package:newhms/models/user_model.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/users.dart'; // contains testStudent, testStaff, testAdmin

void main() {
  testWidgets(
      'TC40: Raise Issue – shows "Room Number is required" when the room field is empty',
      (WidgetTester tester) async {
    // -------------------------------------------------
    // Arrange – launch the Raise Issue screen as a student
    // -------------------------------------------------
    final env = await pumpApp(
      tester,
      const RaiseIssueScreen(),
      user: testStudent, // student is already logged in
    );

    // Find the widgets we will interact with
    final typeField = find.byKey(const Key('raise_issue_type'));
    final commentField = find.byKey(const Key('raise_issue_comment'));
    final roomField = find.byKey(const Key('raise_issue_room'));
    final submitButton = find.byKey(const Key('raise_issue_submit'));

    // -------------------------------------------------
    // Fill the form (leave room number empty)
    // -------------------------------------------------
    await tester.ensureVisible(typeField);
    await tester.enterText(typeField, 'Plumbing');

    await tester.ensureVisible(commentField);
    await tester.enterText(commentField, 'Leaking pipe in bathroom');

    // Explicitly clear the room number field to simulate the user not entering it
    await tester.ensureVisible(roomField);
    await tester.enterText(roomField, '');

    // -------------------------------------------------
    // Act – tap the submit button
    // -------------------------------------------------
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    // -------------------------------------------------
    // Assert – validation message appears
    // -------------------------------------------------
    expect(find.text('Room Number is required'), findsOneWidget);
  });
}
