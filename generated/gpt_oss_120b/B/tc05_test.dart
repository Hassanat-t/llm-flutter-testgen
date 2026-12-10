import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';
import 'package:newhms/models/user_model.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:mock_exceptions/mock_exceptions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/test_users.dart'; // assumes this file defines testStudent

void main() {
  testWidgets(
    'TC05 – Login with a registered email and wrong password shows an error '
    'SnackBar and stays on the Login screen',
    (WidgetTester tester) async {
      // ----------------------------------------------------------------------
      // Arrange – create a mock auth that throws on sign‑in
      // ----------------------------------------------------------------------
      final mockAuth = MockFirebaseAuth(
        mockUser: MockUser(
          uid: testStudent.uid,
          email: testStudent.email,
        ),
      );

      // Simulate FirebaseAuthException for wrong password
      whenCalling(
        Invocation.method(#signInWithEmailAndPassword, null),
      )
          .on(mockAuth)
          .thenThrow(
        FirebaseAuthException(
          code: 'wrong-password',
          message: 'Wrong password',
        ),
      );

      // ----------------------------------------------------------------------
      // Act – pump the LoginScreen and perform the UI actions
      // ----------------------------------------------------------------------
      // No user is logged in yet, so we do NOT pass a user to pumpApp.
      await pumpApp(tester, const LoginScreen(), auth: mockAuth);

      // Fill the email field with a registered email
      await tester.enterText(
        find.byKey(const Key('login_email')),
        testStudent.email,
      );

      // Fill the password field with an incorrect password
      await tester.enterText(
        find.byKey(const Key('login_password')),
        'incorrectPassword',
      );

      // Tap the login button
      await tester.tap(find.byKey(const Key('login_button')));
      // Wait for async work (SnackBar, setState, etc.)
      await tester.pumpAndSettle();

      // ----------------------------------------------------------------------
      // Assert – an error SnackBar is shown and we are still on the LoginScreen
      // ----------------------------------------------------------------------
      // The SnackBar should contain the FirebaseAuthException message.
      expect(find.text('Wrong password'), findsOneWidget);

      // The login button (and thus the whole screen) should still be present.
      expect(find.byKey(const Key('login_button')), findsOneWidget);
    },
  );
}
