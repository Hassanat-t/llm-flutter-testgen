import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC11 – Register screen shows required errors when all fields are left empty',
    (WidgetTester tester) async {
      // Preconditions: user is logged out, so we just pump the Register screen.
      await pumpApp(tester, const RegisterScreen());

      // Find the Register button and make sure it is visible.
      final registerButton = find.byKey(const Key('register_button'));
      await tester.ensureVisible(registerButton);

      // Tap the Register button without entering any data.
      await tester.tap(registerButton);
      await tester.pumpAndSettle();

      // Expected: each required field shows its validation error.
      expect(find.text('Username is required'), findsOneWidget);
      expect(find.text('First name is required'), findsOneWidget);
      expect(find.text('Last name is required'), findsOneWidget);
      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
      expect(find.text('Phone number is required'), findsOneWidget);
    },
  );
}
