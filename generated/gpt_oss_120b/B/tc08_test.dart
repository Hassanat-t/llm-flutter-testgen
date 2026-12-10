// test/generated/auth/login/tc08_obscure_password_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC08 – Password field is obscured after typing',
      (WidgetTester tester) async {
    // ------------------------------------------------------------
    // 1. Build the LoginScreen inside the test harness.
    // ------------------------------------------------------------
    // No user is needed – the test case assumes the user is logged out.
    await pumpApp(tester, const LoginScreen());

    // ------------------------------------------------------------
    // 2. Locate the password field by its key.
    // ------------------------------------------------------------
    final passwordFieldFinder = find.byKey(const Key('login_password'));
    expect(passwordFieldFinder, findsOneWidget,
        reason: 'The password field should be present on the screen');

    // ------------------------------------------------------------
    // 3. Type a password into the field.
    // ------------------------------------------------------------
    const testPassword = 'mySecret123';
    await tester.enterText(passwordFieldFinder, testPassword);
    // Let the widget tree settle after the text entry.
    await tester.pumpAndSettle();

    // ------------------------------------------------------------
    // 4. Verify that the underlying TextFormField is still
    //    configured to obscure its text.
    // ------------------------------------------------------------
    // CustomTextField builds a TextFormField internally; we locate that
    // descendant and inspect its `obscureText` property.
    final textFormFieldFinder = find.descendant(
      of: passwordFieldFinder,
      matching: find.byType(TextFormField),
    );

    expect(textFormFieldFinder, findsOneWidget,
        reason: 'CustomTextField should contain a TextFormField');

    final TextFormField textFormField =
        tester.widget<TextFormField>(textFormFieldFinder);

    expect(textFormField.obscureText, isTrue,
        reason:
            'Password text must remain hidden (obscureText == true) after typing');
  });
}
