import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/users.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:mock_exceptions/mock_exceptions.dart';
import 'package:firebase_auth/firebase_auth.dart';

void main() {
  testWidgets(
      'TC05: Login with wrong password shows error and stays on Login screen',
      (WidgetTester tester) async {
    // -----------------------------------------------------------------------
    // Arrange – create a MockFirebaseAuth that throws on sign‑in
    // -----------------------------------------------------------------------
    final MockFirebaseAuth auth = authFor(testStudent);
    whenCalling(
            Invocation.method(#signInWithEmailAndPassword, null))
        .on(auth)
        .thenThrow(FirebaseAuthException(
          code: 'wrong-password',
          message: 'Wrong password',
        ));

    // -----------------------------------------------------------------------
    // Act – pump the LoginScreen (user is logged out)
    // -----------------------------------------------------------------------
    await pumpApp(tester, const LoginScreen(), auth: auth);

    // Enter a registered e‑mail
    await tester.enterText(
        find.byKey(const Key('login_email')), testStudent.email);
    // Enter an incorrect password
    await tester.enterText(
        find.byKey(const Key('login_password')), 'incorrectPassword');

    // Tap the login button
    await tester.tap(find.byKey(const Key('login_button')));
    await tester.pumpAndSettle();

    // -----------------------------------------------------------------------
    // Assert – error message is shown and we stay on the Login screen
    // -----------------------------------------------------------------------
    expect(find.textContaining('Wrong password'), findsOneWidget);
    // The login button (or any other widget unique to the Login screen) must
    // still be present, confirming we have not navigated away.
    expect(find.byKey(const Key('login_button')), findsOneWidget);
  });
}
