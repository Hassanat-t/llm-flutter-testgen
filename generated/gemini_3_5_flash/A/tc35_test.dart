import '../../../helpers/pump_app.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/student/screen/room_availability.dart';

void main() {
  testWidgets('TC35 - Room Availability displays Room 101 status as Available', (WidgetTester tester) async {
    final fs = FakeFirebaseFirestore();
    await seedUser(fs, testStudent);

    await fs.collection('rooms').add({
      'roomNumber': '101',
      'room_number': '101',
      'room': '101',
      'capacity': 2,
      'currentCapacity': 1,
      'current_capacity': 1,
      'status': 'Available',
      'block': 'Bowlsant1',
    });

    await pumpApp(
      tester,
      const RoomAvailabilityScreen(),
      user: testStudent,
      firestore: fs,
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('101'), findsWidgets);
    expect(find.textContaining('Available'), findsWidgets);
  });
}
