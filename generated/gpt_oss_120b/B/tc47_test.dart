import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/student/screen/change_room_screen.dart';
import 'package:newhms/models/user_model.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC47 – Change Room: validation prevents empty submission',
      (WidgetTester tester) async {
    // -----------------------------------------------------------------------
    // Arrange – create a fake Firestore and seed the logged‑in student user.
    // -----------------------------------------------------------------------
    final testStudent = UserModel(
      uid: 'student123',
      email: 'student@example.com',
      firstName: 'John',
      lastName: 'Doe',
      username: 'jdoe',
      role: 'student',
      isActive: true,
      block: 'Bowlsant1',
      room: 'B1-05',
      phoneNumber: '1234567890',
    );

    final fs = FakeFirebaseFirestore();
    await fs
        .collection('users')
        .doc(testStudent.uid)
        .set(testStudent.toMap());

    // -----------------------------------------------------------------------
    // Act – pump the ChangeRoomScreen with the student already logged in.
    // -----------------------------------------------------------------------
    final env = await pumpApp(
      tester,
      const ChangeRoomScreen(),
      user: testStudent,
      firestore: fs,
    );

    // Ensure the screen is fully built.
    await tester.pumpAndSettle();

    // Find the submit button (no fields have been filled yet).
    final submitButton = find.byKey(const Key('change_room_submit'));
    expect(submitButton, findsOneWidget);

    // Tap the submit button.
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    // -----------------------------------------------------------------------
    // Assert – a validation error is shown.
    // -----------------------------------------------------------------------
    // The exact wording of the validation message is defined by the app.
    // The test looks for a SnackBar containing the word “required”.
    final snackBarFinder = find.byType(SnackBar);
    expect(snackBarFinder, findsOneWidget);
    expect(find.descendant(of: snackBarFinder, matching: find.textContaining('required')),
        findsOneWidget);

    // -----------------------------------------------------------------------
    // Assert – no room‑change request document has been written to Firestore.
    // -----------------------------------------------------------------------
    final requestSnap = await env.firestore
        .collection('room_change_requests')
        .get();

    expect(requestSnap.docs, isEmpty);
  });
}
