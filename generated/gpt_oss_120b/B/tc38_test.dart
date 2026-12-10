/// test/generated/raise_issue/student/raise_issue_test.dart
///
/// TC38 – Verify that the **Raise Issue** screen (student role) displays all
/// required fields when the student is logged in.
///
/// The test follows the project‑wide conventions:
///   • Uses `pumpApp` from `test/helpers/pump_app.dart` to wrap the screen in a
///     `MaterialApp` with fake Firebase services.
///   • Seeds the fake Firestore with the test student user before pumping the
///     widget.
///   • Checks for the presence of each label, the pre‑filled user data, the
///     dropdown, the comment field and the submit button.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:newhms/features/student/screen/raise_issue_screen.dart';
import 'package:newhms/models/user_model.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/seed_user.dart';
import '../../../helpers/users.dart';

void main() {
  testWidgets('TC38 – Raise Issue screen shows all required fields',
      (WidgetTester tester) async {
    // -----------------------------------------------------------------------
    // 1️⃣  Prepare a fake Firestore instance and seed it with the test student.
    // -----------------------------------------------------------------------
    final FakeFirebaseFirestore fakeFs = FakeFirebaseFirestore();
    await seedUser(fakeFs, testStudent); // writes the user document to 'users'

    // -----------------------------------------------------------------------
    // 2️⃣  Pump the RaiseIssueScreen with the student already logged in.
    // -----------------------------------------------------------------------
    // `pumpApp` returns an environment object containing the fake auth,
    // firestore and the UserProvider.  We only need the widget tree for the
    // assertions, but keeping the returned env makes the pattern explicit.
    await pumpApp(
      tester,
      const RaiseIssueScreen(),
      user: testStudent,
      firestore: fakeFs,
    );

    // Let any asynchronous work (e.g. provider loading) settle.
    await tester.pumpAndSettle();

    // -----------------------------------------------------------------------
    // 3️⃣  Verify static labels are present.
    // -----------------------------------------------------------------------
    expect(find.text('Room Number'), findsOneWidget);
    expect(find.text('Block Number'), findsOneWidget);
    expect(find.text('Your Email ID'), findsOneWidget);
    expect(find.text('Phone Number'), findsOneWidget);
    expect(find.text('Issue you are facing?'), findsOneWidget);
    expect(find.text('Comment'), findsOneWidget);

    // -----------------------------------------------------------------------
    // 4️⃣  Verify the user‑specific values are displayed correctly.
    // -----------------------------------------------------------------------
    expect(find.text(testStudent.room ?? ''), findsOneWidget);
    expect(find.text(testStudent.block ?? ''), findsOneWidget);
    expect(find.text(testStudent.email), findsOneWidget);
    expect(find.text(testStudent.phoneNumber ?? ''), findsOneWidget);

    // -----------------------------------------------------------------------
    // 5️⃣  Verify interactive widgets (dropdown, comment field, submit button).
    // -----------------------------------------------------------------------
    // Dropdown for issue type.
    expect(find.byKey(const Key('raise_issue_type')), findsOneWidget);
    // Comment text field.
    expect(find.byKey(const Key('raise_issue_comment')), findsOneWidget);
    // Submit button.
    expect(find.byKey(const Key('raise_issue_submit')), findsOneWidget);
    expect(find.widgetWithText(CustomButton, 'Submit'), findsOneWidget);
  });
}
