import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/admin/screen/create_staff.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC51 - Student opening Create Staff shows Access Denied: Admins Only', (WidgetTester tester) async {
    await pumpApp(tester, const CreateStaff(), user: testStudent);
    await tester.pumpAndSettle();

    expect(find.text('Access Denied: Admins Only'), findsOneWidget);
  });
}
