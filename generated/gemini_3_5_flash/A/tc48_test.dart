import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/student/screen/profile_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC48 - Profile displays full name, room number, and block number', (WidgetTester tester) async {
    final fs = FakeFirebaseFirestore();
    await seedUser(fs, testStudent);

    await pumpApp(
      tester,
      const ProfileScreen(),
      user: testStudent,
      firestore: fs,
    );
    await tester.pumpAndSettle();

    expect(find.textContaining(testStudent.firstName), findsOneWidget);
    expect(find.textContaining(testStudent.lastName), findsOneWidget);
    expect(find.textContaining('Room No - ${testStudent.room}'), findsOneWidget);
    expect(find.textContaining('Block No - ${testStudent.block}'), findsOneWidget);
  });
}
