import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/dashboard/screens/dashboard_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC31 – Staff member cannot access Create Staff feature',
      (WidgetTester tester) async {
    // Arrange: render the Dashboard screen with a logged‑in staff user.
    // pumpApp returns an environment object; we only need the UI for this test.
    await pumpApp(tester, const DashboardScreen(), user: testStaff);

    // Act: locate and tap the "Create Staff" button.
    final createStaffButton = find.text('Create Staff');
    expect(createStaffButton, findsOneWidget,
        reason: 'Create Staff button should be present on the Dashboard.');
    await tester.tap(createStaffButton);
    await tester.pumpAndSettle();

    // Assert: the access‑denied message is shown.
    expect(find.text('You do not have access to this feature'), findsOneWidget,
        reason:
            'Staff users should see an error when trying to open the Create Staff screen.');
  });
}
