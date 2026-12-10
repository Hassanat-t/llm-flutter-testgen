import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/home/home_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC28 - Student tapping Create Staff shows access denied message',
      (WidgetTester tester) async {
    await pumpApp(tester, const HomeScreen(), user: testStudent);

    final createStaffWidget = find.text('Create Staff');
    expect(createStaffWidget, findsOneWidget);

    await tester.ensureVisible(createStaffWidget);
    await tester.tap(createStaffWidget);
    await tester.pumpAndSettle();

    expect(find.text('You do not have access to this feature'), findsOneWidget);
  });
}
