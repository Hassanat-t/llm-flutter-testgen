import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../../helpers/pump_app.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';

void main() {
  testWidgets(
    'TC11 - Register screen shows required field errors when all fields are empty',
    (WidgetTester tester) async {
      // Arrange: render the RegisterScreen with no logged‑in user.
      await pumpApp(tester, const RegisterScreen());

      // Act: tap the Register button without entering any data.
      await tester.tap(find.byKey(const Key('register_button')));
      // Allow the validation logic and any UI updates to complete.
      await tester.pumpAndSettle();

      // Assert: each required validator message is displayed.
      expect(find.text('Username is required'), findsOneWidget);
      expect(find.text('First Name is required'), findsOneWidget);
      expect(find.text('Last Name is required'), findsOneWidget);
      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
      expect(find.text('Phone Number is required'), findsOneWidget);
    },
  );
}
