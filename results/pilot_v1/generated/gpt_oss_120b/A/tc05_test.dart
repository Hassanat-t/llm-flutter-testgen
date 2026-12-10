import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';
import 'package:newhms/models/user_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mock_exceptions/mock_exceptions.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
      'TC05 – entering a registered e‑mail with a wrong password shows an error '
      'and keeps the user on the Login screen',
      (WidgetTester tester) async {
    // -----------------------------------------------------------------------
    // Arrange – create a MockFirebaseAuth that throws on sign‑in
    // -----------------------------------------------------------------------
    final auth = authFor(testStudent); // returns a MockFirebaseAuth for testStudent
    whenCalling(Invocation.method(#signInWithEmailAndPassword, null))
        .on(auth)
        .thenThrow(FirebaseAuthException(
      code: 'wrong-password',
      message: 'Wrong password',
    ));

    // -----------------------------------------------------------------------
    // Act – pump the LoginScreen and perform the login attempt
    // -----------------------------------------------------------------------
    await pumpApp(tester, const LoginScreen(), auth: auth);

    // fill the e‑mail field with a registered address
    await tester.enterText(
        find.byKey(const Key('login_email')), testStudent.email);
    // fill the password field with an incorrect password
    await tester.enterText(
        find.byKey(const Key('login_password')), 'incorrectPassword');

    // tap the login button
    await tester.tap(find.byKey(const Key('login_button')));
    await tester.pumpAndSettle();

    // -----------------------------------------------------------------------
    // Assert – an error message is shown and we are still on the Login screen
    // -----------------------------------------------------------------------
    // The app shows the FirebaseAuthException message in a SnackBar or dialog.
    expect(find.text('Wrong password'), findsOneWidget);

    // The login button (and thus the whole Login screen) must still be present.
    expect(find.byKey(const Key('login_button')), findsOneWidget);
  });
}
