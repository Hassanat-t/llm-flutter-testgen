import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/helpers/pump_app.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import 'package:newhms/models/user_model.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:mock_exceptions/mock_exceptions.dart';
import 'package:firebase_auth/firebase_auth.dart';

void main() {
  testWidgets(
      'TC22 – Register creates a user document, shows success message and navigates to Dashboard',
      (WidgetTester tester) async {
    // -----------------------------------------------------------------------
    // Arrange – set up fake Firestore and a mock auth that succeeds.
    // -----------------------------------------------------------------------
    final FakeFirebaseFirestore fakeFs = FakeFirebaseFirestore();

    // authFor returns a MockFirebaseAuth that, when createUserWithEmailAndPassword
    // is called, yields a UserCredential whose user.uid matches testStudent.uid.
    final MockFirebaseAuth mockAuth = authFor(testStudent);

    // -----------------------------------------------------------------------
    // Act – pump the Register screen and fill the form.
    // -----------------------------------------------------------------------
    final env = await pumpApp(tester, const RegisterScreen(),
        auth: mockAuth, firestore: fakeFs);

    // Fill text fields.
    await tester.enterText(
        find.byKey(const Key('register_username')), 'newuser');
    await tester.enterText(
        find.byKey(const Key('register_first_name')), 'New');
    await tester.enterText(
        find.byKey(const Key('register_last_name')), 'User');
    await tester.enterText(
        find.byKey(const Key('register_email')), 'newuser@example.com');
    await tester.enterText(
        find.byKey(const Key('register_password')), 'Password123');
    await tester.enterText(
        find.byKey(const Key('register_phone')), '1234567890');

    // Select block.
    await tester.tap(find.byKey(const Key('register_block')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bowlsant1').last);
    await tester.pumpAndSettle();

    // Select room.
    await tester.tap(find.byKey(const Key('register_room')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('B1-01').last);
    await tester.pumpAndSettle();

    // Submit the form.
    await tester.ensureVisible(find.byKey(const Key('register_button')));
    await tester.tap(find.byKey(const Key('register_button')));
    await tester.pumpAndSettle();

    // -----------------------------------------------------------------------
    // Assert – success SnackBar, navigation, and Firestore document.
    // -----------------------------------------------------------------------
    // 1. Success message.
    expect(find.text('Registration successful!'), findsOneWidget);

    // 2. Navigation to Dashboard – the Dashboard screen contains a widget
    //    with the text 'Dashboard' (adjust if your app uses a different identifier).
    expect(find.text('Dashboard'), findsOneWidget);

    // 3. User document created in Firestore.
    final DocumentSnapshot<Map<String, dynamic>> snap = await fakeFs
        .collection('users')
        .doc(testStudent.uid)
        .get();

    expect(snap.exists, isTrue);
    final data = snap.data()!;
    expect(data['email'], 'newuser@example.com');
    expect(data['username'], 'newuser');
    expect(data['block'], 'Bowlsant1');
    expect(data['room'], 'B1-01');
  });
}
