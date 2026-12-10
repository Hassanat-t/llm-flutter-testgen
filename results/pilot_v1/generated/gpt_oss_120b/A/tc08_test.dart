import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../../helpers/pump_app.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';

void main() {
  testWidgets('TC08: Password field is obscured', (WidgetTester tester) async {
    // Preconditions: user is logged out (no user provided)
    await pumpApp(tester, const LoginScreen(), user: null);
    await tester.pumpAndSettle();

    // Find the password TextFormField by its key
    final passwordFinder = find.byKey(const Key('login_password'));
    expect(passwordFinder, findsOneWidget);

    // Verify that the field hides the entered text
    final passwordField = tester.widget<TextFormField>(passwordFinder);
    expect(passwordField.obscureText, isTrue);
  });
}
