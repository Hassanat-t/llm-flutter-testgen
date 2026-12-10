import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC20 – Selecting Bowlsant2 shows 30 room options (B2-01 … B2-30)',
      (WidgetTester tester) async {
    // ------------------------------------------------------------
    // 1. Render the RegisterScreen (user is logged out)
    // ------------------------------------------------------------
    await pumpApp(tester, const RegisterScreen());

    // ------------------------------------------------------------
    // 2. Open the block selector and choose "Bowlsant2"
    // ------------------------------------------------------------
    final blockDropdown = find.byKey(const Key('register_block'));
    expect(blockDropdown, findsOneWidget);

    await tester.ensureVisible(blockDropdown);
    await tester.tap(blockDropdown);
    await tester.pumpAndSettle(); // dropdown menu appears

    // tap the "Bowlsant2" entry
    await tester.tap(find.text('Bowlsant2').last);
    await tester.pumpAndSettle(); // UI updates with selected block

    // ------------------------------------------------------------
    // 3. Open the room selector (now visible because a block is chosen)
    // ------------------------------------------------------------
    final roomDropdown = find.byKey(const Key('register_room'));
    expect(roomDropdown, findsOneWidget);

    await tester.ensureVisible(roomDropdown);
    await tester.tap(roomDropdown);
    await tester.pumpAndSettle(); // room dropdown menu appears

    // ------------------------------------------------------------
    // 4. Verify that exactly 30 room options B2-01 … B2-30 are present
    // ------------------------------------------------------------
    // Check each expected label exists
    for (int i = 1; i <= 30; i++) {
      final label = 'B2-${i.toString().padLeft(2, '0')}';
      expect(find.text(label), findsOneWidget,
          reason: 'Room option $label should be present');
    }

    // Additionally ensure there are exactly 30 DropdownMenuItem widgets for this block
    final roomItemFinder = find.byWidgetPredicate((widget) {
      if (widget is DropdownMenuItem<String>) {
        final value = widget.value;
        return value != null && value.startsWith('B2-');
      }
      return false;
    });

    expect(roomItemFinder, findsNWidgets(30));
  });
}
