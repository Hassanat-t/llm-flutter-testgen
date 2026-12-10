import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:cloud_firestore_mocks/cloud_firestore_mocks.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';
import 'package:newhms/models/user_model.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC06 – login with auth account but missing Firestore user record',
      (WidgetTester tester) async {
    // -----------------------------------------------------------------------
    // Arrange – create a mock Firebase Auth user (account exists) but do NOT
    // seed a corresponding document in Firestore.
    // -----------------------------------------------------------------------
    const testUid = 'uid_missing_firestore';
    const testEmail = 'missing@firestore.com';

    final mockUser = MockUser(uid: testUid, email: testEmail);
    final mockAuth = MockFirebaseAuth(mockUser: mockUser);
    final fakeFirestore = MockFirestoreInstance(); // empty – no user doc

    // Pump the LoginScreen with the mocked services.
    await pumpApp(
      tester,
      const LoginScreen(),
      auth: mockAuth,
      firestore: fakeFirestore,
    );

    // -----------------------------------------------------------------------
    // Act – fill in the login form and tap the login button.
    // -----------------------------------------------------------------------
    await tester.enterText(
      find.byKey(const Key('login_email')),
      testEmail,
    );
    await tester.enterText(
      find.byKey(const Key('login_password')),
      'anyPassword',
    );

    // Ensure the button is visible (it already is, but keep the pattern).
    await tester.ensureVisible(find.byKey(const Key('login_button')));
    await tester.tap(find.byKey(const Key('login_button')));

    // Wait for all async work (sign‑in, Firestore lookup, SnackBar) to finish.
    await tester.pumpAndSettle();

    // -----------------------------------------------------------------------
    // Assert – the SnackBar with the expected message is shown and we stay
    // on the Login screen (login button still present).
    // -----------------------------------------------------------------------
    expect(
      find.text('User record not found in Firestore'),
      findsOneWidget,
      reason: 'The error message should be displayed when the Firestore document is missing.',
    );

    // The login button should still be in the widget tree, meaning navigation
    // did not occur.
    expect(
      find.byKey(const Key('login_button')),
      findsOneWidget,
      reason: 'The user should remain on the Login screen after the error.',
    );
  });
}
