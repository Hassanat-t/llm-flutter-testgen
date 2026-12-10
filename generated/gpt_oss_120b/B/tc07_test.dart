import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import '../../../helpers/pump_app.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';

void main() {
  testWidgets(
    'TC07 – Login screen shows title, email & password fields, and login button',
    (WidgetTester tester) async {
      // Render the LoginScreen inside the test harness.
      await pumpApp(tester, const LoginScreen());

      // 1️⃣ Title
      expect(find.text('Login to your account'), findsOneWidget);

      // 2️⃣ Email field (identified by its key)
      expect(find.byKey(const Key('login_email')), findsOneWidget);

      // 3️⃣ Password field (identified by its key)
      expect(find.byKey(const Key('login_password')), findsOneWidget);

      // 4️⃣ Login button (identified by its key)
      expect(find.byKey(const Key('login_button')), findsOneWidget);
    },
  );
}
