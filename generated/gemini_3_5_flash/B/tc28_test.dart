import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/home/home_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC28 - Student tapping Create Staff shows access restriction message', (WidgetTester tester) async {
    await pumpApp(tester, const HomeScreen(), user: testStudent);

    final createStaffButton = find.text('Create\nStaff');
    await tester.ensureVisible(createStaffButton);
    await tester.tap(createStaffButton);
    await tester.pumpAndSettle();

    expect(find.text('You do not have access to this feature'), findsOneWidget);
  });
}
