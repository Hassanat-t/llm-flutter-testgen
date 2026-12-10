import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/home/home_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('Dashboard displays title, student first name, room no, and block no', (WidgetTester tester) async {
    await pumpApp(
      tester,
      const HomeScreen(),
      user: testStudent,
    );

    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.textContaining(testStudent.firstName), findsOneWidget);
    expect(find.textContaining(testStudent.room!), findsOneWidget);
    expect(find.textContaining(testStudent.block!), findsOneWidget);
  });
}
