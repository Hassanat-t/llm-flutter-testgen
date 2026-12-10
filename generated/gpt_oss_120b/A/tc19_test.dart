// test/generated/register/variant/tc19_register_block_room_options_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import '../../../helpers/pump_app.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';

void main() {
  testWidgets('TC19 – Register: selecting block Bowlsant1 shows rooms B1-01 … B1-33',
      (WidgetTester tester) async {
    // No user is logged in for the registration screen.
    await pumpApp(tester, const RegisterScreen());

    // -----------------------------------------------------------------------
    // 1️⃣ Open the block selector and choose "Bowlsant1".
    // -----------------------------------------------------------------------
    final blockDropdown = find.byKey(const Key('register_block'));
    expect(blockDropdown, findsOneWidget);

    await tester.ensureVisible(blockDropdown);
    await tester.tap(blockDropdown);
    await tester.pumpAndSettle();

    final bowlsantOption = find.text('Bowlsant1').last;
    expect(bowlsantOption, findsOneWidget);

    await tester.tap(bowlsantOption);
    await tester.pumpAndSettle();

    // -----------------------------------------------------------------------
    // 2️⃣ Open the room selector.
    // -----------------------------------------------------------------------
    final roomDropdown = find.byKey(const Key('register_room'));
    expect(roomDropdown, findsOneWidget);

    await tester.ensureVisible(roomDropdown);
    await tester.tap(roomDropdown);
    await tester.pumpAndSettle();

    // -----------------------------------------------------------------------
    // 3️⃣ Verify that exactly 33 room options (B1-01 … B1-33) are displayed.
    // -----------------------------------------------------------------------
    // Helper to match the room label pattern.
    final roomOptionMatcher = find.byWidgetPredicate((widget) {
      if (widget is Text) {
        final text = widget.data ?? '';
        return RegExp(r'^B1-\d{2}$').hasMatch(text);
      }
      return false;
    });

    // Expect 33 matching widgets.
    expect(roomOptionMatcher, findsNWidgets(33));

    // Additionally, assert each specific room label exists.
    for (int i = 1; i <= 33; i++) {
      final label = 'B1-${i.toString().padLeft(2, '0')}';
      expect(find.text(label), findsOneWidget,
          reason: 'Room option "$label" should be present');
    }
  });
}
