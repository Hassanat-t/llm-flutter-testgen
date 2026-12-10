import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/admin/screen/create_staff.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC52 - Create staff with empty fields shows validation errors including Job Role is required', (WidgetTester tester) async {
    await pumpApp(tester, const CreateStaff(), user: testAdmin);

    final createButton = find.byKey(const Key('create_staff_button'));
    await tester.ensureVisible(createButton);
    await tester.tap(createButton);
    await tester.pumpAndSettle();

    expect(find.text('Job Role is required'), findsOneWidget);
  });
}
