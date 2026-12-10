import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import '../../../helpers/pump_app.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';

void main() {
  testWidgets(
    'TC07 – Login screen shows title, email & password fields and login button',
    (WidgetTester tester) async {
      // Arrange: render the LoginScreen with the test harness.
      await pumpApp(tester, const LoginScreen());

      // Act: let any pending animations settle.
      await tester.pumpAndSettle();

      // Assert: UI elements required by the test case are present.
      expect(find.text('Login to your account'), findsOneWidget);
      expect(find.byKey(const Key('login_email')), findsOneWidget);
      expect(find.byKey(const Key('login_password')), findsOneWidget);
      expect(find.byKey(const Key('login_button')), findsOneWidget);
    },
  );
}
