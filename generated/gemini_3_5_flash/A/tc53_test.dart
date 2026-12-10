import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/admin/screen/create_staff.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('Create Staff shows invalid email error for improper email format', (WidgetTester tester) async {
    await pumpApp(tester, const CreateStaff(), user: testAdmin);

    await tester.enterText(find.byKey(const Key('staff_username')), 'john_doe');
    await tester.enterText(find.byKey(const Key('staff_first_name')), 'John');
    await tester.enterText(find.byKey(const Key('staff_last_name')), 'Doe');
    await tester.enterText(find.byKey(const Key('staff_job_role')), 'Cleaner');
    await tester.enterText(find.byKey(const Key('staff_email')), 'abc');
    await tester.enterText(find.byKey(const Key('staff_password')), 'Password123');
    await tester.enterText(find.byKey(const Key('staff_phone')), '1234567890');

    final submitButton = find.byKey(const Key('create_staff_button'));
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(find.text('Invalid email address'), findsOneWidget);
  });
}
