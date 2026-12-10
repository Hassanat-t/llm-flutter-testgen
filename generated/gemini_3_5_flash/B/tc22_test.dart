import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import 'package:newhms/features/home/home_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC22 - Successful registration navigates to Dashboard and creates user document', (WidgetTester tester) async {
    final env = await pumpApp(tester, const RegisterScreen());

    // Enter user details in text fields
    await tester.enterText(find.byKey(const Key('register_username')), 'johndoe');
    await tester.enterText(find.byKey(const Key('register_first_name')), 'John');
    await tester.enterText(find.byKey(const Key('register_last_name')), 'Doe');
    await tester.enterText(find.byKey(const Key('register_email')), 'john.doe@example.com');
    await tester.enterText(find.byKey(const Key('register_password')), 'password123');
    await tester.enterText(find.byKey(const Key('register_phone')), '1234567890');

    // Select Block 'Bowlsant1'
    await tester.ensureVisible(find.byKey(const Key('register_block')));
    await tester.tap(find.byKey(const Key('register_block')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bowlsant1').last);
    await tester.pumpAndSettle();

    // Select Room 'B1-01'
    await tester.ensureVisible(find.byKey(const Key('register_room')));
    await tester.tap(find.byKey(const Key('register_room')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('B1-01').last);
    await tester.pumpAndSettle();

    // Tap Register button
    await tester.ensureVisible(find.byKey(const Key('register_button')));
    await tester.tap(find.byKey(const Key('register_button')));
    await tester.pumpAndSettle();

    // Verify expected snackbar message and navigation to HomeScreen (Dashboard)
    expect(find.text("Registration successful!"), findsOneWidget);
    expect(find.byType(HomeScreen), findsOneWidget);

    // Verify document creation in Firestore users collection
    final usersSnapshot = await env.firestore.collection('users').get();
    expect(usersSnapshot.docs.length, equals(1));

    final userData = usersSnapshot.docs.first.data();
    expect(userData['username'], equals('johndoe'));
    expect(userData['email'], equals('john.doe@example.com'));
    expect(userData['block'], equals('Bowlsant1'));
    expect(userData['room'], equals('B1-01'));
    expect(userData['role'], equals('student'));
  });
}
