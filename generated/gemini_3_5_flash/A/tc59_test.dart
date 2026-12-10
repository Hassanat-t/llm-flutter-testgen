import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/admin/screen/room_change_request_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC59 - Room Change Requests empty state shows no requests found message', (WidgetTester tester) async {
    final fs = FakeFirebaseFirestore();
    await seedUser(fs, testStaff);

    await pumpApp(
      tester,
      const RoomChangeRequestScreen(),
      user: testStaff,
      firestore: fs,
    );
    await tester.pumpAndSettle();

    expect(find.text('No change room requests found'), findsOneWidget);
  });
}
