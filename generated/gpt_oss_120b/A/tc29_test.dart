import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:newhms/features/home/home_screen.dart';
import 'package:newhms/features/admin/screen/create_staff.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC29 – Admin Dashboard → tap Create Staff → navigates to Create Staff screen',
      (WidgetTester tester) async {
    // Arrange: prepare a fake Firestore with an admin user seeded.
    final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();
    await seedUser(firestore, testAdmin); // testAdmin is a ready‑made admin UserModel.

    // Act: pump the Dashboard (HomeScreen) as the logged‑in admin.
    final env = await pumpApp(
      tester,
      const HomeScreen(),
      user: testAdmin,
      firestore: firestore,
    );

    // Ensure the Dashboard is displayed.
    expect(find.byType(HomeScreen), findsOneWidget);

    // Find the "Create Staff" button on the Dashboard.
    final Finder createStaffButton = find.text('Create Staff');

    // The button might be off‑screen in a scrollable view.
    await tester.ensureVisible(createStaffButton);
    await tester.tap(createStaffButton);
    await tester.pumpAndSettle();

    // Assert: the app navigated to the Create Staff screen.
    expect(find.byType(CreateStaff), findsOneWidget);
  });
}
