import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/home/home_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC27 - Tap Staff Members as Student shows access denied snackbar',
      (WidgetTester tester) async {
    await pumpApp(
      tester,
      const HomeScreen(),
      user: testStudent,
    );

    final staffMembersCard = find.text('Staff\nMembers');
    expect(staffMembersCard, findsOneWidget);

    await tester.ensureVisible(staffMembersCard);
    await tester.tap(staffMembersCard);
    await tester.pumpAndSettle();

    expect(find.text('You do not have access to this feature'), findsOneWidget);
  });
}
