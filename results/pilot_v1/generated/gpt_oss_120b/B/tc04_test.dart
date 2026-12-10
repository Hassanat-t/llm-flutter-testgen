// test/generated/auth/login/tc04_login_success_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore_mocks/cloud_firestore_mocks.dart';
import 'package:mock_exceptions/mock_exceptions.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';
import 'package:newhms/models/user_model.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC04 – Student enters correct credentials and is taken to the Dashboard',
    (WidgetTester tester) async {
      // ----------------------------------------------------------------------
      // Arrange – set up fake Firestore, mock Auth and seed a student user.
      // ----------------------------------------------------------------------
      final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();

      // `testStudent` is a ready‑made UserModel (role: student, …)
      await seedUser(firestore, testStudent);

      // Mock FirebaseAuth that signs in successfully with the test student.
      final MockFirebaseAuth auth = authFor(testStudent);

      // ----------------------------------------------------------------------
      // Act – pump the LoginScreen inside the test harness.
      // ----------------------------------------------------------------------
      final env = await pumpApp(
        tester,
        const LoginScreen(),
        firestore: firestore,
        auth: auth,
      );

      // Fill in the login form.
      await tester.enterText(
        find.byKey(const Key('login_email')),
        testStudent.email,
      );
      await tester.enterText(
        find.byKey(const Key('login_password')),
        testStudent.password,
      );

      // Tap the login button and wait for all async work to finish.
      await tester.tap(find.byKey(const Key('login_button')));
      await tester.pumpAndSettle();

      // ----------------------------------------------------------------------
      // Assert – the user provider now holds the logged‑in student and the
      // login screen is no longer visible (i.e. navigation occurred).
      // ----------------------------------------------------------------------
      expect(env.provider.user, isNotNull,
          reason: 'UserProvider should contain a user after successful login');
      expect(env.provider.user?.uid, equals(testStudent.uid),
          reason: 'The stored user should be the test student');

      // The login button should have been removed because the screen was popped.
      expect(find.byKey(const Key('login_button')), findsNothing);
    },
  );
}
