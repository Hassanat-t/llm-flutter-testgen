import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';
import 'package:newhms/helpers/pump_app.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:mock_exceptions/mock_exceptions.dart';

void main() {
  testWidgets('TC03 – Login: show "Email is required" when email is empty',
      (WidgetTester tester) async {
    // -----------------------------------------------------------------------
    // Arrange – create a mock auth and intercept sign‑in attempts.
    // -----------------------------------------------------------------------
    final mockAuth = MockFirebaseAuth();

    // Flag that will be set if signInWithEmailAndPassword is called.
    bool signInAttempted = false;

    // Intercept the sign‑in call. If it happens we flip the flag and return a
    // dummy credential (the test will later verify the flag stayed false).
    whenCalling(Invocation.method(#signInWithEmailAndPassword, null))
        .on(mockAuth)
        .thenAnswer((Invocation invocation) {
      signInAttempted = true;
      // Return a minimal MockUserCredential – the concrete values are irrelevant.
      return Future.value(MockUserCredential(
        mockUser: MockUser(uid: 'uid123', email: 'test@example.com'),
      ));
    });

    // -----------------------------------------------------------------------
    // Act – pump the LoginScreen and perform the UI actions.
    // -----------------------------------------------------------------------
    // pumpApp wraps the screen in MaterialApp, providers, and injects the fake
    // Firebase instances. No user is supplied because we are testing the login
    // flow from a logged‑out state.
    await pumpApp(tester, const LoginScreen(), auth: mockAuth);

    // Ensure the password field receives input.
    const passwordKey = Key('login_password');
    await tester.enterText(find.byKey(passwordKey), 'somePassword');

    // The email field is intentionally left empty (default state).

    // Tap the login button.
    const loginButtonKey = Key('login_button');
    await tester.tap(find.byKey(loginButtonKey));
    // Wait for any async work (validation, SnackBar, etc.) to settle.
    await tester.pumpAndSettle();

    // -----------------------------------------------------------------------
    // Assert – validation message is shown and no sign‑in was attempted.
    // -----------------------------------------------------------------------
    // The UI should display the required‑field error.
    expect(find.text('Email is required'), findsOneWidget);

    // Verify that the mock auth's sign‑in method was never called.
    expect(signInAttempted, isFalse,
        reason: 'Login should not attempt Firebase sign‑in when email is empty');
  });
}
