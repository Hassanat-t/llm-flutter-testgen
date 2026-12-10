import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/student/screen/room_availability.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC34 - Room Availability shows Room no., Capacity, Current Capacity and Type for each room card', (WidgetTester tester) async {
    await pumpApp(tester, const RoomAvailabilityScreen(), user: testStudent);
    await tester.pumpAndSettle();

    // Verify Room 101 card details
    expect(find.text('Room no. - 101'), findsOneWidget);
    expect(find.text('Capacity: 2'), findsOneWidget);
    expect(find.text('Current Capacity: 1'), findsOneWidget);
    expect(find.text('Type: 2 man room'), findsOneWidget);

    // Verify Room 102 card details
    expect(find.text('Room no. - 102'), findsOneWidget);
    expect(find.text('Capacity: 3'), findsOneWidget);
    expect(find.text('Current Capacity: 3'), findsOneWidget);
    expect(find.text('Type: 3 man room'), findsOneWidget);
  });
}
