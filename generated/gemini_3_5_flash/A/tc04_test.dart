import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';
import 'package:newhms/features/home/home_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC04 - Student login with correct credentials navigates to Dashboard', (WidgetTester tester) async {
    final fs = FakeFirebaseFirestore();
    await seedUser(fs, testStudent);
    final auth = authFor(testStudent);

    await pumpApp(
      tester,
      const LoginScreen(),
      auth: auth,
      firestore: fs,
    );

    await tester.enterText(find.byKey(const Key('login_email')), testStudent.email);
    await tester.enterText(find.byKey(const Key('login_password')), 'password123');

    final loginButton = find.byKey(const Key('login_button'));
    await tester.ensureVisible(loginButton);
    await tester.tap(loginButton);
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
