import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC08 – Password field text is hidden (obscured) on the Login screen',
      (WidgetTester tester) async {
    // Arrange: show the LoginScreen with no logged‑in user.
    // The `user` argument can be null because the precondition is “logged out”.
    await pumpApp(tester, const LoginScreen(), user: null);

    // Act: locate the password field, make sure it is visible and type a password.
    final passwordFieldFinder = find.byKey(const Key('login_password'));
    expect(passwordFieldFinder, findsOneWidget,
        reason: 'Password field should be present on the Login screen');

    await tester.ensureVisible(passwordFieldFinder);
    await tester.enterText(passwordFieldFinder, 'Secret123');
    // Let the UI rebuild after the text entry.
    await tester.pumpAndSettle();

    // Assert: the TextFormField (or TextField) used for the password must have
    // obscureText set to true, meaning the text is hidden.
    final widget = tester.widget<TextFormField>(passwordFieldFinder);
    expect(widget.obscureText, isTrue,
        reason: 'Password field must obscure entered text');
  });
}
