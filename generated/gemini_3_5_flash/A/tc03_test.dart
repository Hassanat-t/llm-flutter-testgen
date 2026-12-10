import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC03 - Login with empty email shows validation error', (WidgetTester tester) async {
    await pumpApp(tester, const LoginScreen());

    await tester.enterText(find.byKey(const Key('login_password')), 'password123');

    final loginButton = find.byKey(const Key('login_button'));
    await tester.ensureVisible(loginButton);
    await tester.tap(loginButton);
    await tester.pumpAndSettle();

    expect(find.text('Email is required'), findsOneWidget);
  });
}
