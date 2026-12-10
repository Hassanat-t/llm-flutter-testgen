import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import 'package:newhms/helpers/pump_app.dart';
import 'package:newhms/models/user_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:mock_exceptions/mock_exceptions.dart';

void main() {
  testWidgets(
    'TC23 – Register fails when the e‑mail is already registered',
    (WidgetTester tester) async {
      // ----------------------------------------------------------------------
      // 1️⃣  Set up a MockFirebaseAuth that throws on createUserWithEmailAndPassword
      // ----------------------------------------------------------------------
      final mockAuth = MockFirebaseAuth();

      // When the screen calls createUserWithEmailAndPassword we want to
      // simulate the “email‑already‑in‑use” error.
      whenCalling(
        Invocation.method(#createUserWithEmailAndPassword, null),
      )
          .on(mockAuth)
          .thenThrow(
        FirebaseAuthException(
          code: 'email-already-in-use',
          message: 'Email already in use',
        ),
      );

      // ----------------------------------------------------------------------
      // 2️⃣  Pump the RegisterScreen inside the test harness
      // ----------------------------------------------------------------------
      await pumpApp(
        tester,
        const RegisterScreen(),
        auth: mockAuth, // use our mocked auth instance
      );

      // ----------------------------------------------------------------------
      // 3️⃣  Fill the registration form with valid data (except the e‑mail)
      // ----------------------------------------------------------------------
      await tester.enterText(
        find.byKey(const Key('register_username')),
        'testuser',
      );
      await tester.enterText(
        find.byKey(const Key('register_first_name')),
        'Test',
      );
      await tester.enterText(
        find.byKey(const Key('register_last_name')),
        'User',
      );
      await tester.enterText(
        find.byKey(const Key('register_email')),
        'already@registered.com', // this e‑mail is “already registered”
      );
      await tester.enterText(
        find.byKey(const Key('register_password')),
        'Password123',
      );
      await tester.enterText(
        find.byKey(const Key('register_phone')),
        '1234567890',
      );

      // ----------------------------------------------------------------------
      // 4️⃣  Choose a block and a room (the dropdowns are inside a scroll view)
      // ----------------------------------------------------------------------
      // Block
      await tester.ensureVisible(find.byKey(const Key('register_block')));
      await tester.tap(find.byKey(const Key('register_block')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bowlsant1').last);
      await tester.pumpAndSettle();

      // Room – after selecting a block the room dropdown becomes visible
      await tester.ensureVisible(find.byKey(const Key('register_room')));
      await tester.tap(find.byKey(const Key('register_room')));
      await tester.pumpAndSettle();

      // The generated rooms for Bowlsant1 start with “B1-01”
      await tester.tap(find.text('B1-01').last);
      await tester.pumpAndSettle();

      // ----------------------------------------------------------------------
      // 5️⃣  Submit the form
      // ----------------------------------------------------------------------
      await tester.ensureVisible(find.byKey(const Key('register_button')));
      await tester.tap(find.byKey(const Key('register_button')));
      await tester.pumpAndSettle();

      // ----------------------------------------------------------------------
      // 6️⃣  Verify that an error SnackBar is shown and we stay on RegisterScreen
      // ----------------------------------------------------------------------
      expect(find.text('Email already in use'), findsOneWidget,
          reason: 'The SnackBar should display the FirebaseAuthException message');

      // The RegisterScreen should still be visible (e.g. the username field exists)
      expect(find.byKey(const Key('register_username')), findsOneWidget,
          reason: 'We should still be on the Register screen after a failed registration');
    },
  );
}
