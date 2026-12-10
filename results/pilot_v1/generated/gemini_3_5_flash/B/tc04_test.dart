import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC04 - Enter correct student email and password, tap Login, takes user to Dashboard', (WidgetTester tester) async {
    final fs = FakeFirebaseFirestore();
    await seedUser(fs, testStudent);
    final auth = authFor(testStudent);

    final env = await pumpApp(
      tester,
      const LoginScreen(),
      firestore: fs,
      auth: auth,
    );

    // Enter the student's correct email and password
    await tester.enterText(find.byKey(const Key('login_email')), testStudent.email);
    await tester.enterText(find.byKey(const Key('login_password')), 'password123');

    // Tap Login button
    final loginBtn = find.byKey(const Key('login_button'));
    await tester.ensureVisible(loginBtn);
    await tester.tap(loginBtn);
    await tester.pumpAndSettle();

    // Verify user profile is set in UserProvider and LoginScreen is popped
    expect(env.provider.user, isNotNull);
    expect(env.provider.user?.uid, equals(testStudent.uid));
    expect(env.provider.user?.role, equals('student'));
    expect(find.byType(LoginScreen), findsNothing);
  });
}
