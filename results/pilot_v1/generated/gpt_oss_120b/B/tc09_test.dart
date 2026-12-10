import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC09 – When the Register link is tapped, the app navigates to the Register screen '
    'showing "Register your account".',
    (WidgetTester tester) async {
      // Arrange: show the Login screen (user is logged out, no need to seed data)
      await pumpApp(tester, const LoginScreen());

      // Act: tap the "Register" link
      final registerLinkFinder = find.text('Register');
      expect(registerLinkFinder, findsOneWidget,
          reason: 'The Register link should be present on the Login screen');
      await tester.tap(registerLinkFinder);
      await tester.pumpAndSettle(); // wait for navigation animation & async work

      // Assert: the Register screen is displayed with the expected title
      final registerTitleFinder = find.text('Register your account');
      expect(registerTitleFinder, findsOneWidget,
          reason:
              'After tapping Register, the Register screen should appear with the title "Register your account".');
    },
  );
}
