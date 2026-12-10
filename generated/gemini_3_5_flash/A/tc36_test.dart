import '../../../helpers/pump_app.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/student/screen/room_availability.dart';

void main() {
  testWidgets('TC36 - Room 102 displays status Unavailable when capacity is full', (WidgetTester tester) async {
    final fs = FakeFirebaseFirestore();
    await seedUser(fs, testStudent);

    await fs.collection('rooms').add({
      'roomNumber': '102',
      'room': '102',
      'capacity': 3,
      'currentCapacity': 3,
      'status': 'Unavailable',
    });

    await pumpApp(
      tester,
      const RoomAvailabilityScreen(),
      user: testStudent,
      firestore: fs,
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('102'), findsWidgets);
    expect(find.textContaining('Unavailable'), findsWidgets);
  });
}
