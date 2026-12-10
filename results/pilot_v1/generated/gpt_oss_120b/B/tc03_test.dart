import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:mocktail/mocktail.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';
import '../../../helpers/pump_app.dart';

/// Mock implementation of [FirebaseAuth] used to verify that no sign‑in
/// request is made when the email field is left empty.
class MockFirebaseAuth extends Mock implements FirebaseAuth {}

/// A minimal fake [UserCredential] required by mocktail when registering
/// fallback values.
class _FakeUserCredential extends Fake implements UserCredential {}

void main() {
  setUpAll(() {
    // Register a fallback for the type used in the mock verification.
    registerFallbackValue(_FakeUserCredential());
  });

  testWidgets(
    'TC03 – Login with empty email shows validation error and does not attempt sign‑in',
    (WidgetTester tester) async {
      // ----------------------------------------------------------------------
      // Arrange
      // ----------------------------------------------------------------------
      final mockAuth = MockFirebaseAuth();

      // Pump the LoginScreen wrapped with the test helpers.
      // The helper injects a fake Firebase environment; we replace the auth
      // with our mock to be able to verify method calls.
      await pumpApp(tester, const LoginScreen(), auth: mockAuth);

      // ----------------------------------------------------------------------
      // Act
      // ----------------------------------------------------------------------
      // Enter a password (email field stays empty).
      await tester.enterText(
        find.byKey(const Key('login_password')),
        'somePassword123',
      );

      // Tap the login button.
      await tester.tap(find.byKey(const Key('login_button')));
      await tester.pumpAndSettle();

      // ----------------------------------------------------------------------
      // Assert
      // ----------------------------------------------------------------------
      // 1️⃣ The form validator should display the email‑required error.
      expect(find.text('Email is required'), findsOneWidget);

      // 2️⃣ No call to FirebaseAuth.signInWithEmailAndPassword should have been made.
      verifyNever(() => mockAuth.signInWithEmailAndPassword(
            email: any(named: 'email'),
            password: any(named: 'password'),
          ));
    },
  );
}
