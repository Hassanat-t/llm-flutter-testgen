import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/home/home_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC27 - Student tapping Staff Members shows access restricted message', (WidgetTester tester) async {
    await pumpApp(
      tester,
      const HomeScreen(),
      user: testStudent,
    );

    final staffMembersButton = find.text('Staff Members');
    expect(staffMembersButton, findsOneWidget);

    await tester.ensureVisible(staffMembersButton);
    await tester.tap(staffMembersButton);
    await tester.pumpAndSettle();

    expect(find.text('You do not have access to this feature'), findsOneWidget);
  });
}
