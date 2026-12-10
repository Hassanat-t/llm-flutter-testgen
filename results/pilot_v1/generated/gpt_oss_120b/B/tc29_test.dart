import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/cupertino.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:newhms/features/home/home_screen.dart';
import 'package:newhms/features/admin/screen/create_staff.dart';
import 'package:newhms/models/user_model.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/users.dart';

void main() {
  testWidgets('TC29 – Admin taps Create Staff and is taken to Create Staff screen',
      (WidgetTester tester) async {
    // -------------------------------------------------
    // 1. Seed Firestore with an admin user
    // -------------------------------------------------
    final FakeFirebaseFirestore fs = FakeFirebaseFirestore();
    // `testAdmin` is a ready‑made UserModel with role 'admin'
    await seedUser(fs, testAdmin);

    // -------------------------------------------------
    // 2. Pump the Dashboard (HomeScreen) with the admin user
    // -------------------------------------------------
    // pumpApp returns an environment object; we only need the widget tree.
    await pumpApp(
      tester,
      const HomeScreen(),
      firestore: fs,
      user: testAdmin,
    );

    // Ensure the Dashboard title is visible – sanity check.
    expect(find.text('Dashboard'), findsOneWidget);

    // -------------------------------------------------
    // 3. Find the "Create Staff" category card and tap it
    // -------------------------------------------------
    // The CategoryCard displays the category string with a newline.
    final Finder createStaffCard = find.text('Create\nStaff');
    // The card may be off‑screen in a scroll view; make sure it is visible.
    await tester.ensureVisible(createStaffCard);
    await tester.tap(createStaffCard);
    await tester.pumpAndSettle();

    // -------------------------------------------------
    // 4. Verify navigation to the CreateStaff screen
    // -------------------------------------------------
    expect(find.byType(CreateStaff), findsOneWidget);
  });
}
