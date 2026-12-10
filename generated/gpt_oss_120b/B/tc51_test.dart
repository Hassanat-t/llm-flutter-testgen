import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/admin/screen/create_staff.dart';

// Helpers from the project
import '../../../helpers/pump_app.dart';
// The ready‑made fake users (testStudent, testStaff, testAdmin)
import '../../../helpers/users.dart';

void main() {
  testWidgets('TC51 – Student sees access denied on Create Staff screen',
      (WidgetTester tester) async {
    // Arrange: pump the CreateStaff screen with a student user.
    // pumpApp wraps the widget in MaterialApp, provides a UserProvider
    // holding the supplied user and uses fake Firebase services.
    await pumpApp(tester, const CreateStaff(), user: testStudent);
    // Let any pending animations settle.
    await tester.pumpAndSettle();

    // Assert: the "Access Denied: Admins Only" message is displayed.
    expect(find.text('Access Denied: Admins Only'), findsOneWidget);
  });
}
