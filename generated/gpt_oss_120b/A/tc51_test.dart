import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/admin/screen/create_staff.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/users.dart'; // contains testStudent, testStaff, testAdmin

void main() {
  testWidgets('TC51 - Student cannot access Create Staff screen', (WidgetTester tester) async {
    // Arrange: pump the CreateStaff screen with a student user.
    final env = await pumpApp(
      tester,
      const CreateStaff(),
      user: testStudent, // role: 'student'
    );

    // Allow any async UI work (e.g., provider checks) to complete.
    await tester.pumpAndSettle();

    // Assert: the access‑denied message is shown.
    expect(find.text('Access Denied: Admins Only'), findsOneWidget);
  });
}
