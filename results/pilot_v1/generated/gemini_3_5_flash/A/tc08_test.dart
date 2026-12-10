import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC08 - Password text is obscured when typed in Login screen', (WidgetTester tester) async {
    await pumpApp(tester, const LoginScreen());

    final passwordField = find.byKey(const Key('login_password'));
    expect(passwordField, findsOneWidget);

    await tester.enterText(passwordField, 'secretPassword123');
    await tester.pump();

    final editableText = tester.widget<EditableText>(
      find.descendant(
        of: passwordField,
        matching: find.byType(EditableText),
      ),
    );

    expect(editableText.obscureText, isTrue);
  });
}
