import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

import '../../../helpers/pump_app.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';

void main() {
  testWidgets(
    'TC09 – From Login screen, tapping the Register link navigates to the Register screen '
    'showing "Register your account"',
    (WidgetTester tester) async {
      // Arrange: show the Login screen with no logged‑in user.
      await pumpApp(tester, const LoginScreen());

      // Act: tap the Register link (assumed to be a Text widget with the label "Register").
      final registerLinkFinder = find.text('Register');
      expect(registerLinkFinder, findsOneWidget,
          reason: 'Register link should be present on the Login screen');

      await tester.tap(registerLinkFinder);
      await tester.pumpAndSettle();

      // Assert: the Register screen is displayed and contains the expected heading.
      expect(find.text('Register your account'), findsOneWidget,
          reason:
              'After tapping Register, the app should navigate to the Register screen '
              'showing the heading "Register your account".');
    },
  );
}
