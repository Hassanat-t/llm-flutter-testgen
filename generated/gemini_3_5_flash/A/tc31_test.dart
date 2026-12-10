import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/home/home_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('Staff tapping Create Staff displays access restriction message', (WidgetTester tester) async {
    final fs = FakeFirebaseFirestore();
    await seedUser(fs, testStaff);

    await pumpApp(
      tester,
      const HomeScreen(),
      user: testStaff,
      firestore: fs,
    );

    final createStaffButton = find.text('Create Staff');
    expect(createStaffButton, findsOneWidget);

    await tester.ensureVisible(createStaffButton);
    await tester.tap(createStaffButton);
    await tester.pumpAndSettle();

    expect(find.text('You do not have access to this feature'), findsOneWidget);
  });
}
