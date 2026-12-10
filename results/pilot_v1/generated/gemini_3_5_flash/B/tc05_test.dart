import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exceptions/mock_exceptions.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC05 - Entering registered email and wrong password shows error message and stays on Login screen', (WidgetTester tester) async {
    final env = await pumpApp(tester, const LoginScreen());

    whenCalling(Invocation.method(#signInWithEmailAndPassword, null))
        .on(env.auth)
        .thenThrow(
          FirebaseAuthException(
            code: 'wrong-password',
            message: 'Wrong password',
          ),
        );

    final emailFinder = find.byKey(const Key('login_email'));
    final passwordFinder = find.byKey(const Key('login_password'));
    final loginButtonFinder = find.byKey(const Key('login_button'));

    await tester.enterText(emailFinder, 'testuser@example.com');
    await tester.enterText(passwordFinder, 'wrongpassword123');

    await tester.ensureVisible(loginButtonFinder);
    await tester.tap(loginButtonFinder);
    await tester.pumpAndSettle();

    expect(find.text('Wrong password'), findsOneWidget);
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
