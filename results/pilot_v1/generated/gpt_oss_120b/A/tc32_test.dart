import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../../helpers/pump_app.dart';
import 'package:newhms/features/dashboard/screens/dashboard_screen.dart';
import 'package:newhms/models/user_model.dart';

void main() {
  testWidgets('TC32 – Dashboard: tapping profile icon navigates to Profile screen',
      (WidgetTester tester) async {
    // Preconditions: a logged‑in user (any role). Use the ready‑made testStudent.
    await pumpApp(tester, const DashboardScreen(), user: testStudent);

    // Find the profile icon in the app bar. The app uses an IconButton with Icons.person.
    final Finder profileIcon = find.byIcon(Icons.person);
    expect(profileIcon, findsOneWidget,
        reason: 'Profile icon should be present in the Dashboard app bar');

    // Ensure the icon is visible (in case the app bar scrolls) and tap it.
    await tester.ensureVisible(profileIcon);
    await tester.tap(profileIcon);
    await tester.pumpAndSettle();

    // Expected result: the Profile screen is shown.
    // The Profile screen contains a widget keyed 'profile_username'.
    final Finder profileUsernameField = find.byKey(const Key('profile_username'));
    expect(profileUsernameField, findsOneWidget,
        reason: 'After tapping the profile icon the Profile screen should appear');
  });
}
