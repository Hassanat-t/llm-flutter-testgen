import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/student/screen/room_availability.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC34 - Room Availability displays room card details', (WidgetTester tester) async {
    final fs = FakeFirebaseFirestore();
    await seedUser(fs, testStudent);

    await fs.collection('rooms').add({
      'room_no': 'B1-01',
      'roomNo': 'B1-01',
      'capacity': 4,
      'current_capacity': 2,
      'currentCapacity': 2,
      'type': 'AC',
      'roomType': 'AC',
      'block': 'Bowlsant1',
    });

    await pumpApp(
      tester,
      const RoomAvailabilityScreen(),
      user: testStudent,
      firestore: fs,
    );

    await tester.pumpAndSettle();

    expect(find.textContaining('B1-01'), findsWidgets);
    expect(find.textContaining('Capacity'), findsWidgets);
    expect(find.textContaining('Current Capacity'), findsWidgets);
    expect(find.textContaining('Type'), findsWidgets);
  });
}
