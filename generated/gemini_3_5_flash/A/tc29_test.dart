import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/admin/screen/create_staff.dart';
import 'package:newhms/features/home/home_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC29 - Tap Create Staff takes user to Create Staff screen', (WidgetTester tester) async {
    await pumpApp(tester, const HomeScreen(), user: testAdmin);
    await tester.pumpAndSettle();

    final createStaffFinder = find.text('Create Staff');
    expect(createStaffFinder, findsOneWidget);

    await tester.ensureVisible(createStaffFinder);
    await tester.tap(createStaffFinder);
    await tester.pumpAndSettle();

    expect(find.byType(CreateStaff), findsOneWidget);
  });
}
