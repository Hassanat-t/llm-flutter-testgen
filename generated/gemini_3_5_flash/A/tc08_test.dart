import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('Password text in Login screen is obscured when typed', (WidgetTester tester) async {
    await pumpApp(tester, const LoginScreen());

    final passwordFieldFinder = find.byKey(const Key('login_password'));
    expect(passwordFieldFinder, findsOneWidget);

    await tester.enterText(passwordFieldFinder, 'secretPassword123');
    await tester.pumpAndSettle();

    final editableText = tester.widget<EditableText>(
      find.descendant(
        of: passwordFieldFinder,
        matching: find.byType(EditableText),
      ),
    );

    expect(editableText.obscureText, isTrue);
  });
}
