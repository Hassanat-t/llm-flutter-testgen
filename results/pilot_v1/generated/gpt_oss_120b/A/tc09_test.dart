import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC09: tapping Register link navigates to Register screen',
      (WidgetTester tester) async {
    // Arrange: show the Login screen with no signed‑in user.
    await pumpApp(tester, const LoginScreen());

    // Act: tap the Register link.
    final registerLinkFinder = find.text('Register');
    expect(registerLinkFinder, findsOneWidget,
        reason: 'Register link should be present on the Login screen');
    await tester.tap(registerLinkFinder);
    await tester.pumpAndSettle();

    // Assert: the Register screen is displayed with the expected title.
    expect(find.text('Register your account'), findsOneWidget,
        reason:
            'After tapping Register, the app should navigate to the Register screen showing "Register your account"');
  });
}
