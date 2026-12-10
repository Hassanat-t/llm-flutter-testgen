import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/admin/screen/room_change_request_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('Staff can approve a pending room change request',
      (WidgetTester tester) async {
    await pumpApp(
      tester,
      const RoomChangeRequestScreen(),
      user: testStaff,
    );

    // Wait for the room change requests to load from future
    await tester.pumpAndSettle();

    // Verify requests are displayed
    expect(find.text('Alice Johnson'), findsOneWidget);

    // Find the first Approve button
    final approveButton = find.text('Approve').first;
    expect(approveButton, findsOneWidget);

    // Ensure the button is visible and tap it
    await tester.ensureVisible(approveButton);
    await tester.tap(approveButton);
    await tester.pumpAndSettle();

    // Verify approval status response snackbar is displayed
    expect(
      find.text('Request REQ_001 marked as Approved (Simulated)'),
      findsOneWidget,
    );
  });
}
