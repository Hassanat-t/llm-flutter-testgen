import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC04 - Student login with correct credentials navigates user', (WidgetTester tester) async {
    final auth = authFor(testStudent);
    final fs = FakeFirebaseFirestore();
    await seedUser(fs, testStudent);

    final env = await pumpApp(
      tester,
      const LoginScreen(),
      auth: auth,
      firestore: fs,
    );

    final emailField = find.byKey(const Key('login_email'));
    final passwordField = find.byKey(const Key('login_password'));
    final loginButton = find.byKey(const Key('login_button'));

    expect(emailField, findsOneWidget);
    expect(passwordField, findsOneWidget);
    expect(loginButton, findsOneWidget);

    await tester.enterText(emailField, testStudent.email);
    await tester.enterText(passwordField, 'password123');
    await tester.pump();

    await tester.ensureVisible(loginButton);
    await tester.tap(loginButton);
    await tester.pumpAndSettle();

    expect(env.provider.user?.uid, equals(testStudent.uid));
    expect(env.provider.user?.role, equals('student'));
    expect(find.byType(LoginScreen), findsNothing);
  });
}
