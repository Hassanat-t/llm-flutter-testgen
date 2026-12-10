import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC11 – Register screen shows required errors when all fields are empty',
    (WidgetTester tester) async {
      // Arrange: pump the RegisterScreen with a logged‑out user.
      await pumpApp(tester, const RegisterScreen());

      // Act: tap the Register button without filling any fields.
      final registerButton = find.byKey(const Key('register_button'));
      expect(registerButton, findsOneWidget);
      await tester.tap(registerButton);
      await tester.pumpAndSettle();

      // Assert: each form field should display a “required” validation error.
      const fieldKeys = [
        'register_username',
        'register_first_name',
        'register_last_name',
        'register_email',
        'register_password',
        'register_phone',
      ];

      for (final key in fieldKeys) {
        final fieldFinder = find.byKey(Key(key));
        expect(
          fieldFinder,
          findsOneWidget,
          reason: 'The field with key "$key" should be present.',
        );

        // The error text is rendered as a descendant of the TextFormField.
        final errorFinder = find.descendant(
          of: fieldFinder,
          matching: find.textContaining('required', findRichText: true),
        );

        expect(
          errorFinder,
          findsOneWidget,
          reason: 'Expected a required‑field error for "$key".',
        );
      }
    },
  );
}
