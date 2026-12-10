/// test/generated/auth/register/tc22_register_success_test.dart
///
/// Test case TC22 – Register a new student successfully.
/// Verifies that:
///   1. All form fields can be filled.
///   2. Selecting block “Bowlsant1” and room “B1-01” works.
///   3. Tapping Register shows a success SnackBar.
///   4. The app navigates to the Dashboard (HomeScreen).
///   5. A user document is created in the fake Firestore.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import 'package:newhms/features/home/home_screen.dart';
import 'package:newhms/services/firebase_refs.dart';
import 'package:newhms/helpers/pump_app.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:mock_exceptions/mock_exceptions.dart';

void main() {
  testWidgets('TC22 – successful registration creates user and navigates',
      (WidgetTester tester) async {
    // -----------------------------------------------------------------------
    // 1️⃣ Set up fake Firebase services
    // -----------------------------------------------------------------------
    final fakeFirestore = FakeFirebaseFirestore();
    final mockAuth = MockFirebaseAuth();

    // Make the static FirebaseRefs point to the fakes.
    FirebaseRefs.auth = mockAuth;
    FirebaseRefs.firestore = fakeFirestore;

    // -----------------------------------------------------------------------
    // 2️⃣ Pump the RegisterScreen inside the test harness
    // -----------------------------------------------------------------------
    // pumpApp returns an environment object; we only need the auth/firestore
    // that we already created, but we keep the call for consistency.
    await pumpApp(tester, const RegisterScreen(),
        auth: mockAuth, firestore: fakeFirestore);

    // -----------------------------------------------------------------------
    // 3️⃣ Fill the registration form
    // -----------------------------------------------------------------------
    await tester.enterText(
        find.byKey(const Key('register_username')), 'testuser');
    await tester.enterText(
        find.byKey(const Key('register_first_name')), 'John');
    await tester.enterText(
        find.byKey(const Key('register_last_name')), 'Doe');
    await tester.enterText(
        find.byKey(const Key('register_email')), 'john.doe@example.com');
    await tester.enterText(
        find.byKey(const Key('register_password')), 'Password123');
    await tester.enterText(
        find.byKey(const Key('register_phone')), '0123456789');

    // -----------------------------------------------------------------------
    // 4️⃣ Select Block = Bowlsant1
    // -----------------------------------------------------------------------
    await tester.tap(find.byKey(const Key('register_block')));
    await tester.pumpAndSettle(); // open the dropdown menu
    await tester.tap(find.text('Bowlsant1').last);
    await tester.pumpAndSettle();

    // -----------------------------------------------------------------------
    // 5️⃣ Select Room = B1-01 (appears after block selection)
    // -----------------------------------------------------------------------
    await tester.tap(find.byKey(const Key('register_room')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('B1-01').last);
    await tester.pumpAndSettle();

    // -----------------------------------------------------------------------
    // 6️⃣ Submit the form
    // -----------------------------------------------------------------------
    await tester.ensureVisible(find.byKey(const Key('register_button')));
    await tester.tap(find.byKey(const Key('register_button')));
    await tester.pump(); // start async work (loading indicator)
    await tester.pumpAndSettle(); // wait for all async actions & navigation

    // -----------------------------------------------------------------------
    // 7️⃣ Verify success SnackBar
    // -----------------------------------------------------------------------
    expect(find.text('Registration successful!'), findsOneWidget);

    // -----------------------------------------------------------------------
    // 8️⃣ Verify navigation to HomeScreen (Dashboard)
    // -----------------------------------------------------------------------
    expect(find.byType(HomeScreen), findsOneWidget);

    // -----------------------------------------------------------------------
    // 9️⃣ Verify a user document was written to Firestore
    // -----------------------------------------------------------------------
    // MockFirebaseAuth creates a user with a deterministic uid if not set.
    final String uid = mockAuth.currentUser?.uid ?? 'test-uid';
    final docSnapshot =
        await fakeFirestore.collection('users').doc(uid).get();

    expect(docSnapshot.exists, isTrue);
    final data = docSnapshot.data()!;
    expect(data['uid'], uid);
    expect(data['username'], 'testuser');
    expect(data['firstName'], 'John');
    expect(data['lastName'], 'Doe');
    expect(data['email'], 'john.doe@example.com');
    expect(data['phone'], '0123456789');
    expect(data['role'], 'student');
    expect(data['isActive'], true);
    expect(data['block'], 'Bowlsant1');
    expect(data['room'], 'B1-01');
  });
}
