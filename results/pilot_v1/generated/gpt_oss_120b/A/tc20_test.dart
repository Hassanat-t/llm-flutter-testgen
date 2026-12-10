// test/generated/register/default/register_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC20 – Register: selecting block Bowlsant2 shows rooms B2-01 … B2-30',
      (WidgetTester tester) async {
    // --------------------------------------------------------------
    // 1️⃣  Pump the Register screen – user is logged out (no user arg)
    // --------------------------------------------------------------
    await pumpApp(tester, const RegisterScreen());

    // --------------------------------------------------------------
    // 2️⃣  Open the block dropdown and pick "Bowlsant2"
    // --------------------------------------------------------------
    final blockDropdown = find.byKey(const Key('register_block'));
    await tester.ensureVisible(blockDropdown);
    await tester.tap(blockDropdown);
    await tester.pumpAndSettle();

    // the dropdown menu items are simple Text widgets
    final bowlsant2Item = find.text('Bowlsant2').last;
    await tester.tap(bowlsant2Item);
    await tester.pumpAndSettle();

    // --------------------------------------------------------------
    // 3️⃣  Open the room selector dropdown
    // --------------------------------------------------------------
    final roomDropdown = find.byKey(const Key('register_room'));
    await tester.ensureVisible(roomDropdown);
    await tester.tap(roomDropdown);
    await tester.pumpAndSettle();

    // --------------------------------------------------------------
    // 4️⃣  Verify that the 30 expected rooms are present
    // --------------------------------------------------------------
    for (int i = 1; i <= 30; i++) {
      final roomLabel = 'B2-${i.toString().padLeft(2, '0')}';
      expect(find.text(roomLabel), findsOneWidget,
          reason: 'Room $roomLabel should be listed for block Bowlsant2');
    }

    // Additionally, ensure that no extra room appears (optional sanity check)
    final allRoomFinders = find.byWidgetPredicate((widget) {
      if (widget is! Text) return false;
      final data = widget.data ?? '';
      return RegExp(r'^B2-\d{2}$').hasMatch(data);
    });
    expect(allRoomFinders, findsNWidgets(30));
  });
}
