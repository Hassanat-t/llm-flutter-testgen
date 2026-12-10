import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:newhms/features/student/screen/profile_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC50 – Profile: change phone number and update', (WidgetTester tester) async {
    // Arrange – create a fake Firestore and seed the logged‑in student user.
    final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();
    await seedUser(firestore, testStudent); // testStudent is a ready‑made UserModel.

    // Act – pump the Profile screen with the seeded user.
    final env = await pumpApp(
      tester,
      const ProfileScreen(),
      user: testStudent,
      firestore: firestore,
    );

    // New phone number to set.
    const String newPhone = '5551234567';

    // Locate the phone TextFormField and the Update button.
    final Finder phoneField = find.byKey(const Key('profile_phone'));
    final Finder updateButton = find.byKey(const Key('profile_update_button'));

    // Ensure the phone field is visible (it may be below the fold).
    await tester.ensureVisible(phoneField);
    await tester.pumpAndSettle();

    // Enter the new phone number.
    await tester.enterText(phoneField, newPhone);
    await tester.pumpAndSettle();

    // Tap the Update Profile button.
    await tester.tap(updateButton);
    await tester.pumpAndSettle(); // Wait for async work, SnackBar, navigation, etc.

    // Assert – a success SnackBar is shown.
    expect(find.text('Profile updated successfully!'), findsOneWidget);

    // Verify that the phone number was persisted in Firestore.
    final docSnapshot = await env.firestore
        .collection('users')
        .doc(testStudent.uid)
        .get();

    expect(docSnapshot.data()?['phone'], newPhone);
  });
}
