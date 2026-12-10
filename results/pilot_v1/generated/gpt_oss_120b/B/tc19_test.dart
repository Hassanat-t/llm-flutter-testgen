import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC19 – Register screen shows 33 rooms (B1-01 … B1-33) after selecting block Bowlsant1',
    (WidgetTester tester) async {
      // -------------------------------------------------
      // 1. Render the RegisterScreen with no logged‑in user.
      // -------------------------------------------------
      await pumpApp(tester, const RegisterScreen());

      // -------------------------------------------------
      // 2. Open the block selector and choose "Bowlsant1".
      // -------------------------------------------------
      final blockDropdown = find.byKey(const Key('register_block'));
      await tester.ensureVisible(blockDropdown);
      await tester.tap(blockDropdown);
      await tester.pumpAndSettle();

      // The dropdown items are simple Text widgets.
      final bowlsant1Item = find.text('Bowlsant1').last;
      await tester.tap(bowlsant1Item);
      await tester.pumpAndSettle();

      // -------------------------------------------------
      // 3. Open the room selector.
      // -------------------------------------------------
      final roomDropdown = find.byKey(const Key('register_room'));
      await tester.ensureVisible(roomDropdown);
      await tester.tap(roomDropdown);
      await tester.pumpAndSettle();

      // -------------------------------------------------
      // 4. Verify that exactly 33 room options are displayed.
      // -------------------------------------------------
      final roomItems = find.byType(DropdownMenuItem);
      expect(roomItems, findsNWidgets(33),
          reason: 'There should be 33 room entries for Bowlsant1');

      // -------------------------------------------------
      // 5. Spot‑check the first and last room labels.
      // -------------------------------------------------
      expect(find.text('B1-01'), findsOneWidget);
      expect(find.text('B1-33'), findsOneWidget);
    },
  );
}
