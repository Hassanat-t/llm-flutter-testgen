import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC06 - Auth account exists but no Firestore document shows error and stays on Login screen', (WidgetTester tester) async {
    final fs = FakeFirebaseFirestore();
    final auth = authFor(testStudent);

    await pumpApp(
      tester,
      const LoginScreen(),
      auth: auth,
      firestore: fs,
    );

    await tester.enterText(find.byKey(const Key('login_email')), testStudent.email);
    await tester.enterText(find.byKey(const Key('login_password')), 'password123');

    await tester.ensureVisible(find.byKey(const Key('login_button')));
    await tester.tap(find.byKey(const Key('login_button')));
    await tester.pumpAndSettle();

    expect(find.text('User record not found in Firestore'), findsOneWidget);
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
