import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:newhms/models/user_model.dart';
import 'package:newhms/features/admin/screen/staff_display_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC57 – Staff Members screen shows "No staff found." when there are no staff accounts',
      (WidgetTester tester) async {
    // -----------------------------------------------------------------------
    // Arrange – create a fake Firestore and seed only an admin user.
    // -----------------------------------------------------------------------
    final FakeFirebaseFirestore fakeFs = FakeFirebaseFirestore();

    // `testAdmin` is a ready‑made UserModel (role: 'admin') provided by the test
    // helpers of the project.  We write it to the 'users' collection so that the
    // app thinks an admin is logged in.
    await fakeFs
        .collection('users')
        .doc(testAdmin.uid)
        .set(testAdmin.toMap());

    // -----------------------------------------------------------------------
    // Act – pump the StaffInfoScreen inside the test app.
    // -----------------------------------------------------------------------
    // `pumpApp` wraps the widget in MaterialApp, ScreenUtilInit, a UserProvider
    // holding the supplied user, and swaps Firebase services with the fakes we
    // pass in.  It also returns an environment object, but we only need the
    // widget to be rendered for this test.
    await pumpApp(
      tester,
      const StaffInfoScreen(),
      user: testAdmin,
      firestore: fakeFs,
    );

    // The screen fetches staff in initState, which is asynchronous.
    // Wait for all pending microtasks and animations to settle.
    await tester.pumpAndSettle();

    // -----------------------------------------------------------------------
    // Assert – the placeholder text is displayed.
    // -----------------------------------------------------------------------
    expect(find.text('No staff found.'), findsOneWidget);
  });
}
