import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore_mocks/cloud_firestore_mocks.dart';
import 'package:newhms/helpers/pump_app.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';
import 'package:newhms/models/user_model.dart';
import 'package:newhms/helpers/seed.dart';

void main() {
  testWidgets('TC04 – Student login navigates to Dashboard', (WidgetTester tester) async {
    // -------------------------------------------------------------------------
    // Arrange – set up fake Firestore with a student user and a mock Auth that
    // succeeds for that user.
    // -------------------------------------------------------------------------
    final FakeFirebaseFirestore fs = FakeFirebaseFirestore();
    await seedUser(fs, testStudent);               // writes testStudent to 'users'

    final auth = authFor(testStudent);             // MockFirebaseAuth that signs‑in testStudent

    // -------------------------------------------------------------------------
    // Act – pump the LoginScreen inside the test environment.
    // -------------------------------------------------------------------------
    await pumpApp(
      tester,
      const LoginScreen(),
      auth: auth,
      firestore: fs,
    );

    // Fill in the login form with the correct credentials.
    await tester.enterText(
      find.byKey(const Key('login_email')),
      testStudent.email,
    );
    await tester.enterText(
      find.byKey(const Key('login_password')),
      'correct-password', // the password used by authFor(testStudent)
    );

    // Submit the form.
    await tester.tap(find.byKey(const Key('login_button')));
    await tester.pumpAndSettle(); // wait for async work, navigation, SnackBars, etc.

    // -------------------------------------------------------------------------
    // Assert – the Dashboard screen should be displayed.
    // -------------------------------------------------------------------------
    // The Dashboard screen contains a widget with the text 'Dashboard'.
    expect(find.text('Dashboard'), findsOneWidget);
  });
}
