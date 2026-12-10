import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/home/home_screen.dart';
import 'package:newhms/features/student/screen/room_availability.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC25: Student tapping Room Availability navigates to RoomAvailabilityScreen', (WidgetTester tester) async {
    await pumpApp(tester, const HomeScreen(), user: testStudent);

    final roomAvailabilityFinder = find.text('Room\nAvailability');
    await tester.ensureVisible(roomAvailabilityFinder);
    await tester.tap(roomAvailabilityFinder);
    await tester.pumpAndSettle();

    expect(find.byType(RoomAvailabilityScreen), findsOneWidget);
  });
}
