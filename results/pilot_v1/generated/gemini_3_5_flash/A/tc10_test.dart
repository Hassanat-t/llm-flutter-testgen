import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC10 - Register screen displays title and all required fields', (WidgetTester tester) async {
    await pumpApp(tester, const RegisterScreen());

    expect(find.text('Register your account'), findsOneWidget);

    expect(find.byKey(const Key('register_username')), findsOneWidget);
    expect(find.byKey(const Key('register_first_name')), findsOneWidget);
    expect(find.byKey(const Key('register_last_name')), findsOneWidget);
    expect(find.byKey(const Key('register_email')), findsOneWidget);
    expect(find.byKey(const Key('register_password')), findsOneWidget);
    expect(find.byKey(const Key('register_phone')), findsOneWidget);
    expect(find.byKey(const Key('register_block')), findsOneWidget);
    expect(find.byKey(const Key('register_room')), findsOneWidget);
  });
}
