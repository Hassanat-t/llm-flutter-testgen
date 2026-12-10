import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:newhms/features/student/screen/profile_screen.dart';
import 'package:newhms/models/user_model.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/users.dart'; // contains testStudent, testStaff, testAdmin

void main() {
  testWidgets('TC50 – Student can change phone number on Profile screen',
      (WidgetTester tester) async {
    // -----------------------------------------------------------------------
    // 1️⃣  Prepare a fake Firestore instance and seed it with the test student.
    // -----------------------------------------------------------------------
    final FakeFirebaseFirestore fakeFs = FakeFirebaseFirestore();
    await fakeFs
        .collection('users')
        .doc(testStudent.uid)
        .set(testStudent.toMap());

    // -----------------------------------------------------------------------
    // 2️⃣  Pump the ProfileScreen with the seeded Firestore and the logged‑in
    //     student (provided via the UserProvider inside pumpApp).
    // -----------------------------------------------------------------------
    final env = await pumpApp(
      tester,
      const ProfileScreen(),
      user: testStudent,
      firestore: fakeFs,
    );

    // Let any async initialisation settle.
    await tester.pumpAndSettle();

    // -----------------------------------------------------------------------
    // 3️⃣  Locate the phone‑number text field, make it visible and enter a new
    //     value.
    // -----------------------------------------------------------------------
    const String newPhone = '555‑1234';
    final Finder phoneField = find.byKey(const Key('profile_phone'));
    expect(phoneField, findsOneWidget);

    await tester.ensureVisible(phoneField);
    await tester.enterText(phoneField, newPhone);

    // -----------------------------------------------------------------------
    // 4️⃣  Tap the “Update Profile” button.
    // -----------------------------------------------------------------------
    final Finder updateButton = find.byKey(const Key('profile_update_button'));
    expect(updateButton, findsOneWidget);

    await tester.ensureVisible(updateButton);
    await tester.tap(updateButton);

    // The button triggers async work (Firestore update + SnackBar).
    await tester.pump(); // start the async call
    await tester.pumpAndSettle(); // wait for all animations / futures

    // -----------------------------------------------------------------------
    // 5️⃣  Verify the success SnackBar is shown.
    // -----------------------------------------------------------------------
    expect(find.text('Profile updated successfully!'), findsOneWidget);

    // -----------------------------------------------------------------------
    // 6️⃣  Verify the phone number was persisted in Firestore.
    // -----------------------------------------------------------------------
    final DocumentSnapshot<Map<String, dynamic>> snapshot = await env
        .firestore
        .collection('users')
        .doc(testStudent.uid)
        .get();

    final Map<String, dynamic>? data = snapshot.data();
    expect(data, isNotNull);
    expect(data!['phone'], equals(newPhone));
  });
}
