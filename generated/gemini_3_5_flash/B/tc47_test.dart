import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/student/screen/change_room_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC47: Change Room - Leave fields empty and tap submit',
      (WidgetTester tester) async {
    final env = await pumpApp(
      tester,
      const ChangeRoomScreen(),
      user: testStudent,
    );

    final submitButton = find.byKey(const Key('change_room_submit'));
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    // Verify screen stays active and no request is added to Firestore
    expect(find.byType(ChangeRoomScreen), findsOneWidget);
    final roomRequests =
        await env.firestore.collection('room_change_requests').get();
    expect(roomRequests.docs.isEmpty, isTrue);
  });
}
