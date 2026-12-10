import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/student/screen/room_availability.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC37: Room Availability screen displays correct App bar title', (WidgetTester tester) async {
    await pumpApp(tester, const RoomAvailabilityScreen(), user: testStudent);
    await tester.pumpAndSettle();

    expect(find.text('Room Availabilities'), findsOneWidget);
  });
}
