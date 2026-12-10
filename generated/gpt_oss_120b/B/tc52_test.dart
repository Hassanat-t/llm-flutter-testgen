import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/admin/screen/create_staff.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/users.dart'; // contains testAdmin (UserModel)

void main() {
  testWidgets(
    'TC52 – Create Staff shows required field errors when all fields are empty',
    (WidgetTester tester) async {
      // -------------------------------------------------
      // Arrange – admin user is already logged in
      // -------------------------------------------------
      await pumpApp(tester, const CreateStaff(), user: testAdmin);

      // -------------------------------------------------
      // Act – tap the "Create Staff" button without filling any fields
      // -------------------------------------------------
      await tester.tap(find.byKey(const Key('create_staff_button')));
      await tester.pumpAndSettle();

      // -------------------------------------------------
      // Assert – each validator error message is displayed,
      //           specifically the "Job Role is required" error.
      // -------------------------------------------------
      expect(find.text('Username is required'), findsOneWidget);
      expect(find.text('First Name is required'), findsOneWidget);
      expect(find.text('Last Name is required'), findsOneWidget);
      expect(find.text('Job Role is required'), findsOneWidget);
      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
      expect(find.text('Phone Number is required'), findsOneWidget);
    },
  );
}
