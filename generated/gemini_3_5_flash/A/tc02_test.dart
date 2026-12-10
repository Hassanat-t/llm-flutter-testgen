import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC02 - Leave password empty shows validation error', (WidgetTester tester) async {
    await pumpApp(tester, const LoginScreen());

    await tester.enterText(find.byKey(const Key('login_email')), 'user@example.com');

    final loginButton = find.byKey(const Key('login_button'));
    await tester.ensureVisible(loginButton);
    await tester.tap(loginButton);
    await tester.pumpAndSettle();

    expect(find.text('Password is required'), findsOneWidget);
  });
}
