import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/student/screen/change_room_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('Change Room screen shows current student block and room',
      (WidgetTester tester) async {
    await pumpApp(
      tester,
      const ChangeRoomScreen(),
      user: testStudent,
    );
    await tester.pumpAndSettle();

    expect(find.textContaining(testStudent.block), findsAtLeast(1));
    expect(find.textContaining(testStudent.room), findsAtLeast(1));
  });
}
