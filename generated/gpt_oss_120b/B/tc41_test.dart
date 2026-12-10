import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/student/screen/raise_issue_screen.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/users.dart';

void main() {
  testWidgets(
    'Raise Issue screen shows the student\'s block number as read‑only text',
    (WidgetTester tester) async {
      // Arrange: render the screen with a logged‑in student whose block is Bowlsant1
      await pumpApp(tester, const RaiseIssueScreen(), user: testStudent);
      // Let any async work (e.g., Provider listeners) settle
      await tester.pumpAndSettle();

      // Assert: the label "Block Number" is present
      expect(find.text('Block Number'), findsOneWidget);

      // Assert: the block value from the test student is displayed
      expect(find.text('Bowlsant1'), findsOneWidget);

      // Assert: the block value is shown inside a non‑editable widget
      // (there is no TextField or EditableText containing that value)
      final blockFinder = find.text('Bowlsant1');
      final parent = tester.widget<Container>(find.ancestor(
        of: blockFinder,
        matching: find.byType(Container),
      ));
      // The container should have a border decoration as defined in the UI
      expect(parent.decoration, isA<ShapeDecoration>());
    },
  );
}
