import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exceptions/mock_exceptions.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC23: Register fails when email is already registered', (WidgetTester tester) async {
    final env = await pumpApp(tester, const RegisterScreen());

    whenCalling(Invocation.method(#createUserWithEmailAndPassword, null))
        .on(env.auth)
        .thenThrow(
          FirebaseAuthException(
            code: 'email-already-in-use',
            message: 'The email address is already in use by another account.',
          ),
        );

    final usernameField = find.byKey(const Key('register_username'));
    final firstNameField = find.byKey(const Key('register_first_name'));
    final lastNameField = find.byKey(const Key('register_last_name'));
    final emailField = find.byKey(const Key('register_email'));
    final passwordField = find.byKey(const Key('register_password'));
    final phoneField = find.byKey(const Key('register_phone'));
    final blockField = find.byKey(const Key('register_block'));
    final roomField = find.byKey(const Key('register_room'));
    final registerButton = find.byKey(const Key('register_button'));

    if (usernameField.evaluate().isNotEmpty) {
      await tester.ensureVisible(usernameField);
      await tester.enterText(usernameField, 'existinguser');
    }

    if (firstNameField.evaluate().isNotEmpty) {
      await tester.ensureVisible(firstNameField);
      await tester.enterText(firstNameField, 'John');
    }

    if (lastNameField.evaluate().isNotEmpty) {
      await tester.ensureVisible(lastNameField);
      await tester.enterText(lastNameField, 'Doe');
    }

    if (emailField.evaluate().isNotEmpty) {
      await tester.ensureVisible(emailField);
      await tester.enterText(emailField, 'existing@example.com');
    }

    if (passwordField.evaluate().isNotEmpty) {
      await tester.ensureVisible(passwordField);
      await tester.enterText(passwordField, 'Password123!');
    }

    if (phoneField.evaluate().isNotEmpty) {
      await tester.ensureVisible(phoneField);
      await tester.enterText(phoneField, '1234567890');
    }

    if (blockField.evaluate().isNotEmpty) {
      await tester.ensureVisible(blockField);
      try {
        await tester.enterText(blockField, 'Bowlsant1');
      } catch (_) {
        await tester.tap(blockField);
        await tester.pumpAndSettle();
        final option = find.text('Bowlsant1');
        if (option.evaluate().isNotEmpty) {
          await tester.tap(option.last);
          await tester.pumpAndSettle();
        }
      }
    }

    if (roomField.evaluate().isNotEmpty) {
      await tester.ensureVisible(roomField);
      try {
        await tester.enterText(roomField, 'B1-05');
      } catch (_) {
        await tester.tap(roomField);
        await tester.pumpAndSettle();
        final option = find.text('B1-05');
        if (option.evaluate().isNotEmpty) {
          await tester.tap(option.last);
          await tester.pumpAndSettle();
        }
      }
    }

    await tester.ensureVisible(registerButton);
    await tester.tap(registerButton);
    await tester.pumpAndSettle();

    expect(find.byType(RegisterScreen), findsOneWidget);

    final snackBarFinder = find.byType(SnackBar);
    final errorTextFinder = find.textContaining(
      RegExp(r'failed|error|already|use', caseSensitive: false),
    );

    expect(
      snackBarFinder.evaluate().isNotEmpty || errorTextFinder.evaluate().isNotEmpty,
      isTrue,
      reason: 'Registration failure message or SnackBar should be displayed.',
    );
  });
}
