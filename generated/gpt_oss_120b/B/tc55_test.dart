import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:newhms/features/admin/screen/issue_details_screen.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/seed.dart';
import '../../../helpers/users.dart';

void main() {
  testWidgets(
    'TC55 - Staff sees "No issues found." when the issues collection is empty',
    (WidgetTester tester) async {
      // Arrange: create a fake Firestore and seed the staff user.
      final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();
      await seedUser(firestore, testStaff); // writes testStaff to 'users' collection

      // Act: pump the IssueScreen with the staff user and the empty Firestore.
      await pumpApp(
        tester,
        const IssueScreen(),
        user: testStaff,
        firestore: firestore,
      );

      // Let all async work (FutureBuilder) settle.
      await tester.pumpAndSettle();

      // Assert: the placeholder text for an empty list is shown.
      expect(find.text('No issues found.'), findsOneWidget);
    },
  );
}
