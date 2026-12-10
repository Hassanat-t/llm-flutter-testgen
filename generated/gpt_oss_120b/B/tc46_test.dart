import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/student/screen/change_room_screen.dart';
import 'package:newhms/models/user_model.dart';
import '../../../helpers/pump_app.dart';

void main() {
  // Ready‑made student user (same shape as the helpers provide)
  final testStudent = UserModel(
    uid: 'student_uid',
    email: 'student@example.com',
    firstName: 'John',
    lastName: 'Doe',
    username: 'jdoe',
    role: 'student',
    isActive: true,
    block: 'A',
    room: '101',
    phoneNumber: '1234567890',
  );

  testWidgets('TC46 – Change Room: block selector updates room list',
      (WidgetTester tester) async {
    // ----------------------------------------------------------------------
    // 1️⃣  Pump the ChangeRoomScreen with a logged‑in student.
    // ----------------------------------------------------------------------
    await pumpApp(tester, const ChangeRoomScreen(), user: testStudent);

    // ----------------------------------------------------------------------
    // 2️⃣  Select block **A**.
    // ----------------------------------------------------------------------
    final blockDropdown = find.byKey(const Key('change_room_block'));
    await tester.ensureVisible(blockDropdown);
    await tester.tap(blockDropdown);
    await tester.pumpAndSettle();

    // the dropdown menu contains a Text widget with the block label
    await tester.tap(find.text('A').last);
    await tester.pumpAndSettle();

    // ----------------------------------------------------------------------
    // 3️⃣  Open the room selector and verify rooms for block A.
    // ----------------------------------------------------------------------
    final roomDropdown = find.byKey(const Key('change_room_room'));
    await tester.ensureVisible(roomDropdown);
    await tester.tap(roomDropdown);
    await tester.pumpAndSettle();

    // Expected rooms for block A
    expect(find.text('101'), findsOneWidget);
    expect(find.text('102'), findsOneWidget);
    expect(find.text('103'), findsOneWidget);
    // Rooms from block B must NOT be present
    expect(find.text('201'), findsNothing);
    expect(find.text('202'), findsNothing);
    expect(find.text('203'), findsNothing);

    // ----------------------------------------------------------------------
    // 4️⃣  Change block to **B**.
    // ----------------------------------------------------------------------
    await tester.tap(blockDropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('B').last);
    await tester.pumpAndSettle();

    // ----------------------------------------------------------------------
    // 5️⃣  Open the room selector again and verify rooms for block B.
    // ----------------------------------------------------------------------
    await tester.ensureVisible(roomDropdown);
    await tester.tap(roomDropdown);
    await tester.pumpAndSettle();

    // Expected rooms for block B
    expect(find.text('201'), findsOneWidget);
    expect(find.text('202'), findsOneWidget);
    expect(find.text('203'), findsOneWidget);
    // Rooms from block A must NOT be present now
    expect(find.text('101'), findsNothing);
    expect(find.text('102'), findsNothing);
    expect(find.text('103'), findsNothing);
  });
}
