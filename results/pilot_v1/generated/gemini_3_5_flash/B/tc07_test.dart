import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC07 - Login screen displays title, email, password fields and login button', (WidgetTester tester) async {
    // Open the Login screen with user logged out
    await pumpApp(tester, const LoginScreen());

    // Verify title "Login to your account" is shown
    expect(find.text('Login to your account'), findsOneWidget);

    // Verify Email and Password fields are shown
    expect(find.byKey(const Key('login_email')), findsOneWidget);
    expect(find.byKey(const Key('login_password')), findsOneWidget);

    // Verify Login button is shown
    expect(find.byKey(const Key('login_button')), findsOneWidget);
  });
}
