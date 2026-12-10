import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/admin/screen/room_change_request_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('shows "No change room requests found" when no requests exist', (WidgetTester tester) async {
    await pumpApp(
      tester,
      const RoomChangeRequestScreen(),
      user: testStaff,
    );

    await tester.pumpAndSettle();

    expect(find.text('No change room requests found'), findsOneWidget);
  });
}
