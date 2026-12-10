import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/home/home_screen.dart';
import 'package:newhms/features/student/screen/hostel_fee.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC33 - Student navigates to Hostel Fee screen from Dashboard',
      (WidgetTester tester) async {
    await pumpApp(
      tester,
      const HomeScreen(),
      user: testStudent,
    );

    final hostelFeeFinder = find.text('Hostel\nFee');
    expect(hostelFeeFinder, findsOneWidget);

    await tester.ensureVisible(hostelFeeFinder);
    await tester.tap(hostelFeeFinder);
    await tester.pumpAndSettle();

    expect(find.byType(HostelFee), findsOneWidget);
  });
}
