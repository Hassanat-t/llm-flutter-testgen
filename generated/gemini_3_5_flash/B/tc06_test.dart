import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('Show error when user record is not found in Firestore', (WidgetTester tester) async {
    final auth = authFor(testStudent);
    final fs = FakeFirebaseFirestore();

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
