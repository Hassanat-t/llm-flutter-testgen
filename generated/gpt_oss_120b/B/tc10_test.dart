import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/pump_app.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';

void main() {
  testWidgets(
    'TC10 – Register screen shows title and all required fields',
    (WidgetTester tester) async {
      // Arrange: render the RegisterScreen inside the test app environment.
      // No user is logged in, so we don't pass a user to pumpApp.
      await pumpApp(tester, const RegisterScreen());

      // Act & Assert: verify that the UI contains the expected title.
      expect(find.text('Register your account'), findsOneWidget);

      // Verify that each form field is present using the defined keys.
      expect(find.byKey(const Key('register_username')), findsOneWidget);
      expect(find.byKey(const Key('register_first_name')), findsOneWidget);
      expect(find.byKey(const Key('register_last_name')), findsOneWidget);
      expect(find.byKey(const Key('register_email')), findsOneWidget);
      expect(find.byKey(const Key('register_password')), findsOneWidget);
      expect(find.byKey(const Key('register_phone')), findsOneWidget);
      expect(find.byKey(const Key('register_block')), findsOneWidget);
      expect(find.byKey(const Key('register_room')), findsOneWidget);
    },
  );
}
