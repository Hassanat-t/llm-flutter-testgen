import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC02 – Login screen shows "Passwordid required" when password is empty',
    (WidgetTester tester) async {
      // Arrange: pump the LoginScreen inside the test app environment.
      await pumpApp(tester, const LoginScreen());

      // Act: fill a valid email, leave password empty and tap the login button.
      await tester.enterText(
        find.byKey(const Key('login_email')),
        'student@example.com',
      );

      // Ensure the login button is visible (it already is, but keep pattern).
      await tester.ensureVisible(find.byKey(const Key('login_button')));
      await tester.tap(find.byKey(const Key('login_button')));

      // Wait for any async validation / UI updates.
      await tester.pumpAndSettle();

      // Assert: the password validator error text is displayed.
      expect(find.text('Passwordid required'), findsOneWidget);
    },
  );
}
