import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:newhms/features/admin/screen/room_change_request_screen.dart';
import 'package:newhms/models/user_model.dart';

// Helpers from the project
import '../../../helpers/pump_app.dart';
import '../../../helpers/seed.dart';
import '../../../helpers/users.dart';

void main() {
  testWidgets('TC59 - Staff sees "No change room requests found" when there are none',
      (WidgetTester tester) async {
    // Arrange: create a fake Firestore and seed the staff user.
    final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();
    await seedUser(firestore, testStaff); // testStaff is a ready‑made UserModel (role: staff)

    // Act: pump the RoomChangeRequestScreen with the staff user.
    final env = await pumpApp(
      tester,
      const RoomChangeRequestScreen(),
      user: testStaff,
      firestore: firestore,
    );

    // Wait for any async work (e.g., Firestore reads) to finish.
    await tester.pumpAndSettle();

    // Assert: the empty‑state message is displayed.
    expect(find.text('No change room requests found'), findsOneWidget);
  });
}
