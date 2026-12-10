import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC09: Tapping the Register link navigates to the Register screen '
    'showing "Register your account"',
    (WidgetTester tester) async {
      // -------------------------------------------------------------
      // Arrange: show the Login screen with no authenticated user.
      // -------------------------------------------------------------
      await pumpApp(tester, const LoginScreen());

      // Sanity check: we are on the Login screen.
      expect(find.text('Login to your account'), findsOneWidget);

      // -------------------------------------------------------------
      // Act: tap the "Register" link.
      // -------------------------------------------------------------
      final registerLinkFinder = find.text('Register');
      expect(registerLinkFinder, findsOneWidget);

      await tester.tap(registerLinkFinder);
      await tester.pumpAndSettle();

      // -------------------------------------------------------------
      // Assert: the Register screen is displayed.
      // -------------------------------------------------------------
      expect(find.byType(RegisterScreen), findsOneWidget);
      expect(find.text('Register your account'), findsOneWidget);
    },
  );
}
