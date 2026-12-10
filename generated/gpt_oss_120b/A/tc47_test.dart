// test/generated/change_room/validation/tc47_change_room_validation_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/student/screen/change_room_screen.dart';
import 'package:newhms/models/user_model.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC47 – Change Room: validation error shown and no request is sent when fields are empty',
    (WidgetTester tester) async {
      // Arrange – create a fake Firestore and seed the logged‑in student user.
      final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();
      await seedUser(firestore, testStudent); // writes testStudent to 'users' collection

      // Act – pump the ChangeRoomScreen with the student user.
      final env = await pumpApp(
        tester,
        const ChangeRoomScreen(),
        user: testStudent,
        firestore: firestore,
      );

      // Ensure the submit button is present.
      final Finder submitButton = find.byKey(const Key('change_room_submit'));
      expect(submitButton, findsOneWidget);

      // Tap the submit button while all fields are empty.
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      // Assert – a validation error should be displayed.
      // The exact text depends on the implementation; we look for any widget
      // containing the word “required”.
      expect(find.textContaining('required'), findsWidgets);

      // Also assert that no room‑change request document was created.
      final QuerySnapshot requestSnapshot =
          await firestore.collection('room_change_requests').get();
      expect(requestSnapshot.docs, isEmpty);
    },
  );
}
