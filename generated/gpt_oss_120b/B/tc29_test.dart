import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/home/home_screen.dart';
import 'package:newhms/features/admin/screen/create_staff.dart';
import 'package:newhms/models/user_model.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/seed_user.dart';

void main() {
  testWidgets('TC29 – Admin can navigate to Create Staff screen from Dashboard',
      (WidgetTester tester) async {
    // -----------------------------------------------------------------------
    // Arrange – prepare a fake Firestore with an admin user already stored.
    // -----------------------------------------------------------------------
    final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();

    // `testAdmin` is a ready‑made UserModel (role: 'admin') provided by the
    // test helpers of the project.
    await seedUser(firestore, testAdmin);

    // Pump the Dashboard (HomeScreen) with the admin user in the provider.
    final env = await pumpApp(
      tester,
      const HomeScreen(),
      user: testAdmin,
      firestore: firestore,
    );

    // -----------------------------------------------------------------------
    // Act – tap the “Create Staff” category card.
    // -----------------------------------------------------------------------
    // The card displays the text 'Create\nStaff'.  Using the exact string
    // works regardless of the newline rendering.
    final createStaffFinder = find.text('Create\nStaff');

    // Ensure the widget is visible before tapping (it is inside a scroll view).
    await tester.ensureVisible(createStaffFinder);
    await tester.tap(createStaffFinder);
    await tester.pumpAndSettle();

    // -----------------------------------------------------------------------
    // Assert – the CreateStaff screen is now in the widget tree.
    // -----------------------------------------------------------------------
    expect(find.byType(CreateStaff), findsOneWidget);
  });
}
