import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/admin/screen/create_staff.dart';
import 'package:newhms/features/home/home_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC29 - Admin navigates to Create Staff screen from Dashboard',
      (WidgetTester tester) async {
    // Pump app with HomeScreen logged in as testAdmin
    await pumpApp(
      tester,
      const HomeScreen(),
      user: testAdmin,
    );
    await tester.pumpAndSettle();

    // Locate the "Create Staff" card
    final createStaffFinder = find.text('Create\nStaff');
    expect(createStaffFinder, findsOneWidget);

    // Scroll to and tap on "Create Staff"
    await tester.ensureVisible(createStaffFinder);
    await tester.tap(createStaffFinder);
    await tester.pumpAndSettle();

    // Verify navigation to CreateStaff screen
    expect(find.byType(CreateStaff), findsOneWidget);
  });
}
