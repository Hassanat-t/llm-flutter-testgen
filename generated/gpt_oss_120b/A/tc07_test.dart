import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../../helpers/pump_app.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';

void main() {
  testWidgets('TC07 - Login screen shows title, email & password fields, and login button',
      (WidgetTester tester) async {
    // Arrange: show the LoginScreen with no logged‑in user.
    await pumpApp(tester, const LoginScreen(), user: null);

    // Assert: the expected UI elements are present.
    expect(find.text('Login to your account'), findsOneWidget);
    expect(find.byKey(const Key('login_email')), findsOneWidget);
    expect(find.byKey(const Key('login_password')), findsOneWidget);
    expect(find.byKey(const Key('login_button')), findsOneWidget);
  });
}
