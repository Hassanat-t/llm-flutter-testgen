import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC20 - Select Bowlsant2 and verify room options B2-01 to B2-30 are listed', (WidgetTester tester) async {
    await pumpApp(tester, const RegisterScreen());

    // Locate and scroll to the block dropdown
    final blockDropdown = find.byKey(const Key('register_block'));
    await tester.ensureVisible(blockDropdown);
    await tester.tap(blockDropdown);
    await tester.pumpAndSettle();

    // Select Bowlsant2 from block options
    final bowlsant2Option = find.text('Bowlsant2').last;
    await tester.tap(bowlsant2Option);
    await tester.pumpAndSettle();

    // Open the room dropdown
    final roomDropdown = find.byKey(const Key('register_room'));
    await tester.ensureVisible(roomDropdown);
    await tester.tap(roomDropdown);
    await tester.pumpAndSettle();

    // Verify first room B2-01 is present
    expect(find.text('B2-01'), findsWidgets);

    // Scroll to the end of the dropdown menu to verify B2-30 is present
    final lastRoom = find.text('B2-30');
    await tester.scrollUntilVisible(
      lastRoom,
      100.0,
      scrollable: find.byType(Scrollable).last,
    );
    expect(lastRoom, findsWidgets);
  });
}
