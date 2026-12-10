import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/student/screen/raise_issue_screen.dart';
import 'package:newhms/models/user_model.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'Raise Issue shows the student\'s own room number as read‑only text',
    (WidgetTester tester) async {
      // ----------------------------------------------------------------------
      // Arrange – create a fake Firestore and seed the logged‑in student user.
      // ----------------------------------------------------------------------
      final FakeFirebaseFirestore fs = FakeFirebaseFirestore();
      await seedUser(fs, testStudent); // writes testStudent to the 'users' collection

      // ----------------------------------------------------------------------
      // Act – pump the RaiseIssueScreen with the student already logged in.
      // ----------------------------------------------------------------------
      final env = await pumpApp(
        tester,
        const RaiseIssueScreen(),
        user: testStudent,
        firestore: fs,
      );

      // Wait for any asynchronous UI work (e.g., Firestore reads) to finish.
      await tester.pumpAndSettle();

      // ----------------------------------------------------------------------
      // Assert – the room number "B1-05" is displayed as plain text.
      // ----------------------------------------------------------------------
      expect(find.text('B1-05'), findsOneWidget,
          reason: 'The student\'s room should be shown on the screen.');

      // ----------------------------------------------------------------------
      // Assert – the same room number is NOT inside an editable field.
      // ----------------------------------------------------------------------
      final Finder roomInEditableField = find.descendant(
        of: find.byType(TextFormField),
        matching: find.text('B1-05'),
      );
      expect(roomInEditableField, findsNothing,
          reason:
              'The room number must be read‑only; it should not appear inside a TextFormField.');
    },
  );
}
