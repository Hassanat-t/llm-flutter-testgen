import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC21: Changing block updates room selector to list new block rooms only', (WidgetTester tester) async {
    await pumpApp(tester, const RegisterScreen());
    await tester.pumpAndSettle();

    final blockFinder = find.byKey(const Key('register_block'));
    final roomFinder = find.byKey(const Key('register_room'));

    // Select block Bowlsant1
    await tester.ensureVisible(blockFinder);
    await tester.tap(blockFinder);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bowlsant1').last);
    await tester.pumpAndSettle();

    // Select room B1-05
    await tester.ensureVisible(roomFinder);
    await tester.tap(roomFinder);
    await tester.pumpAndSettle();
    await tester.tap(find.text('B1-05').last);
    await tester.pumpAndSettle();

    // Change block to Bowlsant2
    await tester.ensureVisible(blockFinder);
    await tester.tap(blockFinder);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bowlsant2').last);
    await tester.pumpAndSettle();

    // Open room dropdown to verify updated room list
    await tester.ensureVisible(roomFinder);
    await tester.tap(roomFinder);
    await tester.pumpAndSettle();

    // B2 rooms should now be available, and B1-05 should no longer be listed
    expect(find.textContaining('B2-'), findsWidgets);
    expect(find.text('B1-05'), findsNothing);
  });
}
