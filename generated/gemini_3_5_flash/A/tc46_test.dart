import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/student/screen/change_room_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC46 - Block A lists rooms 101, 102, 103; Block B lists rooms 201, 202, 203', (WidgetTester tester) async {
    await pumpApp(tester, const ChangeRoomScreen(), user: testStudent);

    final blockDropdown = find.byKey(const Key('change_room_block'));
    final roomDropdown = find.byKey(const Key('change_room_room'));

    expect(blockDropdown, findsOneWidget);
    expect(roomDropdown, findsOneWidget);

    // 1. Select Block A
    await tester.ensureVisible(blockDropdown);
    await tester.tap(blockDropdown);
    await tester.pumpAndSettle();

    var blockA = find.text('Block A');
    if (blockA.evaluate().isEmpty) {
      blockA = find.text('A');
    }
    await tester.tap(blockA.last);
    await tester.pumpAndSettle();

    // Open room selector for Block A
    await tester.ensureVisible(roomDropdown);
    await tester.tap(roomDropdown);
    await tester.pumpAndSettle();

    // Verify Block A room options
    expect(find.textContaining('101'), findsWidgets);
    expect(find.textContaining('102'), findsWidgets);
    expect(find.textContaining('103'), findsWidgets);

    // 2. Select Block B
    await tester.ensureVisible(blockDropdown);
    await tester.tap(blockDropdown);
    await tester.pumpAndSettle();

    var blockB = find.text('Block B');
    if (blockB.evaluate().isEmpty) {
      blockB = find.text('B');
    }
    await tester.tap(blockB.last);
    await tester.pumpAndSettle();

    // Open room selector for Block B
    await tester.ensureVisible(roomDropdown);
    await tester.tap(roomDropdown);
    await tester.pumpAndSettle();

    // Verify Block B room options
    expect(find.textContaining('201'), findsWidgets);
    expect(find.textContaining('202'), findsWidgets);
    expect(find.textContaining('203'), findsWidgets);
  });
}
