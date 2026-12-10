import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/student/screen/raise_issue_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC38 - Raise Issue screen shows required student information, issue fields, and submit button', (WidgetTester tester) async {
    await pumpApp(tester, const RaiseIssueScreen(), user: testStudent);
    await tester.pumpAndSettle();

    expect(find.textContaining('Room Number'), findsWidgets);
    expect(find.textContaining('Block Number'), findsWidgets);
    expect(find.textContaining('Your Email ID'), findsWidgets);
    expect(find.textContaining('Phone Number'), findsWidgets);
    expect(find.textContaining('Issue you are facing?'), findsWidgets);
    expect(find.textContaining('Comment'), findsWidgets);

    expect(find.byKey(const Key('raise_issue_type')), findsOneWidget);
    expect(find.byKey(const Key('raise_issue_comment')), findsOneWidget);
    expect(find.byKey(const Key('raise_issue_submit')), findsOneWidget);
  });
}
