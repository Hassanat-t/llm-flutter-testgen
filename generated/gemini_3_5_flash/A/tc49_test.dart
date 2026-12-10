import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/student/screen/profile_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC49 - Profile fields are pre-filled with student data', (WidgetTester tester) async {
    final fs = FakeFirebaseFirestore();
    await seedUser(fs, testStudent);

    await pumpApp(
      tester,
      const ProfileScreen(),
      user: testStudent,
      firestore: fs,
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('profile_username')), findsOneWidget);
    expect(find.byKey(const Key('profile_first_name')), findsOneWidget);
    expect(find.byKey(const Key('profile_last_name')), findsOneWidget);
    expect(find.byKey(const Key('profile_phone')), findsOneWidget);

    expect(find.text(testStudent.username), findsWidgets);
    expect(find.text(testStudent.firstName), findsWidgets);
    expect(find.text(testStudent.lastName), findsWidgets);
    expect(find.text(testStudent.phone), findsWidgets);
  });
}
