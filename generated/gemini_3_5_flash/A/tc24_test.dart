import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/home/home_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC24 - Dashboard displays title, student first name, room number, and block number', (tester) async {
    final firestore = FakeFirebaseFirestore();
    await seedUser(firestore, testStudent);

    await pumpApp(
      tester,
      const HomeScreen(),
      user: testStudent,
      firestore: firestore,
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Dashboard'), findsWidgets);
    expect(find.textContaining(testStudent.firstName), findsWidgets);
    expect(find.textContaining(testStudent.room), findsWidgets);
    expect(find.textContaining(testStudent.block), findsWidgets);
  });
}
