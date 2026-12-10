import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import '../../../helpers/pump_app.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';

void main() {
  testWidgets(
    'TC11 – Register screen shows required field errors when all fields are empty',
    (WidgetTester tester) async {
      // The user is logged out, so we just pump the RegisterScreen.
      await pumpApp(tester, const RegisterScreen());

      // Find the Register button and tap it.
      final registerButton = find.byKey(const Key('register_button'));
      expect(registerButton, findsOneWidget);
      await tester.tap(registerButton);
      await tester.pumpAndSettle();

      // Expected validation error messages.
      expect(find.text('Username is required'), findsOneWidget);
      expect(find.text('First Name is required'), findsOneWidget);
      expect(find.text('Last Name is required'), findsOneWidget);
      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
      expect(find.text('Phone Number is required'), findsOneWidget);
    },
  );
}
