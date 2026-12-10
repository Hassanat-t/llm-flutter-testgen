import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exceptions/mock_exceptions.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC05 - Entering registered email and wrong password displays error and keeps user on Login screen', (WidgetTester tester) async {
    final auth = MockFirebaseAuth();

    whenCalling(Invocation.method(#signInWithEmailAndPassword, null))
        .on(auth)
        .thenThrow(FirebaseAuthException(
          code: 'wrong-password',
          message: 'Wrong password',
        ));

    await pumpApp(
      tester,
      const LoginScreen(),
      auth: auth,
    );

    await tester.enterText(
      find.byKey(const Key('login_email')),
      'student@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('login_password')),
      'wrongpassword123',
    );

    final loginButton = find.byKey(const Key('login_button'));
    await tester.ensureVisible(loginButton);
    await tester.tap(loginButton);
    await tester.pumpAndSettle();

    // Verify error message is shown to the user (e.g., via SnackBar or text)
    final snackBarFinder = find.byType(SnackBar);
    final errorTextFinder = find.textContaining('Wrong password');
    expect(
      find.byWidgetPredicate((widget) => snackBarFinder.evaluate().isNotEmpty || errorTextFinder.evaluate().isNotEmpty),
      findsWidgets,
    );

    // Verify user remains on the Login screen
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
