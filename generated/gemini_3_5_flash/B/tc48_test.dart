import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/student/screen/profile_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC48 - Profile displays student full name, room number, and block number', (WidgetTester tester) async {
    await pumpApp(tester, const ProfileScreen(), user: testStudent);
    await tester.pumpAndSettle();

    final expectedFullName = '${testStudent.firstName} ${testStudent.lastName}';
    final expectedRoomText = 'Room No - ${testStudent.room}';
    final expectedBlockText = 'Block No - ${testStudent.block}';

    expect(find.text(expectedFullName), findsOneWidget);
    expect(find.text(expectedRoomText), findsOneWidget);
    expect(find.text(expectedBlockText), findsOneWidget);
  });
}
