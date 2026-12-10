import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/admin/screen/staff_display_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('Staff Members screen displays "No staff found." when no staff accounts exist', (WidgetTester tester) async {
    final fs = FakeFirebaseFirestore();
    await seedUser(fs, testAdmin);

    await pumpApp(
      tester,
      const StaffInfoScreen(),
      user: testAdmin,
      firestore: fs,
    );
    await tester.pumpAndSettle();

    expect(find.text('No staff found.'), findsOneWidget);
  });
}
