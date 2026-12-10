import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/student/screen/room_availability.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('Room 101 shows status Available when capacity is 2 and current capacity is 1', (WidgetTester tester) async {
    await pumpApp(
      tester,
      const RoomAvailabilityScreen(),
      user: testStudent,
    );
    await tester.pumpAndSettle();

    expect(find.text('Room no. - 101'), findsOneWidget);
    expect(find.text('Capacity: 2'), findsOneWidget);
    expect(find.text('Current Capacity: 1'), findsOneWidget);
    expect(find.text('Available'), findsOneWidget);
  });
}
