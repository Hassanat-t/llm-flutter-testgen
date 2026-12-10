import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:newhms/models/user_model.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';
import 'package:newhms/features/home/home_screen.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/seed_user.dart';
import '../../../helpers/test_users.dart';

void main() {
  testWidgets('TC04 – Student can log in with correct credentials and is taken to Dashboard',
      (WidgetTester tester) async {
    // -----------------------------------------------------------------------
    // 1️⃣  Prepare fake Firebase instances and seed the Firestore with a
    //     student user record.
    // -----------------------------------------------------------------------
    final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();
    // `testStudent` is a ready‑made UserModel (role: student, block: Bowlsant1,
    // room: B1-05). The helper writes it to the 'users' collection.
    await seedUser(firestore, testStudent);

    // -----------------------------------------------------------------------
    // 2️⃣  Create a MockFirebaseAuth that will succeed when signInWithEmailAndPassword
    //     is called. The mock user must have the same uid as the seeded record.
    // -----------------------------------------------------------------------
    final mockUser = MockUser(
      uid: testStudent.uid,
      email: testStudent.email,
      displayName: '${testStudent.firstName} ${testStudent.lastName}',
    );
    final MockFirebaseAuth auth = MockFirebaseAuth(mockUser: mockUser);

    // -----------------------------------------------------------------------
    // 3️⃣  Pump the LoginScreen inside the test harness.  pumpApp wraps the
    //     widget in MaterialApp, ScreenUtilInit and a UserProvider that already
    //     holds the testStudent (so the provider is ready for the navigation
    //     logic that depends on it).
    // -----------------------------------------------------------------------
    await pumpApp(
      tester,
      const LoginScreen(),
      user: testStudent,
      auth: auth,
      firestore: firestore,
    );

    // -----------------------------------------------------------------------
    // 4️⃣  Fill in the email and password fields.
    // -----------------------------------------------------------------------
    const emailKey = Key('login_email');
    const passwordKey = Key('login_password');
    const loginButtonKey = Key('login_button');

    await tester.enterText(find.byKey(emailKey), testStudent.email);
    await tester.enterText(find.byKey(passwordKey), 'any‑valid‑password');

    // -----------------------------------------------------------------------
    // 5️⃣  Tap the login button and wait for all async work (Firebase calls,
    //     provider update, navigation) to settle.
    // -----------------------------------------------------------------------
    await tester.tap(find.byKey(loginButtonKey));
    await tester.pumpAndSettle();

    // -----------------------------------------------------------------------
    // 6️⃣  Verify that the HomeScreen (Dashboard) is now displayed.
    // -----------------------------------------------------------------------
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
