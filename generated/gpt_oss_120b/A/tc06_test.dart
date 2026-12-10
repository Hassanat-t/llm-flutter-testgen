import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/users.dart';

void main() {
  testWidgets(
    'TC06 - Login shows error when user document is missing in Firestore',
    (WidgetTester tester) async {
      // ----------------------------------------------------------------------
      // Arrange: a mock auth that can sign‑in the test student, but an empty
      // Firestore (no document in the "users" collection).
      // ----------------------------------------------------------------------
      final mockUser = MockUser(
        uid: testStudent.uid,
        email: testStudent.email,
      );
      final auth = MockFirebaseAuth(mockUser: mockUser);
      final firestore = FakeFirebaseFirestore(); // no seeded user document

      // ----------------------------------------------------------------------
      // Act: pump the LoginScreen with the fake services.
      // ----------------------------------------------------------------------
      await pumpApp(
        tester,
        const LoginScreen(),
        auth: auth,
        firestore: firestore,
      );

      // Fill in the login form.
      await tester.enterText(
        find.byKey(const Key('login_email')),
        testStudent.email,
      );
      await tester.enterText(
        find.byKey(const Key('login_password')),
        'anyPassword',
      );

      // Submit the form.
      await tester.tap(find.byKey(const Key('login_button')));
      await tester.pumpAndSettle();

      // ----------------------------------------------------------------------
      // Assert: the expected error message is shown and we stay on the login
      // screen.
      // ----------------------------------------------------------------------
      expect(
        find.text('User record not found in Firestore'),
        findsOneWidget,
      );
      // The login button should still be present, meaning we haven't navigated
      // away from the LoginScreen.
      expect(find.byKey(const Key('login_button')), findsOneWidget);
    },
  );
}
