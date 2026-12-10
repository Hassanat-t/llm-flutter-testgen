import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exceptions/mock_exceptions.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC23: Registration fails when email is already registered',
      (WidgetTester tester) async {
    final env = await pumpApp(tester, const RegisterScreen());

    whenCalling(Invocation.method(#createUserWithEmailAndPassword, null))
        .on(env.auth)
        .thenThrow(
      FirebaseAuthException(
        code: 'email-already-in-use',
        message: 'Registration failed',
      ),
    );

    await tester.enterText(
      find.byKey(const Key('register_username')),
      'existinguser',
    );
    await tester.enterText(
      find.byKey(const Key('register_first_name')),
      'John',
    );
    await tester.enterText(
      find.byKey(const Key('register_last_name')),
      'Doe',
    );
    await tester.enterText(
      find.byKey(const Key('register_email')),
      'existing@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('register_password')),
      'password123',
    );
    await tester.enterText(
      find.byKey(const Key('register_phone')),
      '1234567890',
    );

    final blockDropdown = find.byKey(const Key('register_block'));
    await tester.ensureVisible(blockDropdown);
    await tester.tap(blockDropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bowlsant1').last);
    await tester.pumpAndSettle();

    final roomDropdown = find.byKey(const Key('register_room'));
    await tester.ensureVisible(roomDropdown);
    await tester.tap(roomDropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('B1-01').last);
    await tester.pumpAndSettle();

    final registerButton = find.byKey(const Key('register_button'));
    await tester.ensureVisible(registerButton);
    await tester.tap(registerButton);
    await tester.pumpAndSettle();

    expect(find.text('Registration failed'), findsOneWidget);
    expect(find.byType(RegisterScreen), findsOneWidget);
  });
}
