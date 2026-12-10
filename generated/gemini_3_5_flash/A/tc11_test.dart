import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC11 - Leave all fields empty and tap Register shows required field errors', (WidgetTester tester) async {
    await pumpApp(tester, const RegisterScreen());

    final registerButton = find.byKey(const Key('register_button'));
    expect(registerButton, findsOneWidget);

    await tester.ensureVisible(registerButton);
    await tester.tap(registerButton);
    await tester.pumpAndSettle();

    // Verify validation error messages are displayed for required fields
    expect(
      find.text(RegExp(r'required|please enter|cannot be empty|enter', caseSensitive: false)),
      findsWidgets,
    );
  });
}
