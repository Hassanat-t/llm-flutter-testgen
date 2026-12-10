// test/generated/register/any/tc23_register_email_already_used_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import 'package:newhms/models/user_model.dart';
import '../../../helpers/pump_app.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:mock_exceptions/mock_exceptions.dart';
import 'package:firebase_auth/firebase_auth.dart';

void main() {
  testWidgets(
    'TC23 – Register with an already‑registered email shows an error and stays on Register screen',
    (WidgetTester tester) async {
      // ----------------------------------------------------------------------
      // 1️⃣  Set up fake Firestore with a user that already exists.
      // ----------------------------------------------------------------------
      final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();
      await seedUser(firestore, testStudent); // testStudent has the email we will reuse.

      // ----------------------------------------------------------------------
      // 2️⃣  Set up MockFirebaseAuth to throw on createUserWithEmailAndPassword.
      // ----------------------------------------------------------------------
      final MockFirebaseAuth auth = MockFirebaseAuth();
      whenCalling(
        Invocation.method(#createUserWithEmailAndPassword, null),
      ).on(auth).thenThrow(
        FirebaseAuthException(
          code: 'email-already-in-use',
          message: 'The email address is already in use by another account.',
        ),
      );

      // ----------------------------------------------------------------------
      // 3️⃣  Pump the RegisterScreen inside the test harness.
      // ----------------------------------------------------------------------
      final env = await pumpApp(
        tester,
        const RegisterScreen(),
        auth: auth,
        firestore: firestore,
      );

      // ----------------------------------------------------------------------
      // 4️⃣  Fill the registration form (all required fields).
      // ----------------------------------------------------------------------
      await tester.enterText(find.byKey(const Key('register_username')), 'new_user');
      await tester.enterText(find.byKey(const Key('register_first_name')), 'New');
      await tester.enterText(find.byKey(const Key('register_last_name')), 'User');
      await tester.enterText(find.byKey(const Key('register_email')), testStudent.email);
      await tester.enterText(find.byKey(const Key('register_password')), 'Password123!');
      await tester.enterText(find.byKey(const Key('register_phone')), '0123456789');
      await tester.enterText(find.byKey(const Key('register_block')), testStudent.block);
      await tester.enterText(find.byKey(const Key('register_room')), testStudent.room);

      // Ensure the button is visible (forms can be scrollable).
      final registerButtonFinder = find.byKey(const Key('register_button'));
      await tester.ensureVisible(registerButtonFinder);

      // ----------------------------------------------------------------------
      // 5️⃣  Tap the Register button.
      // ----------------------------------------------------------------------
      await tester.tap(registerButtonFinder);
      await tester.pumpAndSettle();

      // ----------------------------------------------------------------------
      // 6️⃣  Verify that an error message is shown and we stay on RegisterScreen.
      // ----------------------------------------------------------------------
      expect(find.textContaining('Registration failed'), findsOneWidget,
          reason: 'The UI should display a registration‑failed message.');
      // The Register button should still be present, meaning we have not navigated away.
      expect(registerButtonFinder, findsOneWidget);
    },
  );
}
