import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/users.dart';      // provides testStudent, etc.
import '../../../helpers/auth.dart';       // provides authFor(...)
import '../../../helpers/seed.dart';       // provides seedUser(...)

import 'package:newhms/features/auth/screens/login_screen.dart';
import 'package:newhms/features/home/home_screen.dart';

void main() {
  testWidgets(
    'TC04 – Student enters correct credentials and is taken to the Dashboard',
    (WidgetTester tester) async {
      // ----- Arrange ---------------------------------------------------------
      // Fake Firestore with the student user already stored.
      final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();
      await seedUser(firestore, testStudent);

      // Mock Auth that will successfully sign‑in the student.
      final MockFirebaseAuth auth = authFor(testStudent);

      // Pump the LoginScreen inside the test app environment.
      await pumpApp(
        tester,
        const LoginScreen(),
        auth: auth,
        firestore: firestore,
      );

      // ----- Act -------------------------------------------------------------
      // Fill in email and password fields.
      await tester.enterText(
        find.byKey(const Key('login_email')),
        testStudent.email,
      );
      await tester.enterText(
        find.byKey(const Key('login_password')),
        testStudent.password,
      );

      // Tap the login button.
      await tester.tap(find.byKey(const Key('login_button')));
      // Wait for all async work (Firebase sign‑in, navigation, SnackBars, …).
      await tester.pumpAndSettle();

      // ----- Assert ----------------------------------------------------------
      // After a successful login the app should navigate to the Dashboard.
      expect(find.byType(HomeScreen), findsOneWidget);
    },
  );
}
