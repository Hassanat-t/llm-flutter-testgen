import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC21: Register - Changing block updates room selector to B2 rooms only', (WidgetTester tester) async {
    await pumpApp(tester, const RegisterScreen());

    final blockDropdown = find.byKey(const Key('register_block'));
    final roomDropdown = find.byKey(const Key('register_room'));

    await tester.ensureVisible(blockDropdown);

    // Step 1: Select Bowlsant1 block
    await tester.tap(blockDropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bowlsant1').last);
    await tester.pumpAndSettle();

    // Step 2: Select room B1-05
    await tester.tap(roomDropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('B1-05').last);
    await tester.pumpAndSettle();

    // Step 3: Change block to Bowlsant2
    await tester.tap(blockDropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bowlsant2').last);
    await tester.pumpAndSettle();

    // Step 4: Open room dropdown to inspect available room options
    await tester.tap(roomDropdown);
    await tester.pumpAndSettle();

    // Expected result: The room selector lists B2 rooms only and no longer includes B1 rooms
    expect(find.text('B2-01'), findsOneWidget);
    expect(find.text('B2-05'), findsOneWidget);
    expect(find.text('B1-05'), findsNothing);
  });
}
