import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/student/screen/profile_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC50 - Change Phone Number and update profile successfully', (WidgetTester tester) async {
    final fs = FakeFirebaseFirestore();
    await seedUser(fs, testStudent);

    await pumpApp(
      tester,
      const ProfileScreen(),
      user: testStudent,
      firestore: fs,
    );
    await tester.pumpAndSettle();

    const newPhoneNumber = '0987654321';

    final phoneField = find.byKey(const Key('profile_phone'));
    await tester.ensureVisible(phoneField);
    await tester.enterText(phoneField, newPhoneNumber);
    await tester.pumpAndSettle();

    final updateButton = find.byKey(const Key('profile_update_button'));
    await tester.ensureVisible(updateButton);
    await tester.tap(updateButton);
    await tester.pumpAndSettle();

    expect(find.text('Profile updated successfully!'), findsOneWidget);

    final userDoc = await fs.collection('users').doc(testStudent.uid).get();
    expect(userDoc.data()?['phone'], equals(newPhoneNumber));
  });
}
