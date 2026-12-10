import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/student/screen/profile_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC50 - Update profile phone number successfully', (WidgetTester tester) async {
    final fs = FakeFirebaseFirestore();
    await seedUser(fs, testStudent);

    await pumpApp(
      tester,
      const ProfileScreen(),
      user: testStudent,
      firestore: fs,
    );

    final phoneFinder = find.byKey(const Key('profile_phone'));
    final updateButtonFinder = find.byKey(const Key('profile_update_button'));

    const newPhoneNumber = '1234567890';

    await tester.ensureVisible(phoneFinder);
    await tester.enterText(phoneFinder, newPhoneNumber);
    await tester.pump();

    await tester.ensureVisible(updateButtonFinder);
    await tester.tap(updateButtonFinder);
    await tester.pumpAndSettle();

    expect(find.text('Profile updated successfully!'), findsOneWidget);

    final userDoc = await fs.collection('users').doc(testStudent.uid).get();
    expect(userDoc.exists, isTrue);
    expect(userDoc.data()?['phone'], equals(newPhoneNumber));
  });
}
