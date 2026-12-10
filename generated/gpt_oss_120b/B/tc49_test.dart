import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/student/screen/profile_screen.dart';
import 'package:newhms/features/auth/widgets/custom_text_field.dart';
import 'package:newhms/models/user_model.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC49 – Profile screen shows pre‑filled fields for a logged‑in student',
    (WidgetTester tester) async {
      // --------------------------------------------------------------
      // 1. Prepare a fake Firestore with the test student already stored.
      // --------------------------------------------------------------
      final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();
      await seedUser(firestore, testStudent); // testStudent is provided by helpers

      // --------------------------------------------------------------
      // 2. Pump the ProfileScreen with the student user already in the
      //    UserProvider. pumpApp returns the environment (auth, firestore,
      //    provider) but we only need the UI for this test.
      // --------------------------------------------------------------
      await pumpApp(
        tester,
        const ProfileScreen(),
        firestore: firestore,
        user: testStudent,
      );

      // Allow the delayed initState to run and the controllers to be set.
      await tester.pumpAndSettle();

      // --------------------------------------------------------------
      // 3. Locate the four editable fields by their keys.
      // --------------------------------------------------------------
      final Finder usernameField = find.byKey(const Key('profile_username'));
      final Finder phoneField = find.byKey(const Key('profile_phone'));
      final Finder firstNameField = find.byKey(const Key('profile_first_name'));
      final Finder lastNameField = find.byKey(const Key('profile_last_name'));

      // Ensure the widgets are present.
      expect(usernameField, findsOneWidget);
      expect(phoneField, findsOneWidget);
      expect(firstNameField, findsOneWidget);
      expect(lastNameField, findsOneWidget);

      // --------------------------------------------------------------
      // 4. Verify that each CustomTextField’s controller contains the
      //    expected initial value taken from the testStudent model.
      // --------------------------------------------------------------
      final CustomTextField usernameCustom =
          tester.widget<CustomTextField>(usernameField);
      final CustomTextField phoneCustom =
          tester.widget<CustomTextField>(phoneField);
      final CustomTextField firstNameCustom =
          tester.widget<CustomTextField>(firstNameField);
      final CustomTextField lastNameCustom =
          tester.widget<CustomTextField>(lastNameField);

      expect(usernameCustom.controller?.text, equals(testStudent.username));
      expect(phoneCustom.controller?.text,
          equals(testStudent.phoneNumber ?? ''));
      expect(firstNameCustom.controller?.text,
          equals(testStudent.firstName));
      expect(lastNameCustom.controller?.text,
          equals(testStudent.lastName));
    },
  );
}
