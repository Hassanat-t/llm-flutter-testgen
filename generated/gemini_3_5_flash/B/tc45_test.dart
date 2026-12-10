import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/student/screen/change_room_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC45 - Open Change Room screen shows student current block and room', (WidgetTester tester) async {
    final student = testStudent.copyWith(
      block: 'B',
      room: '201',
    );

    await pumpApp(
      tester,
      const ChangeRoomScreen(),
      user: student,
    );
    await tester.pumpAndSettle();

    expect(find.byType(ChangeRoomScreen), findsOneWidget);
    expect(find.text('Current block and Room no.'), findsOneWidget);
    expect(find.textContaining('Room No'), findsOneWidget);
    expect(find.textContaining('Block No'), findsOneWidget);
  });
}
