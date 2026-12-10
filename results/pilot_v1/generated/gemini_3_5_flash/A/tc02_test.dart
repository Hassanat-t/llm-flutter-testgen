import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC02 - Leave password empty shows validation error', (WidgetTester tester) async {
    await pumpApp(tester, const LoginScreen());

    final emailField = find.byKey(const Key('login_email'));
    final loginButton = find.byKey(const Key('login_button'));

    await tester.enterText(emailField, 'test@example.com');
    await tester.ensureVisible(loginButton);
    await tester.tap(loginButton);
    await tester.pumpAndSettle();

    expect(find.text('Password is required'), findsOneWidget);
  });
}
