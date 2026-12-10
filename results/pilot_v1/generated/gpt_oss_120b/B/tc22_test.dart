/// test/generated/auth/register/TC22.dart
///
/// Test case TC22 – Register screen:
///   * Fill all fields with valid data
///   * Select block **Bowlsant1** and room **B1-01**
///   * Tap Register
///   * Expect a success SnackBar, navigation to HomeScreen,
///     and a user document created in Firestore.
///
/// The test uses the project‑wide `pumpApp` helper which injects a
/// fake FirebaseAuth (`MockFirebaseAuth`) and a fake Firestore
/// (`FakeFirebaseFirestore`).  No real network calls are performed.
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import 'package:newhms/features/home/home_screen.dart';
import 'package:newhms/helpers/pump_app.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:cloud_firestore_mocks/cloud_firestore_mocks.dart';
import 'package:newhms/services/firebase_refs.dart';

void main() {
  testWidgets('TC22 – successful registration creates user, shows SnackBar and navigates',
      (WidgetTester tester) async {
    // -----------------------------------------------------------------------
    // 1️⃣  Set up fake Firebase services
    // -----------------------------------------------------------------------
    const testUid = 'new_user_uid';
    final mockUser = MockUser(
      uid: testUid,
      email: 'newuser@example.com',
    );
    final mockAuth = MockFirebaseAuth(mockUser: mockUser);
    final fakeFirestore = FakeFirebaseFirestore();

    // -----------------------------------------------------------------------
    // 2️⃣  Pump the RegisterScreen with the fakes
    // -----------------------------------------------------------------------
    await pumpApp(
      tester,
      const RegisterScreen(),
      auth: mockAuth,
      firestore: fakeFirestore,
    );

    // -----------------------------------------------------------------------
    // 3️⃣  Fill the registration form
    // -----------------------------------------------------------------------
    const username = 'newstudent';
    const firstName = 'New';
    const lastName = 'Student';
    const email = 'newuser@example.com';
    const password = 'Password123!';
    const phone = '0123456789';

    await tester.enterText(find.byKey(const Key('register_username')), username);
    await tester.enterText(find.byKey(const Key('register_first_name')), firstName);
    await tester.enterText(find.byKey(const Key('register_last_name')), lastName);
    await tester.enterText(find.byKey(const Key('register_email')), email);
    await tester.enterText(find.byKey(const Key('register_password')), password);
    await tester.enterText(find.byKey(const Key('register_phone')), phone);

    // -----------------------------------------------------------------------
    // 4️⃣  Choose block = Bowlsant1
    // -----------------------------------------------------------------------
    await tester.ensureVisible(find.byKey(const Key('register_block')));
    await tester.tap(find.byKey(const Key('register_block')));
    await tester.pumpAndSettle(); // open the dropdown menu
    await tester.tap(find.text('Bowlsant1').last);
    await tester.pumpAndSettle(); // close the menu & rebuild

    // -----------------------------------------------------------------------
    // 5️⃣  Choose room = B1-01 (appears after block selection)
    // -----------------------------------------------------------------------
    await tester.ensureVisible(find.byKey(const Key('register_room')));
    await tester.tap(find.byKey(const Key('register_room')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('B1-01').last);
    await tester.pumpAndSettle();

    // -----------------------------------------------------------------------
    // 6️⃣  Submit the form
    // -----------------------------------------------------------------------
    await tester.ensureVisible(find.byKey(const Key('register_button')));
    await tester.tap(find.byKey(const Key('register_button')));
    await tester.pumpAndSettle(); // wait for async work, SnackBar & navigation

    // -----------------------------------------------------------------------
    // 7️⃣  Verify UI feedback
    // -----------------------------------------------------------------------
    expect(find.text('Registration successful!'), findsOneWidget,
        reason: 'A success SnackBar should be shown');

    // HomeScreen is pushed with pushReplacement, so it should now be in the tree
    expect(find.byType(HomeScreen), findsOneWidget,
        reason: 'After successful registration the user should be on the HomeScreen');

    // -----------------------------------------------------------------------
    // 8️⃣  Verify Firestore side‑effect
    // -----------------------------------------------------------------------
    final userDocs = await fakeFirestore
        .collection('users')
        .where('email', isEqualTo: email)
        .get();

    expect(userDocs.docs, hasLength(1),
        reason: 'A user document must be created in the "users" collection');

    final storedData = userDocs.docs.first.data();

    expect(storedData['uid'], testUid);
    expect(storedData['username'], username);
    expect(storedData['firstName'], firstName);
    expect(storedData['lastName'], lastName);
    expect(storedData['email'], email);
    expect(storedData['phone'], phone);
    expect(storedData['role'], 'student');
    expect(storedData['isActive'], true);
    expect(storedData['block'], 'Bowlsant1');
    expect(storedData['room'], 'B1-01');
  });
}
