import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/helpers/pump_app.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import 'package:newhms/models/user_model.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:cloud_firestore_mocks/cloud_firestore_mocks.dart';
import 'package:mock_exceptions/mock_exceptions.dart';
import 'package:firebase_auth/firebase_auth.dart';

void main() {
  testWidgets('TC23 – Register with already‑registered email shows error',
      (WidgetTester tester) async {
    // -----------------------------------------------------------------------
    // 1️⃣  Seed Firestore with a user that already uses the email we will try.
    // -----------------------------------------------------------------------
    final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();
    await seedUser(firestore, testStudent); // testStudent.email is already taken.

    // -----------------------------------------------------------------------
    // 2️⃣  Mock FirebaseAuth to throw the expected exception on sign‑up.
    // -----------------------------------------------------------------------
    final MockFirebaseAuth mockAuth = MockFirebaseAuth();
    whenCalling(Invocation.method(#createUserWithEmailAndPassword, null))
        .on(mockAuth)
        .thenThrow(FirebaseAuthException(
          code: 'email-already-in-use',
          message: 'The email address is already in use by another account.',
        ));

    // -----------------------------------------------------------------------
    // 3️⃣  Pump the Register screen.
    // -----------------------------------------------------------------------
    await pumpApp(
      tester,
      const RegisterScreen(),
      auth: mockAuth,
      firestore: firestore,
    );

    // -----------------------------------------------------------------------
    // 4️⃣  Fill the registration form with the already‑registered email.
    // -----------------------------------------------------------------------
    await tester.enterText(
        find.byKey(const Key('register_username')), 'newuser123');
    await tester.enterText(
        find.byKey(const Key('register_first_name')), 'New');
    await tester.enterText(
        find.byKey(const Key('register_last_name')), 'User');
    await tester.enterText(
        find.byKey(const Key('register_email')), testStudent.email);
    await tester.enterText(
        find.byKey(const Key('register_password')), 'Password!123');
    await tester.enterText(
        find.byKey(const Key('register_phone')), '0123456789');

    // Block dropdown – tap and pick the first option.
    await tester.ensureVisible(find.byKey(const Key('register_block')));
    await tester.tap(find.byKey(const Key('register_block')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bowlsant1').first);
    await tester.pumpAndSettle();

    // Room dropdown – tap and pick the first option.
    await tester.ensureVisible(find.byKey(const Key('register_room')));
    await tester.tap(find.byKey(const Key('register_room')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('B1-05').first);
    await tester.pumpAndSettle();

    // -----------------------------------------------------------------------
    // 5️⃣  Submit the form.
    // -----------------------------------------------------------------------
    await tester.ensureVisible(find.byKey(const Key('register_button')));
    await tester.tap(find.byKey(const Key('register_button')));
    await tester.pumpAndSettle();

    // -----------------------------------------------------------------------
    // 6️⃣  Verify that an error message is shown and we stay on Register.
    // -----------------------------------------------------------------------
    expect(
      find.textContaining('Registration failed', findRichText: true),
      findsOneWidget,
      reason: 'The UI should display a registration failure message.',
    );

    // The Register button should still be present, meaning we have not navigated away.
    expect(find.byKey(const Key('register_button')), findsOneWidget);
  });
}
