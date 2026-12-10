import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';
import 'package:newhms/models/user_model.dart';
import '../../../helpers/pump_app.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:mocktail/mocktail.dart';

/// A fake [UserCredential] needed for mocktail's fallback registration.
class _FakeUserCredential extends Fake implements UserCredential {}

void main() {
  setUpAll(() {
    // Register fallback values for mocktail.
    registerFallbackValue(_FakeUserCredential());
    registerFallbackValue('');
  });

  testWidgets('TC03: Email required validation prevents login attempt',
      (WidgetTester tester) async {
    // Arrange: create a mock auth instance.
    final mockAuth = MockFirebaseAuth();

    // Act: pump the LoginScreen with the mocked auth.
    await pumpApp(tester, const LoginScreen(), auth: mockAuth);

    // Leave the email field empty.
    await tester.enterText(
        find.byKey(const Key('login_email')), ''); // explicit empty for clarity

    // Fill in a password.
    await tester.enterText(
        find.byKey(const Key('login_password')), 'somePassword123');

    // Ensure the login button is visible (it usually is).
    await tester.ensureVisible(find.byKey(const Key('login_button')));

    // Tap the login button.
    await tester.tap(find.byKey(const Key('login_button')));
    await tester.pumpAndSettle();

    // Assert: the validation message is shown.
    expect(find.text('Email is required'), findsOneWidget);

    // Assert: signInWithEmailAndPassword was never called.
    verifyNever(() => mockAuth.signInWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ));
  });
}
