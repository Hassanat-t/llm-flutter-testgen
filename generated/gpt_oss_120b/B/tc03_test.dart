import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';
import '../../../helpers/pump_app.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:mock_exceptions/mock_exceptions.dart';
import 'package:firebase_auth/firebase_auth.dart';

void main() {
  testWidgets(
    'TC03: Login validation – empty email shows error and does not attempt login',
    (WidgetTester tester) async {
      // ----- Arrange ---------------------------------------------------------
      // Create a mock auth instance and track whether signInWithEmailAndPassword
      // gets called.
      final auth = MockFirebaseAuth();
      bool signInCalled = false;

      whenCalling(Invocation.method(#signInWithEmailAndPassword, null))
          .on(auth)
          .thenAnswer((_) {
        signInCalled = true;
        // Return a dummy credential (should never be reached in this test).
        return Future.value(MockUserCredential());
      });

      // Pump the LoginScreen wrapped with the test helpers.
      await pumpApp(tester, const LoginScreen(), auth: auth);

      // ----- Act -------------------------------------------------------------
      // Fill only the password field.
      await tester.enterText(
        find.byKey(const Key('login_password')),
        'somePassword',
      );

      // Tap the login button.
      await tester.tap(find.byKey(const Key('login_button')));
      await tester.pumpAndSettle();

      // ----- Assert -----------------------------------------------------------
      // The form validator should display the email‑required error.
      expect(find.text('Email is required'), findsOneWidget);

      // No attempt to sign in with Firebase should have been made.
      expect(signInCalled, isFalse);
    },
  );
}
