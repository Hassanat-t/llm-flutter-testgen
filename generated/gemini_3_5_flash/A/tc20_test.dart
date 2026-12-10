import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('Selecting Bowlsant2 block displays room options B2-01 to B2-30 in room selector', (WidgetTester tester) async {
    await pumpApp(tester, const RegisterScreen());
    await tester.pumpAndSettle();

    // Select Bowlsant2 block
    final blockDropdown = find.byKey(const Key('register_block'));
    await tester.ensureVisible(blockDropdown);
    await tester.tap(blockDropdown);
    await tester.pumpAndSettle();

    final blockOption = find.text('Bowlsant2').last;
    await tester.tap(blockOption);
    await tester.pumpAndSettle();

    // Open room selector
    final roomDropdown = find.byKey(const Key('register_room'));
    await tester.ensureVisible(roomDropdown);
    await tester.tap(roomDropdown);
    await tester.pumpAndSettle();

    // Verify room options B2-01 to B2-30 are available
    for (int i = 1; i <= 30; i++) {
      final roomCode = 'B2-${i.toString().padLeft(2, '0')}';
      expect(find.text(roomCode, skipOffstage: false), findsWidgets);
    }
  });
}
