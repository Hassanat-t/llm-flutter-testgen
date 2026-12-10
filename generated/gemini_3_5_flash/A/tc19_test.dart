import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC19 - Selecting block Bowlsant1 populates room selector with B1-01 to B1-33', (WidgetTester tester) async {
    await pumpApp(tester, const RegisterScreen());
    await tester.pumpAndSettle();

    final blockDropdown = find.byKey(const Key('register_block'));
    await tester.ensureVisible(blockDropdown);
    await tester.tap(blockDropdown);
    await tester.pumpAndSettle();

    final blockOption = find.text('Bowlsant1').last;
    await tester.tap(blockOption);
    await tester.pumpAndSettle();

    final roomDropdown = find.byKey(const Key('register_room'));
    await tester.ensureVisible(roomDropdown);
    await tester.tap(roomDropdown);
    await tester.pumpAndSettle();

    for (int i = 1; i <= 33; i++) {
      final roomNumber = i.toString().padLeft(2, '0');
      final roomName = 'B1-$roomNumber';
      expect(find.text(roomName), findsWidgets);
    }
  });
}
