import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC19 – Register: selecting block Bowlsant1 shows rooms B1-01 … B1-33',
      (WidgetTester tester) async {
    // Arrange: show the Register screen with no logged‑in user.
    await pumpApp(tester, const RegisterScreen());

    // Act: open the block selector and choose "Bowlsant1".
    final blockDropdown = find.byKey(const Key('register_block'));
    await tester.ensureVisible(blockDropdown);
    await tester.tap(blockDropdown);
    await tester.pumpAndSettle();

    // The dropdown items are rendered as Text widgets.
    final bowlsant1Item = find.text('Bowlsant1').first;
    await tester.tap(bowlsant1Item);
    await tester.pumpAndSettle();

    // Act: open the room selector.
    final roomDropdown = find.byKey(const Key('register_room'));
    await tester.ensureVisible(roomDropdown);
    await tester.tap(roomDropdown);
    await tester.pumpAndSettle();

    // Assert: all 33 expected rooms are present in the menu.
    for (int i = 1; i <= 33; i++) {
      final roomLabel = 'B1-${i.toString().padLeft(2, '0')}';
      expect(find.text(roomLabel), findsOneWidget,
          reason: 'Room $roomLabel should be listed for block Bowlsant1');
    }
  });
}
