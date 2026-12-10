import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';
import '../../../helpers/pump_app.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';

void main() {
  testWidgets(
    'TC06 – login when Firestore user document is missing shows error and stays on Login screen',
    (WidgetTester tester) async {
      // ----------------------------------------------------------------------
      // Arrange – create a fake Firestore (empty) and a mock Auth that can
      // sign‑in successfully. No user document is seeded in Firestore.
      // ----------------------------------------------------------------------
      final fakeFirestore = FakeFirebaseFirestore();

      // Mock user that will be returned by signInWithEmailAndPassword.
      const mockUid = 'uid-missing-user';
      final mockUser = MockUser(
        uid: mockUid,
        email: 'missing@example.com',
      );
      final mockAuth = MockFirebaseAuth(mockUser: mockUser);

      // Pump the LoginScreen with the faked services.
      await pumpApp(
        tester,
        const LoginScreen(),
        auth: mockAuth,
        firestore: fakeFirestore,
      );

      // ----------------------------------------------------------------------
      // Act – fill the form and tap the login button.
      // ----------------------------------------------------------------------
      const testEmail = 'missing@example.com';
      const testPassword = 'somePassword123';

      await tester.enterText(find.byKey(const Key('login_email')), testEmail);
      await tester.enterText(find.byKey(const Key('login_password')), testPassword);

      // Ensure the button is visible (it already is, but keep the pattern).
      await tester.ensureVisible(find.byKey(const Key('login_button')));
      await tester.tap(find.byKey(const Key('login_button')));

      // Wait for all async work (sign‑in, Firestore lookup, SnackBar) to finish.
      await tester.pumpAndSettle();

      // ----------------------------------------------------------------------
      // Assert – the expected SnackBar is shown and we are still on the Login screen.
      // ----------------------------------------------------------------------
      expect(
        find.text('User record not found in Firestore'),
        findsOneWidget,
        reason: 'A SnackBar with the error message should be displayed.',
      );

      // The login button should still be present, meaning we never navigated away.
      expect(
        find.byKey(const Key('login_button')),
        findsOneWidget,
        reason: 'The user should stay on the Login screen after the error.',
      );
    },
  );
}
