import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import 'package:newhms/helpers/pump_app.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';

void main() {
  testWidgets(
    'TC18 – Register: show error when block and room are not selected',
    (WidgetTester tester) async {
      // ----------------------------------------------------------------------
      // Arrange – set up a fake Firebase environment and pump the RegisterScreen
      // ----------------------------------------------------------------------
      final mockAuth = MockFirebaseAuth();
      final fakeFirestore = FakeFirebaseFirestore();

      // pumpApp returns an environment object; we only need the screen to be
      // rendered, the auth/firestore instances are passed to avoid real calls.
      await pumpApp(
        tester,
        const RegisterScreen(),
        auth: mockAuth,
        firestore: fakeFirestore,
      );

      // ----------------------------------------------------------------------
      // Act – fill every required text field but leave block & room untouched
      // ----------------------------------------------------------------------
      await tester.enterText(
        find.byKey(const Key('register_username')),
        'testuser',
      );
      await tester.enterText(
        find.byKey(const Key('register_first_name')),
        'Test',
      );
      await tester.enterText(
        find.byKey(const Key('register_last_name')),
        'User',
      );
      await tester.enterText(
        find.byKey(const Key('register_email')),
        'test@example.com',
      );
      await tester.enterText(
        find.byKey(const Key('register_password')),
        'Password123',
      );
      await tester.enterText(
        find.byKey(const Key('register_phone')),
        '1234567890',
      );

      // The Register button may be off‑screen in a long form.
      await tester.ensureVisible(find.byKey(const Key('register_button')));
      await tester.tap(find.byKey(const Key('register_button')));

      // Let the UI process the tap and show the SnackBar.
      await tester.pumpAndSettle();

      // ----------------------------------------------------------------------
      // Assert – the expected SnackBar message is displayed
      // ----------------------------------------------------------------------
      expect(
        find.text('Please select both block and room'),
        findsOneWidget,
      );
    },
  );
}
