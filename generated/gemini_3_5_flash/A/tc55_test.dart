import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/admin/screen/issue_details_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC55 - All Issues shows "No issues found." when no issues exist', (WidgetTester tester) async {
    final firestore = FakeFirebaseFirestore();
    await seedUser(firestore, testStaff);

    await pumpApp(
      tester,
      const IssueScreen(),
      user: testStaff,
      firestore: firestore,
    );
    await tester.pumpAndSettle();

    expect(find.text('No issues found.'), findsOneWidget);
  });
}
