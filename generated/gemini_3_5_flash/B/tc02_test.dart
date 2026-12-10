import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC02 - Enter valid email, leave password empty, tap login shows password validation error', (WidgetTester tester) async {
    await pumpApp(tester, const LoginScreen());

    final emailFinder = find.byKey(const Key('login_email'));
    final loginButtonFinder = find.byKey(const Key('login_button'));

    await tester.enterText(emailFinder, 'student@example.com');

    await tester.ensureVisible(loginButtonFinder);
    await tester.tap(loginButtonFinder);
    await tester.pumpAndSettle();

    expect(find.textContaining('required'), findsOneWidget);
  });
}
