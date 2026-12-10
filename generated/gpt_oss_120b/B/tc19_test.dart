/// test/generated/auth/register/TC19_test.dart
///
/// TC19 – Register screen – selecting block *Bowlsant1* must list rooms
/// B1‑01 … B1‑33 (33 rooms) in the room dropdown.
///
/// The test uses the project's `pumpApp` helper which wraps the widget in a
/// MaterialApp, provides a fake Firebase environment and a `UserProvider`.
/// No real Firebase connection is used.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC19 – when Bowlsant1 is selected, room dropdown shows B1-01 to B1-33',
    (WidgetTester tester) async {
      // ----------------------------------------------------------------------
      // 1️⃣ Pump the RegisterScreen – user is logged out, so we don't pass a
      //    user to pumpApp.
      // ----------------------------------------------------------------------
      await pumpApp(tester, const RegisterScreen());

      // ----------------------------------------------------------------------
      // 2️⃣ Open the block selector and choose "Bowlsant1".
      // ----------------------------------------------------------------------
      final blockDropdownFinder = find.byKey(const Key('register_block'));
      expect(blockDropdownFinder, findsOneWidget);

      await tester.tap(blockDropdownFinder);
      await tester.pumpAndSettle(); // show the dropdown menu

      // select the desired block
      await tester.tap(find.text('Bowlsant1').last);
      await tester.pumpAndSettle();

      // ----------------------------------------------------------------------
      // 3️⃣ Open the room selector.
      // ----------------------------------------------------------------------
      final roomDropdownFinder = find.byKey(const Key('register_room'));
      expect(roomDropdownFinder, findsOneWidget);

      await tester.tap(roomDropdownFinder);
      await tester.pumpAndSettle(); // show the room menu

      // ----------------------------------------------------------------------
      // 4️⃣ Verify that exactly 33 room options (B1-01 … B1-33) are present.
      // ----------------------------------------------------------------------
      for (int i = 1; i <= 33; i++) {
        final roomLabel = 'B1-${i.toString().padLeft(2, '0')}';
        expect(find.text(roomLabel), findsOneWidget,
            reason: 'Expected room $roomLabel to be listed');
      }

      // Ensure no extra rooms are shown (e.g., B1-34)
      expect(find.text('B1-34'), findsNothing);
    },
  );
}
