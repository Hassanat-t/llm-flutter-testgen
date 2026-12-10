import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/student/screen/change_room_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC47 - Submit empty room change form shows validation error and does not send request', (WidgetTester tester) async {
    final env = await pumpApp(
      tester,
      const ChangeRoomScreen(),
      user: testStudent,
    );

    final submitBtn = find.byKey(const Key('change_room_submit'));
    expect(submitBtn, findsOneWidget);

    await tester.ensureVisible(submitBtn);
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    // Verify validation error message is shown
    expect(
      find.byWidgetPredicate((widget) {
        if (widget is Text && widget.data != null) {
          final text = widget.data!.toLowerCase();
          return text.contains('please') ||
              text.contains('required') ||
              text.contains('enter') ||
              text.contains('select') ||
              text.contains('empty');
        }
        return false;
      }),
      findsAtLeastNWidgets(1),
    );

    // Verify no room change request document was created in firestore
    final requests = await env.firestore.collection('room_change_requests').get();
    expect(requests.docs.isEmpty, isTrue);
  });
}
