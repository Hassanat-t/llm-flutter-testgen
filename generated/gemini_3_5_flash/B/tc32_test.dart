import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/home/home_screen.dart';
import 'package:newhms/features/student/screen/profile_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC32 - Tapping the profile icon in app bar navigates to Profile screen', (WidgetTester tester) async {
    await pumpApp(tester, const HomeScreen(), user: testStudent);
    await tester.pumpAndSettle();

    final profileIcon = find.descendant(
      of: find.byType(AppBar),
      matching: find.byType(InkWell),
    );

    expect(profileIcon, findsOneWidget);

    await tester.tap(profileIcon);
    await tester.pumpAndSettle();

    expect(find.byType(ProfileScreen), findsOneWidget);
  });
}
