import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/admin/screen/issue_details_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC55 - Shows "No issues found." when no issues exist', (WidgetTester tester) async {
    final fs = FakeFirebaseFirestore();
    await seedUser(fs, testStaff);

    await pumpApp(
      tester,
      const IssueScreen(),
      user: testStaff,
      firestore: fs,
    );

    await tester.pumpAndSettle();

    expect(find.text('No issues found.'), findsOneWidget);
  });
}
