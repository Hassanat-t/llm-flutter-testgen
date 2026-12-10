// test/generated/login/tc06.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/helpers/pump_app.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';
import 'package:newhms/models/user_model.dart';
import 'package:mock_exceptions/mock_exceptions.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:cloud_firestore_mocks/cloud_firestore_mocks.dart';

void main() {
  testWidgets('TC06 – login shows error when Firestore user record is missing',
      (WidgetTester tester) async {
    // -----------------------------------------------------------------------
    // 1️⃣  Set‑up: a valid Auth user but **no** document in the `users` collection.
    // -----------------------------------------------------------------------
    // `authFor` is a project‑specific helper that returns a MockFirebaseAuth
    // whose `signInWithEmailAndPassword` succeeds and yields `testStudent.uid`.
    final MockFirebaseAuth auth = authFor(testStudent);

    // Fake Firestore with **no** seeded user document.
    final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();

    // -----------------------------------------------------------------------
    // 2️⃣  Pump the LoginScreen inside the test harness.
    // -----------------------------------------------------------------------
    // `pumpApp` wraps the widget in MaterialApp, ScreenUtilInit, UserProvider,
    // and injects the fake Firebase instances.
    await pumpApp(
      tester,
      const LoginScreen(),
      auth: auth,
      firestore: firestore,
    );

    // -----------------------------------------------------------------------
    // 3️⃣  Fill in the login form.
    // -----------------------------------------------------------------------
    await tester.enterText(
      find.byKey(const Key('login_email')),
      testStudent.email,
    );
    await tester.enterText(
      find.byKey(const Key('login_password')),
      testStudent.password,
    );

    // Ensure the button is visible (forms can be scrollable).
    await tester.ensureVisible(find.byKey(const Key('login_button')));

    // -----------------------------------------------------------------------
    // 4️⃣  Tap the login button and wait for async work to finish.
    // -----------------------------------------------------------------------
    await tester.tap(find.byKey(const Key('login_button')));
    await tester.pumpAndSettle();

    // -----------------------------------------------------------------------
    // 5️⃣  Verify the expected error message is shown.
    // -----------------------------------------------------------------------
    expect(
      find.text('User record not found in Firestore'),
      findsOneWidget,
      reason:
          'When the Auth user exists but no Firestore document is present, '
          'the UI should display the specific error message.',
    );

    // -----------------------------------------------------------------------
    // 6️⃣  Verify we are still on the Login screen (login button still present).
    // -----------------------------------------------------------------------
    expect(find.byKey(const Key('login_button')), findsOneWidget);
  });
}
