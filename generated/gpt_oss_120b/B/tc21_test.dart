import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC21 – Changing block updates room options', (WidgetTester tester) async {
    // Render the Register screen inside the fake Firebase environment.
    await pumpApp(tester, const RegisterScreen());

    // -------------------------------------------------
    // 1. Select block "Bowlsant1"
    // -------------------------------------------------
    await tester.tap(find.byKey(const Key('register_block')));
    await tester.pumpAndSettle(); // open the dropdown overlay
    await tester.tap(find.text('Bowlsant1').last);
    await tester.pumpAndSettle();

    // -------------------------------------------------
    // 2. Select room "B1-05"
    // -------------------------------------------------
    await tester.tap(find.byKey(const Key('register_room')));
    await tester.pumpAndSettle(); // open the room dropdown
    await tester.tap(find.text('B1-05').last);
    await tester.pumpAndSettle();

    // -------------------------------------------------
    // 3. Change block to "Bowlsant2"
    // -------------------------------------------------
    await tester.tap(find.byKey(const Key('register_block')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bowlsant2').last);
    await tester.pumpAndSettle();

    // -------------------------------------------------
    // 4. Verify that the room selector now shows B2 rooms only
    // -------------------------------------------------
    // Open the room dropdown again after the block change.
    await tester.tap(find.byKey(const Key('register_room')));
    await tester.pumpAndSettle();

    // A B2‑room should be present (e.g., B2-01) …
    expect(find.text('B2-01'), findsOneWidget);
    // … and a previously‑selected B1‑room should no longer be in the list.
    expect(find.text('B1-05'), findsNothing);
  });
}
