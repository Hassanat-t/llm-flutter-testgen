import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/student/screen/raise_issue_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC38 - Raise Issue screen displays required fields and submit button', (WidgetTester tester) async {
    final fs = FakeFirebaseFirestore();
    await seedUser(fs, testStudent);

    await pumpApp(
      tester,
      const RaiseIssueScreen(),
      user: testStudent,
      firestore: fs,
    );

    expect(find.text('Room Number'), findsOneWidget);
    expect(find.text('Block Number'), findsOneWidget);
    expect(find.text('Your Email ID'), findsOneWidget);
    expect(find.text('Phone Number'), findsOneWidget);
    expect(find.text('Issue you are facing?'), findsOneWidget);
    expect(find.text('Comment'), findsOneWidget);
    expect(find.byKey(const Key('raise_issue_submit')), findsOneWidget);
  });
}
