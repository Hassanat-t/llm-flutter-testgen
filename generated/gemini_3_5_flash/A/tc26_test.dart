import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/home/home_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('Student tapping All Issues shows access restricted message',
      (WidgetTester tester) async {
    final fs = FakeFirebaseFirestore();
    await seedUser(fs, testStudent);

    await pumpApp(
      tester,
      const HomeScreen(),
      user: testStudent,
      firestore: fs,
    );

    final allIssuesButton = find.text('All Issues');
    expect(allIssuesButton, findsOneWidget);

    await tester.ensureVisible(allIssuesButton);
    await tester.tap(allIssuesButton);
    await tester.pumpAndSettle();

    expect(find.text('You do not have access to this feature'), findsOneWidget);
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
