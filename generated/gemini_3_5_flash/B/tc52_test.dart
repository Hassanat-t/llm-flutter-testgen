import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/admin/screen/create_staff.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC52 - Create Staff with empty fields displays required validation errors', (WidgetTester tester) async {
    await pumpApp(
      tester,
      const CreateStaff(),
      user: testAdmin,
    );

    final createButton = find.byKey(const Key('create_staff_button'));
    await tester.ensureVisible(createButton);
    await tester.tap(createButton);
    await tester.pumpAndSettle();

    expect(find.text('Job Role is required'), findsOneWidget);
    expect(find.text('Username is required'), findsOneWidget);
    expect(find.text('First Name is required'), findsOneWidget);
    expect(find.text('Last Name is required'), findsOneWidget);
    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
    expect(find.text('Phone Number is required'), findsOneWidget);
  });
}
