import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC08 - Password text is hidden (obscured) when typed into password field', (WidgetTester tester) async {
    // Pump LoginScreen with logged-out state
    await pumpApp(tester, const LoginScreen());

    final passwordFieldFinder = find.byKey(const Key('login_password'));
    expect(passwordFieldFinder, findsOneWidget);

    // Scroll to the password field if needed and enter text
    await tester.ensureVisible(passwordFieldFinder);
    await tester.enterText(passwordFieldFinder, 'mySecretPassword123');
    await tester.pumpAndSettle();

    // Verify the inner TextField has obscureText set to true
    final textField = tester.widget<TextField>(
      find.descendant(
        of: passwordFieldFinder,
        matching: find.byType(TextField),
      ),
    );
    expect(textField.obscureText, isTrue);
  });
}
