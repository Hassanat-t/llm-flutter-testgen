import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC10 - Open Register screen and verify title and input fields', (WidgetTester tester) async {
    await pumpApp(tester, const RegisterScreen());
    await tester.pumpAndSettle();

    // Verify Title
    expect(find.text('Register your account'), findsOneWidget);

    // Verify Input Fields by Key
    expect(find.byKey(const Key('register_username')), findsOneWidget);
    expect(find.byKey(const Key('register_first_name')), findsOneWidget);
    expect(find.byKey(const Key('register_last_name')), findsOneWidget);
    expect(find.byKey(const Key('register_email')), findsOneWidget);
    expect(find.byKey(const Key('register_password')), findsOneWidget);
    expect(find.byKey(const Key('register_phone')), findsOneWidget);

    // Verify Block and Room Selectors
    expect(find.byKey(const Key('register_block')), findsOneWidget);
    expect(find.byKey(const Key('register_room')), findsOneWidget);
  });
}
