import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:newhms/features/admin/screen/create_staff.dart';
import 'package:newhms/models/user_model.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/seed.dart';
import '../../../helpers/fake_user.dart';

void main() {
  testWidgets(
    'TC52 – Create Staff shows required errors when all fields are empty',
    (WidgetTester tester) async {
      // ----------------------------------------------------------------------
      // Arrange – prepare a fake Firestore with an admin user already stored.
      // ----------------------------------------------------------------------
      final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();
      await seedUser(firestore, testAdmin); // testAdmin is a ready‑made admin user.

      // ----------------------------------------------------------------------
      // Act – pump the CreateStaff screen as the logged‑in admin.
      // ----------------------------------------------------------------------
      await pumpApp(
        tester,
        const CreateStaff(),
        user: testAdmin,
        firestore: firestore,
      );

      // The button may be off‑screen in some layouts; make sure it is visible.
      final Finder createButton = find.byKey(const Key('create_staff_button'));
      await tester.ensureVisible(createButton);
      await tester.tap(createButton);
      await tester.pumpAndSettle();

      // ----------------------------------------------------------------------
      // Assert – required field error messages are displayed.
      // ----------------------------------------------------------------------
      expect(find.text('Job Role is required'), findsOneWidget);

      // (Optional) verify that the other required‑field messages also appear.
      expect(find.text('Username is required'), findsOneWidget);
      expect(find.text('First name is required'), findsOneWidget);
      expect(find.text('Last name is required'), findsOneWidget);
      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
      expect(find.text('Phone is required'), findsOneWidget);
    },
  );
}
