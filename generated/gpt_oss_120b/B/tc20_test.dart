import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../../helpers/pump_app.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';

void main() {
  testWidgets(
    'TC20: Selecting Bowlsant2 shows 30 room options (B2-01 to B2-30)',
    (WidgetTester tester) async {
      // ------------------------------------------------------------
      // 1. Render the Register screen (user is logged out)
      // ------------------------------------------------------------
      await pumpApp(tester, const RegisterScreen());

      // ------------------------------------------------------------
      // 2. Open the block selector and choose "Bowlsant2"
      // ------------------------------------------------------------
      await tester.tap(find.byKey(const Key('register_block')));
      await tester.pumpAndSettle();

      // The dropdown menu now contains the block options.
      await tester.tap(find.text('Bowlsant2').last);
      await tester.pumpAndSettle();

      // ------------------------------------------------------------
      // 3. Open the room selector (it appears only after a block is chosen)
      // ------------------------------------------------------------
      await tester.tap(find.byKey(const Key('register_room')));
      await tester.pumpAndSettle();

      // ------------------------------------------------------------
      // 4. Verify that the expected 30 room options are present
      // ------------------------------------------------------------
      for (int i = 1; i <= 30; i++) {
        final roomLabel = 'B2-${i.toString().padLeft(2, '0')}';
        expect(find.text(roomLabel), findsOneWidget,
            reason: 'Room $roomLabel should be listed for Bowlsant2');
      }

      // Ensure no extra rooms are shown (e.g., B2-31 should not exist)
      expect(find.text('B2-31'), findsNothing);
    },
  );
}
