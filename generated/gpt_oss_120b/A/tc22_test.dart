/// test/generated/register/tc22_register_success_test.dart
///
/// Test case TC22 – Register screen:
///   * Fill all fields with valid data,
///   * select block "Bowlsant1" and room "B1-01",
///   * tap Register,
///   * expect a success SnackBar,
///   * expect navigation to the Dashboard (HomeScreen),
///   * expect a user document in Firestore.
///
/// The test uses only the packages that are available in the project:
///   * flutter_test
///   * fake_cloud_firestore
///   * firebase_auth_mocks
///   * mock_exceptions (not needed here)
///   * the shared pump_app helper.
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import 'package:newhms/features/home/home_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC22 – Register creates user, shows success and navigates',
      (WidgetTester tester) async {
    // -----------------------------------------------------------------------
    // Arrange – set up fake Firebase services.
    // -----------------------------------------------------------------------
    final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();
    final MockFirebaseAuth auth = MockFirebaseAuth();

    // Pump the RegisterScreen inside the test harness.
    final env = await pumpApp(
      tester,
      const RegisterScreen(),
      auth: auth,
      firestore: firestore,
    );

    // -----------------------------------------------------------------------
    // Act – fill the registration form.
    // -----------------------------------------------------------------------
    const String testEmail = 'newstudent@example.com';
    const String testPassword = 'Password123!';
    const String testUsername = 'newstudent';
    const String testFirstName = 'New';
    const String testLastName = 'Student';
    const String testPhone = '1234567890';
    const String testBlock = 'Bowlsant1';
    const String testRoom = 'B1-01';

    // Helper to ensure a field is visible before interacting.
    Future<void> _enterText(Key key, String text) async {
      final finder = find.byKey(key);
      await tester.ensureVisible(finder);
      await tester.enterText(finder, text);
      await tester.pumpAndSettle();
    }

    await _enterText(const Key('register_username'), testUsername);
    await _enterText(const Key('register_first_name'), testFirstName);
    await _enterText(const Key('register_last_name'), testLastName);
    await _enterText(const Key('register_email'), testEmail);
    await _enterText(const Key('register_password'), testPassword);
    await _enterText(const Key('register_phone'), testPhone);

    // Select block.
    await tester.ensureVisible(find.byKey(const Key('register_block')));
    await tester.tap(find.byKey(const Key('register_block')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(testBlock).last);
    await tester.pumpAndSettle();

    // Select room.
    await tester.ensureVisible(find.byKey(const Key('register_room')));
    await tester.tap(find.byKey(const Key('register_room')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(testRoom).last);
    await tester.pumpAndSettle();

    // Submit the form.
    await tester.ensureVisible(find.byKey(const Key('register_button')));
    await tester.tap(find.byKey(const Key('register_button')));
    await tester.pumpAndSettle();

    // -----------------------------------------------------------------------
    // Assert – success message, navigation, and Firestore document.
    // -----------------------------------------------------------------------
    // 1. SnackBar with success text.
    expect(find.text('Registration successful!'), findsOneWidget);

    // 2. Navigation to the Dashboard (HomeScreen).
    expect(find.byType(HomeScreen), findsOneWidget);

    // 3. A user document exists in Firestore with the supplied email.
    final querySnapshot = await env.firestore
        .collection('users')
        .where('email', isEqualTo: testEmail)
        .get();
    expect(querySnapshot.docs, isNotEmpty);
    final userData = querySnapshot.docs.first.data();
    expect(userData['username'], testUsername);
    expect(userData['firstName'], testFirstName);
    expect(userData['lastName'], testLastName);
    expect(userData['phone'], testPhone);
    expect(userData['block'], testBlock);
    expect(userData['room'], testRoom);
  });
}
