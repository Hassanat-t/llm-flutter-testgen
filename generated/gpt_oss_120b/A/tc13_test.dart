import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import '../../../helpers/pump_app.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';

void main() {
  testWidgets(
    'TC13 – Register screen shows "First Name is required" when First Name is empty',
    (WidgetTester tester) async {
      // Arrange: use a mock auth instance (no user is logged in)
      final mockAuth = MockFirebaseAuth();

      // Act: pump the RegisterScreen
      await pumpApp(tester, const RegisterScreen(), auth: mockAuth);

      // Fill all required fields except First Name
      await tester.enterText(
        find.byKey(const Key('register_username')),
        'testuser',
      );
      await tester.enterText(
        find.byKey(const Key('register_last_name')),
        'Doe',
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

      // Select a block from the dropdown
      await tester.tap(find.byKey(const Key('register_block')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bowlsant1').last);
      await tester.pumpAndSettle();

      // Select a room from the dropdown
      await tester.tap(find.byKey(const Key('register_room')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('B1-05').last);
      await tester.pumpAndSettle();

      // Submit the form
      await tester.ensureVisible(find.byKey(const Key('register_button')));
      await tester.tap(find.byKey(const Key('register_button')));
      await tester.pumpAndSettle();

      // Assert: validation error for missing First Name is shown
      expect(find.text('First Name is required'), findsOneWidget);
    },
  );
}
