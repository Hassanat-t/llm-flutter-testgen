import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/admin/screen/staff_display_screen.dart';
import 'package:newhms/models/user_model.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC58: Staff Members displays staff member own email', (WidgetTester tester) async {
    final fs = FakeFirebaseFirestore();

    await seedUser(fs, testAdmin);

    final janeStaff = UserModel(
      uid: 'jane_staff_id',
      firstName: 'Jane',
      lastName: 'Doe',
      username: 'janedoe',
      email: 'jane@hostel.com',
      role: 'staff',
      isActive: true,
      phoneNumber: '1234567890',
    );

    await fs.collection('users').doc(janeStaff.uid).set({
      ...janeStaff.toMap(),
      'createdAt': Timestamp.now(),
    });

    await pumpApp(
      tester,
      const StaffInfoScreen(),
      user: testAdmin,
      firestore: fs,
    );

    await tester.pumpAndSettle();

    expect(find.textContaining('jane@hostel.com'), findsOneWidget);
  });
}
