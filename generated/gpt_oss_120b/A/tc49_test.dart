import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/student/screen/profile_screen.dart';
import 'package:newhms/models/user_model.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/users.dart';
import '../../../helpers/seed_user.dart';

void main() {
  testWidgets('TC49 - Profile screen pre-fills student data', (WidgetTester tester) async {
    // Arrange: create a fake Firestore and seed the test student.
    final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();
    await seedUser(firestore, testStudent);

    // Act: pump the ProfileScreen with the logged‑in student.
    await pumpApp(
      tester,
      const ProfileScreen(),
      user: testStudent,
      firestore: firestore,
    );
    await tester.pumpAndSettle();

    // Assert: each field is pre‑filled with the student's data.
    final usernameFinder = find.byKey(const Key('profile_username'));
    final firstNameFinder = find.byKey(const Key('profile_first_name'));
    final lastNameFinder = find.byKey(const Key('profile_last_name'));
    final phoneFinder = find.byKey(const Key('profile_phone'));

    expect(usernameFinder, findsOneWidget);
    expect(firstNameFinder, findsOneWidget);
    expect(lastNameFinder, findsOneWidget);
    expect(phoneFinder, findsOneWidget);

    final TextFormField usernameField = tester.widget<TextFormField>(usernameFinder);
    final TextFormField firstNameField = tester.widget<TextFormField>(firstNameFinder);
    final TextFormField lastNameField = tester.widget<TextFormField>(lastNameFinder);
    final TextFormField phoneField = tester.widget<TextFormField>(phoneFinder);

    expect(usernameField.initialValue, testStudent.username);
    expect(firstNameField.initialValue, testStudent.firstName);
    expect(lastNameField.initialValue, testStudent.lastName);
    expect(phoneField.initialValue, testStudent.phone);
  });
}
