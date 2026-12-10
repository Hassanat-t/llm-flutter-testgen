import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/home/home_screen.dart';
import 'package:newhms/features/student/screen/profile_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC32 - Tapping profile icon in app bar navigates to Profile screen', (WidgetTester tester) async {
    await pumpApp(tester, const HomeScreen(), user: testStudent);

    Finder profileIcon = find.byIcon(Icons.person);
    if (!tester.any(profileIcon)) {
      profileIcon = find.byIcon(Icons.account_circle);
    }
    if (!tester.any(profileIcon)) {
      profileIcon = find.byIcon(Icons.person_outline);
    }

    expect(profileIcon, findsOneWidget);

    await tester.tap(profileIcon);
    await tester.pumpAndSettle();

    expect(find.byType(ProfileScreen), findsOneWidget);
  });
}
