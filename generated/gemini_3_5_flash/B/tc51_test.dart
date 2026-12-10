import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/admin/screen/create_staff.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('Create Staff screen displays Access Denied when opened by a student', (WidgetTester tester) async {
    await pumpApp(
      tester,
      const CreateStaff(),
      user: testStudent,
    );

    await tester.pumpAndSettle();

    expect(find.text('Access Denied: Admins Only'), findsOneWidget);
  });
}
