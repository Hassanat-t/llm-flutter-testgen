import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/admin/screen/create_staff.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('Create Staff with invalid email shows Invalid email address error',
      (WidgetTester tester) async {
    final fs = FakeFirebaseFirestore();
    await seedUser(fs, testAdmin);

    await pumpApp(
      tester,
      const CreateStaff(),
      user: testAdmin,
      firestore: fs,
    );

    await tester.enterText(
        find.byKey(const Key('staff_username')), 'staff_user');
    await tester.enterText(find.byKey(const Key('staff_first_name')), 'John');
    await tester.enterText(find.byKey(const Key('staff_last_name')), 'Doe');
    await tester.enterText(find.byKey(const Key('staff_job_role')), 'Warden');
    await tester.enterText(find.byKey(const Key('staff_email')), 'abc');
    await tester.enterText(
        find.byKey(const Key('staff_password')), 'password123');
    await tester.enterText(
        find.byKey(const Key('staff_phone')), '1234567890');

    final createButton = find.byKey(const Key('create_staff_button'));
    await tester.ensureVisible(createButton);
    await tester.tap(createButton);
    await tester.pumpAndSettle();

    expect(find.text('Invalid email address'), findsOneWidget);
  });
}
