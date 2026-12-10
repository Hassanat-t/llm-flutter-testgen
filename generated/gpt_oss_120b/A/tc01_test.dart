import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import '../../../helpers/pump_app.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';

void main() {
  testWidgets(
    'TC01 – Login screen shows validation errors when Email and Password are empty',
    (WidgetTester tester) async {
      // Arrange: render the LoginScreen with a fake environment.
      // No user is logged in, so we don't pass a user to pumpApp.
      await pumpApp(tester, const LoginScreen());

      // Act: tap the login button without entering any data.
      await tester.tap(find.byKey(const Key('login_button')));
      // Wait for any async validation / UI updates.
      await tester.pumpAndSettle();

      // Assert: the expected validation messages are displayed.
      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
    },
  );
}
