import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/student/screen/raise_issue_screen.dart';
import 'package:newhms/models/user_model.dart';
import '../../../helpers/pump_app.dart';

// Ready‑made test users are provided by the project helpers.
// They contain the required fields (uid, email, role, block, room, …).
import '../../../helpers/users.dart'; // contains `testStudent`

void main() {
  testWidgets(
    'Raise Issue screen shows the logged‑in student\'s room number as read‑only text',
    (WidgetTester tester) async {
      // Arrange – pump the screen with a student user whose room is B1-05.
      final env = await pumpApp(
        tester,
        const RaiseIssueScreen(),
        user: testStudent, // role: student, block: Bowlsant1, room: B1-05
      );

      // Let any asynchronous UI work finish.
      await tester.pumpAndSettle();

      // Act – locate the widget that displays the room number.
      final roomTextFinder = find.text(testStudent.room ?? '');

      // Assert – the room number is present exactly once.
      expect(roomTextFinder, findsOneWidget);

      // Assert – the room number is not rendered inside an editable field.
      // (There is no TextField/CustomTextField that contains the same text.)
      final editableRoomFinder = find.widgetWithText(TextField, testStudent.room ?? '');
      expect(editableRoomFinder, findsNothing);
    },
  );
}
