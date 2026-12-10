import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/student/screen/change_room_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC46 - Change Room block selection updates available room list', (WidgetTester tester) async {
    await pumpApp(tester, const ChangeRoomScreen(), user: testStudent);

    // 1. Select block A
    final blockDropdown = find.byKey(const Key('change_room_block'));
    await tester.tap(blockDropdown);
    await tester.pumpAndSettle();

    final blockAOption = find.text('A').last;
    await tester.tap(blockAOption);
    await tester.pumpAndSettle();

    // 2. Open room selector for block A
    final roomDropdown = find.byKey(const Key('change_room_room'));
    await tester.tap(roomDropdown);
    await tester.pumpAndSettle();

    // Verify Block A lists rooms 101, 102, 103
    expect(find.text('101'), findsWidgets);
    expect(find.text('102'), findsWidgets);
    expect(find.text('103'), findsWidgets);

    // Dismiss room dropdown overlay by tapping outside
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    // 3. Select block B
    await tester.tap(blockDropdown);
    await tester.pumpAndSettle();

    final blockBOption = find.text('B').last;
    await tester.tap(blockBOption);
    await tester.pumpAndSettle();

    // 4. Open room selector for block B
    await tester.tap(roomDropdown);
    await tester.pumpAndSettle();

    // Verify Block B lists rooms 201, 202, 203
    expect(find.text('201'), findsWidgets);
    expect(find.text('202'), findsWidgets);
    expect(find.text('203'), findsWidgets);
  });
}
