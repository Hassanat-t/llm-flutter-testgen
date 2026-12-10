import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC19: Select block Bowlsant1 and open room selector to verify room options B1-01 to B1-33', (WidgetTester tester) async {
    // User is logged out by default when pumpApp is called without a user argument
    await pumpApp(tester, const RegisterScreen());

    // Step 1: Select block Bowlsant1
    final blockDropdownFinder = find.byKey(const Key('register_block'));
    await tester.ensureVisible(blockDropdownFinder);
    await tester.tap(blockDropdownFinder);
    await tester.pumpAndSettle();

    final blockOption = find.text('Bowlsant1').last;
    await tester.tap(blockOption);
    await tester.pumpAndSettle();

    // Step 2: Open room selector
    final roomDropdownFinder = find.byKey(const Key('register_room'));
    await tester.ensureVisible(roomDropdownFinder);
    await tester.tap(roomDropdownFinder);
    await tester.pumpAndSettle();

    // Expected result: Room options B1-01 to B1-33 (33 rooms) are listed
    final roomDropdown = tester.widget<DropdownButton<String>>(roomDropdownFinder);
    expect(roomDropdown.items?.length, 33);
    expect(roomDropdown.items?.first.value, 'B1-01');
    expect(roomDropdown.items?.last.value, 'B1-33');

    // Verify room options are visible in the opened menu
    expect(find.text('B1-01'), findsWidgets);
  });
}
