import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC10 – Register screen shows title and all required fields',
    (WidgetTester tester) async {
      // Open the Register screen while no user is logged in.
      await pumpApp(tester, const RegisterScreen());

      // Let any pending animations settle.
      await tester.pumpAndSettle();

      // Verify the title.
      expect(find.text('Register your account'), findsOneWidget);

      // Verify each input field by its key.
      expect(find.byKey(const Key('register_username')), findsOneWidget);
      expect(find.byKey(const Key('register_first_name')), findsOneWidget);
      expect(find.byKey(const Key('register_last_name')), findsOneWidget);
      expect(find.byKey(const Key('register_email')), findsOneWidget);
      expect(find.byKey(const Key('register_password')), findsOneWidget);
      expect(find.byKey(const Key('register_phone')), findsOneWidget);

      // Verify the block and room dropdown selectors.
      expect(find.byKey(const Key('register_block')), findsOneWidget);
      expect(find.byKey(const Key('register_room')), findsOneWidget);
    },
  );
}
