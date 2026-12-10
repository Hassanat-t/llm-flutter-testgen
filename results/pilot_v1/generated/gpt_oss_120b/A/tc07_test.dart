// test/generated/login/TC07.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';
import 'package:newhms/models/user_model.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC07 – Login screen shows title, email & password fields, and login button',
      (WidgetTester tester) async {
    // Preconditions: user is logged out – we can still provide a dummy user for the provider.
    // The UI of the LoginScreen does not depend on the user being signed in.
    final env = await pumpApp(tester, const LoginScreen(), user: testStudent);

    // Ensure the widget tree has settled.
    await tester.pumpAndSettle();

    // Verify the title is displayed.
    expect(find.text('Login to your account'), findsOneWidget);

    // Verify the email TextField is present.
    expect(find.byKey(const Key('login_email')), findsOneWidget);

    // Verify the password TextField is present.
    expect(find.byKey(const Key('login_password')), findsOneWidget);

    // Verify the login button is present.
    expect(find.byKey(const Key('login_button')), findsOneWidget);
  });
}
