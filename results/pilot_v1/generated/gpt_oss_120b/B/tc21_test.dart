import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC21: Changing block updates room options', (WidgetTester tester) async {
    // Show the Register screen (user is logged out)
    await pumpApp(tester, const RegisterScreen());

    // ---- Step 1: select block Bowlsant1 ----
    await tester.ensureVisible(find.byKey(const Key('register_block')));
    await tester.tap(find.byKey(const Key('register_block')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bowlsant1').last);
    await tester.pumpAndSettle();

    // ---- Step 2: select room B1-05 ----
    await tester.ensureVisible(find.byKey(const Key('register_room')));
    await tester.tap(find.byKey(const Key('register_room')));
    await tester.pumpAndSettle();
    // Verify the room exists before tapping
    expect(find.text('B1-05'), findsOneWidget);
    await tester.tap(find.text('B1-05').last);
    await tester.pumpAndSettle();

    // ---- Step 3: change block to Bowlsant2 ----
    await tester.ensureVisible(find.byKey(const Key('register_block')));
    await tester.tap(find.byKey(const Key('register_block')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bowlsant2').last);
    await tester.pumpAndSettle();

    // ---- Verify: room selector now lists B2 rooms only ----
    await tester.ensureVisible(find.byKey(const Key('register_room')));
    await tester.tap(find.byKey(const Key('register_room')));
    await tester.pumpAndSettle();

    // B2‑01 should be present, B1‑05 should be gone
    expect(find.text('B2-01'), findsOneWidget);
    expect(find.text('B1-05'), findsNothing);
  });
}
