import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:mock_exceptions/mock_exceptions.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';

import '../../../helpers/pump_app.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';

void main() {
  testWidgets('TC23 – Register with an already‑registered email shows error',
      (WidgetTester tester) async {
    // -----------------------------------------------------------------------
    // Arrange – set up a MockFirebaseAuth that throws on createUser...
    // -----------------------------------------------------------------------
    final auth = MockFirebaseAuth();

    whenCalling(
      Invocation.method(#createUserWithEmailAndPassword, null),
    ).on(auth).thenThrow(
      FirebaseAuthException(
        code: 'email-already-in-use',
        message: 'Email already in use',
      ),
    );

    // Fake Firestore (no data needed for this test)
    final firestore = FakeFirebaseFirestore();

    // -----------------------------------------------------------------------
    // Act – pump the RegisterScreen inside the test harness
    // -----------------------------------------------------------------------
    await pumpApp(tester, const RegisterScreen(),
        auth: auth, firestore: firestore);

    // Fill the registration form
    await tester.enterText(
        find.byKey(const Key('register_username')), 'testuser');
    await tester.enterText(
        find.byKey(const Key('register_first_name')), 'Test');
    await tester.enterText(
        find.byKey(const Key('register_last_name')), 'User');
    await tester.enterText(
        find.byKey(const Key('register_email')), 'already@registered.com');
    await tester.enterText(
        find.byKey(const Key('register_password')), 'Password123');
    await tester.enterText(
        find.byKey(const Key('register_phone')), '1234567890');

    // Select a block
    await tester.tap(find.byKey(const Key('register_block')));
    await tester.pumpAndSettle(); // open the dropdown
    await tester.tap(find.text('Bowlsant1').last);
    await tester.pumpAndSettle();

    // Select a room (first option that appears after block selection)
    await tester.tap(find.byKey(const Key('register_room')));
    await tester.pumpAndSettle(); // open the dropdown
    // The generated room list for Bowlsant1 starts with B1-01
    await tester.tap(find.text('B1-01').last);
    await tester.pumpAndSettle();

    // Submit the form
    await tester.ensureVisible(find.byKey(const Key('register_button')));
    await tester.tap(find.byKey(const Key('register_button')));
    await tester.pumpAndSettle();

    // -----------------------------------------------------------------------
    // Assert – an error SnackBar is shown and we stay on the Register screen
    // -----------------------------------------------------------------------
    expect(find.text('Email already in use'), findsOneWidget,
        reason: 'The registration error message should be displayed.');
    // The Register button should still be present (i.e., we did not navigate away)
    expect(find.byKey(const Key('register_button')), findsOneWidget,
        reason: 'We should remain on the Register screen after failure.');
  });
}
