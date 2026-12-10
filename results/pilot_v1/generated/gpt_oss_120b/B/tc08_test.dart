// test/generated/auth/login/tc08_password_obscure_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';
import 'package:newhms/features/auth/widgets/custom_text_field.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC08 – Password field text is obscured when typing',
      (WidgetTester tester) async {
    // ------------------------------------------------------------
    // 1️⃣ Pump the LoginScreen inside the test harness.
    // ------------------------------------------------------------
    await pumpApp(tester, const LoginScreen());

    // ------------------------------------------------------------
    // 2️⃣ Locate the password field (key: login_password).
    // ------------------------------------------------------------
    final passwordFieldFinder = find.byKey(const Key('login_password'));
    expect(passwordFieldFinder, findsOneWidget,
        reason: 'The password field should be present on the login screen');

    // Ensure the widget is visible before interacting with it.
    await tester.ensureVisible(passwordFieldFinder);

    // ------------------------------------------------------------
    // 3️⃣ Type a password into the field.
    // ------------------------------------------------------------
    const testPassword = 'mySecretPassword123';
    await tester.enterText(passwordFieldFinder, testPassword);
    // Let the widget rebuild after the text entry.
    await tester.pump();

    // ------------------------------------------------------------
    // 4️⃣ Verify that the field is still set to obscure the text.
    // ------------------------------------------------------------
    // CustomTextField forwards the `obscureText` flag to an internal
    // TextField, so we can read it directly from the widget.
    final CustomTextField passwordFieldWidget =
        tester.widget<CustomTextField>(passwordFieldFinder);

    expect(passwordFieldWidget.obscureText, isTrue,
        reason:
            'The password field must hide the entered text (obscureText == true)');

    // ------------------------------------------------------------
    // 5️⃣ (Optional) Verify that the suffix icon reflects the hidden state.
    // ------------------------------------------------------------
    final suffixIconFinder = find.descendant(
        of: passwordFieldFinder, matching: find.byIcon(Icons.visibility_off));
    expect(suffixIconFinder, findsOneWidget,
        reason:
            'When the password is obscured the visibility_off icon should be shown');
  });
}
