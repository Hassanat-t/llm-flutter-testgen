import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/student/screen/profile_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC49: Pre-fill student profile fields with current user data', (WidgetTester tester) async {
    await pumpApp(
      tester,
      const ProfileScreen(),
      user: testStudent,
    );

    // Allow the Future.delayed in ProfileScreen.initState to populate the text controllers
    await tester.pumpAndSettle();

    final usernameField = find.byKey(const Key('profile_username'));
    final phoneField = find.byKey(const Key('profile_phone'));
    final firstNameField = find.byKey(const Key('profile_first_name'));
    final lastNameField = find.byKey(const Key('profile_last_name'));

    expect(usernameField, findsOneWidget);
    expect(phoneField, findsOneWidget);
    expect(firstNameField, findsOneWidget);
    expect(lastNameField, findsOneWidget);

    expect(
      find.descendant(of: usernameField, matching: find.text(testStudent.username)),
      findsOneWidget,
    );

    if (testStudent.phoneNumber != null && testStudent.phoneNumber!.isNotEmpty) {
      expect(
        find.descendant(of: phoneField, matching: find.text(testStudent.phoneNumber!)),
        findsOneWidget,
      );
    }

    expect(
      find.descendant(of: firstNameField, matching: find.text(testStudent.firstName)),
      findsOneWidget,
    );

    expect(
      find.descendant(of: lastNameField, matching: find.text(testStudent.lastName)),
      findsOneWidget,
    );
  });
}
