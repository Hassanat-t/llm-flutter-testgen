import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import '../../../helpers/pump_app.dart';
import 'package:newhms/models/user_model.dart';
import 'package:newhms/features/staff/screens/create_staff_screen.dart';

void main() {
  testWidgets('TC51 - Student cannot access Create Staff screen', (WidgetTester tester) async {
    // Arrange: open the Create Staff screen as a student user.
    await pumpApp(tester, const CreateStaffScreen(), user: testStudent);
    await tester.pumpAndSettle();

    // Assert: the access‑denied message is displayed.
    expect(find.text('Access Denied: Admins Only'), findsOneWidget);
  });
}
