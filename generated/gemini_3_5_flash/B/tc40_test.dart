import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/student/screen/raise_issue_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC40 - Room Number shows student room as read-only text',
      (WidgetTester tester) async {
    // Pump RaiseIssueScreen with testStudent who has room 'B1-05'
    await pumpApp(tester, const RaiseIssueScreen(), user: testStudent);

    // Verify 'Room Number' section label is displayed
    expect(find.text('Room Number'), findsOneWidget);

    // Verify student's room number "B1-05" is displayed on screen
    expect(find.text('B1-05'), findsOneWidget);

    // Verify "B1-05" is displayed as read-only text and not inside an editable field
    expect(find.widgetWithText(TextField, 'B1-05'), findsNothing);
    expect(find.widgetWithText(TextFormField, 'B1-05'), findsNothing);
  });
}
