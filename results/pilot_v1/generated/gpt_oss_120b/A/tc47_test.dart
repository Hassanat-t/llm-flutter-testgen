import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/models/user_model.dart';
import 'package:newhms/features/room/screens/change_room_screen.dart';
import 'package:cloud_firestore_mocks/cloud_firestore_mocks.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC47 – Change Room: validation error when fields are empty',
      (WidgetTester tester) async {
    // -----------------------------------------------------------------------
    // Arrange – set up a fake Firestore with a logged‑in student user.
    // -----------------------------------------------------------------------
    final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();
    await seedUser(firestore, testStudent); // writes the user to 'users' collection

    // Pump the ChangeRoomScreen wrapped in the test harness.
    final env = await pumpApp(
      tester,
      const ChangeRoomScreen(),
      user: testStudent,
      firestore: firestore,
    );

    // -----------------------------------------------------------------------
    // Act – tap the submit button while all fields are left empty.
    // -----------------------------------------------------------------------
    final Finder submitButton = find.byKey(const Key('change_room_submit'));

    // Ensure the button is visible (it may be below the fold).
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    // -----------------------------------------------------------------------
    // Assert – a validation error is shown and no request document is created.
    // -----------------------------------------------------------------------

    // 1. Validation error: the UI shows a message containing the word “required”.
    //    Adjust the expected text if the app uses a different wording.
    expect(
      find.textContaining('required', findRichText: true),
      findsOneWidget,
      reason: 'A validation error should be displayed when fields are empty.',
    );

    // 2. No request was sent to Firestore.
    final QuerySnapshot requestSnapshot =
        await firestore.collection('room_change_requests').get();
    expect(
      requestSnapshot.docs,
      isEmpty,
      reason: 'No room‑change request should be written when validation fails.',
    );

    // Optional: ensure the auth state has not changed.
    expect(env.auth.currentUser?.uid, testStudent.uid);
  });
}
