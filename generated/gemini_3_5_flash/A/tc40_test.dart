import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/student/screen/raise_issue_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('Raise Issue screen displays student room B1-05 as text', (WidgetTester tester) async {
    final fs = FakeFirebaseFirestore();
    await seedUser(fs, testStudent);

    await pumpApp(
      tester,
      const RaiseIssueScreen(),
      user: testStudent,
      firestore: fs,
    );

    await tester.pumpAndSettle();

    expect(find.text('B1-05'), findsOneWidget);
  });
}
