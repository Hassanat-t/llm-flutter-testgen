import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC01: shows validation errors when Email and Password are empty',
    (WidgetTester tester) async {
      // Arrange: render the LoginScreen with a logged‑out user.
      await pumpApp(tester, const LoginScreen());

      // Act: tap the login button without entering any text.
      await tester.tap(find.byKey(const Key('login_button')));
      // Let the UI settle after the validation runs.
      await tester.pumpAndSettle();

      // Assert: the appropriate validation messages are displayed.
      expect(find.text('Email is required'), findsOneWidget);
      // Note the typo in the source code: "Passwordid required".
      expect(find.text('Passwordid required'), findsOneWidget);
    },
  );
}
