import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC02 - Validation error shown when password field is left empty', (WidgetTester tester) async {
    await pumpApp(tester, const LoginScreen());

    // Enter a valid email
    final emailField = find.byKey(const Key('login_email'));
    await tester.enterText(emailField, 'test@example.com');

    // Tap Login button while keeping password empty
    final loginButton = find.byKey(const Key('login_button'));
    await tester.ensureVisible(loginButton);
    await tester.tap(loginButton);
    await tester.pumpAndSettle();

    // Verify validation error is displayed under the password field
    expect(find.text('Passwordid required'), findsOneWidget);
  });
}
