import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/admin/screen/staff_display_screen.dart';
import '../../../helpers/pump_app.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';

void main() {
  testWidgets(
    'TC57 – Staff Members screen shows "No staff found." when no staff accounts exist',
    (WidgetTester tester) async {
      // ----------------------------------------------------------------------
      // Arrange: set up a fake Firestore that contains only the admin user.
      // ----------------------------------------------------------------------
      final FakeFirebaseFirestore fs = FakeFirebaseFirestore();
      await seedUser(fs, testAdmin); // writes the admin user to the 'users' collection

      // ----------------------------------------------------------------------
      // Act: render the Staff Members screen as the admin user.
      // ----------------------------------------------------------------------
      await pumpApp(
        tester,
        const StaffInfoScreen(),
        user: testAdmin,
        firestore: fs,
      );

      // Allow any asynchronous loading (e.g., Firestore queries) to finish.
      await tester.pumpAndSettle();

      // ----------------------------------------------------------------------
      // Assert: the UI displays the expected empty‑state message.
      // ----------------------------------------------------------------------
      expect(find.text('No staff found.'), findsOneWidget);
    },
  );
}
