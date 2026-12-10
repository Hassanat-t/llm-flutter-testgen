import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC04 - Student enters correct email and password and is navigated to Dashboard', (WidgetTester tester) async {
    final fs = FakeFirebaseFirestore();
    await seedUser(fs, testStudent);
    final auth = authFor(testStudent);

    await pumpApp(
      tester,
      const LoginScreen(),
      auth: auth,
      firestore: fs,
    );

    final emailField = find.byKey(const Key('login_email'));
    final passwordField = find.byKey(const Key('login_password'));
    final loginButton = find.byKey(const Key('login_button'));

    await tester.enterText(emailField, testStudent.email);
    await tester.enterText(passwordField, 'password123');

    await tester.ensureVisible(loginButton);
    await tester.tap(loginButton);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('login_button')), findsNothing);
    expect(find.textContaining('Dashboard', findRichText: true), findsOneWidget);
  });
}
