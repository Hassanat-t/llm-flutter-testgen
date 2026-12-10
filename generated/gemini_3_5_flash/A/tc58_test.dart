import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/admin/screen/staff_display_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('Staff card shows staff member email jane@hostel.com', (WidgetTester tester) async {
    final fs = FakeFirebaseFirestore();
    await seedUser(fs, testAdmin);

    await fs.collection('users').doc('jane_staff_id').set({
      'uid': 'jane_staff_id',
      'email': 'jane@hostel.com',
      'role': 'staff',
      'firstName': 'Jane',
      'lastName': 'Doe',
      'username': 'janedoe',
      'phone': '1234567890',
      'jobRole': 'Hostel Staff',
    });

    await pumpApp(
      tester,
      const StaffInfoScreen(),
      user: testAdmin,
      firestore: fs,
    );

    await tester.pumpAndSettle();

    expect(find.text('jane@hostel.com'), findsOneWidget);
  });
}
