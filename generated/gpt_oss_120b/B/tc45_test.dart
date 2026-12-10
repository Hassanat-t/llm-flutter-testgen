import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/student/screen/change_room_screen.dart';
import 'package:newhms/models/user_model.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC45 – Change Room screen shows current block and room of logged‑in student',
      (WidgetTester tester) async {
    // Arrange: a student user who lives in Block B, Room 201
    const testStudent = UserModel(
      uid: 'student-uid-123',
      email: 'student@example.com',
      firstName: 'John',
      lastName: 'Doe',
      username: 'jdoe',
      role: 'student',
      isActive: true,
      block: 'B',
      room: '201',
      phoneNumber: '1234567890',
    );

    // Act: pump the ChangeRoomScreen with the test student already loaded in the provider
    await pumpApp(tester, const ChangeRoomScreen(), user: testStudent);
    // Let any async work (e.g. provider loading) settle
    await tester.pumpAndSettle();

    // Assert: the UI displays the student's current block and room
    expect(find.text('Room No - 201'), findsOneWidget,
        reason: 'The screen should show the student\'s current room number.');
    expect(find.text('Block No - B'), findsOneWidget,
        reason: 'The screen should show the student\'s current block.');
  });
}
