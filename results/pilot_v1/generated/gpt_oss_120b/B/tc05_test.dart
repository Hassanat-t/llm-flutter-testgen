import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';
import '../../../helpers/pump_app.dart';
import 'package:newhms/models/user_model.dart';
import 'package:mock_exceptions/mock_exceptions.dart';
import 'package:firebase_auth/firebase_auth.dart';

void main() {
  testWidgets(
    'TC05 – entering a registered email with a wrong password shows an error '
    'SnackBar and the user stays on the Login screen',
    (WidgetTester tester) async {
      // ----------------------------------------------------------------------
      // Arrange – create a MockFirebaseAuth that throws a FirebaseAuthException
      // ----------------------------------------------------------------------
      final auth = authFor(testStudent);
      whenCalling(
        Invocation.method(#signInWithEmailAndPassword, null),
      ).on(auth).thenThrow(
        FirebaseAuthException(
          code: 'wrong-password',
          message: 'Wrong password',
        ),
      );

      // ----------------------------------------------------------------------
      // Act – pump the LoginScreen with the mocked auth instance
      // ----------------------------------------------------------------------
      await pumpApp(tester, const LoginScreen(), auth: auth);

      // Fill in the email field with a registered email
      await tester.enterText(
        find.byKey(const Key('login_email')),
        testStudent.email,
      );

      // Fill in the password field with an incorrect password
      await tester.enterText(
        find.byKey(const Key('login_password')),
        'incorrectPassword',
      );

      // Tap the login button
      await tester.tap(find.byKey(const Key('login_button')));
      await tester.pumpAndSettle(); // wait for async work & SnackBar

      // ----------------------------------------------------------------------
      // Assert – an error SnackBar is shown and we are still on the LoginScreen
      // ----------------------------------------------------------------------
      expect(find.text('Wrong password'), findsOneWidget,
          reason: 'The error message from FirebaseAuthException should be shown');

      // The login button should still be present (i.e., we have not navigated away)
      expect(find.byKey(const Key('login_button')), findsOneWidget,
          reason: 'The user should remain on the Login screen after a failed login');
    },
  );
}
