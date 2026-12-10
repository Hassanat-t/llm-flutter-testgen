import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/home/home_screen.dart';
import 'package:newhms/features/student/screen/room_availability.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('Student dashboard - Tap Room Availability navigates to Room Availability screen',
      (WidgetTester tester) async {
    await pumpApp(tester, const HomeScreen(), user: testStudent);

    final roomAvailabilityFinder = find.text('Room Availability');
    await tester.ensureVisible(roomAvailabilityFinder);
    await tester.tap(roomAvailabilityFinder);
    await tester.pumpAndSettle();

    expect(find.byType(RoomAvailabilityScreen), findsOneWidget);
  });
}
