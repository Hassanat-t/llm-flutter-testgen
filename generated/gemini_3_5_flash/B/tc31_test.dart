import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/home/home_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC31 - Staff user tapping Create Staff shows access restriction message', (WidgetTester tester) async {
    await pumpApp(tester, const HomeScreen(), user: testStaff);

    final createStaffFinder = find.text('Create\nStaff');
    expect(createStaffFinder, findsOneWidget);

    await tester.ensureVisible(createStaffFinder);
    await tester.tap(createStaffFinder);
    await tester.pumpAndSettle();

    expect(find.text('You do not have access to this feature'), findsOneWidget);
  });
}
