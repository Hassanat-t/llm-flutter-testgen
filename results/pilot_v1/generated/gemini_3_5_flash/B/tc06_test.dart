import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC06 - Login fails when user record is not found in Firestore', (WidgetTester tester) async {
    final auth = authFor(testStudent);
    final firestore = FakeFirebaseFirestore();

    await pumpApp(
      tester,
      const LoginScreen(),
      auth: auth,
      firestore: firestore,
    );

    await tester.enterText(find.byKey(const Key('login_email')), testStudent.email);
    await tester.enterText(find.byKey(const Key('login_password')), 'password123');

    final loginButton = find.byKey(const Key('login_button'));
    await tester.ensureVisible(loginButton);
    await tester.tap(loginButton);
    await tester.pumpAndSettle();

    expect(find.text('User record not found in Firestore'), findsOneWidget);
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
