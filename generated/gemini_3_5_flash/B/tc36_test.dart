import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/student/screen/room_availability.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC36 - Room 102 shows status Unavailable when capacity is full', (WidgetTester tester) async {
    await pumpApp(tester, const RoomAvailabilityScreen(), user: testStudent);

    expect(find.text('Room no. - 102'), findsOneWidget);
    expect(find.text('Unavailable'), findsOneWidget);
  });
}
