import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:newhms/common/constants.dart';
import 'package:newhms/features/home/home_screen.dart';
import 'package:newhms/features/student/screen/profile_screen.dart';
import 'package:newhms/models/user_model.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/seed_data.dart'; // assumes a helper that provides `seedUser` and `testStudent`

void main() {
  testWidgets(
    'TC32 – Dashboard: tapping the profile icon navigates to the Profile screen',
    (WidgetTester tester) async {
      // ----------------------------------------------------------------------
      // Arrange – seed a user in the fake Firestore and pump the HomeScreen.
      // ----------------------------------------------------------------------
      final FakeFirebaseFirestore fs = FakeFirebaseFirestore();
      await seedUser(fs, testStudent); // testStudent is a ready‑made UserModel

      // pumpApp wraps the widget in MaterialApp, ScreenUtilInit, UserProvider, etc.
      await pumpApp(
        tester,
        const HomeScreen(),
        user: testStudent,
        firestore: fs,
      );

      // Verify that the dashboard is shown.
      expect(find.byType(HomeScreen), findsOneWidget);

      // ----------------------------------------------------------------------
      // Act – locate the profile icon in the AppBar and tap it.
      // ----------------------------------------------------------------------
      final Finder profileIconFinder = find.descendant(
        of: find.byType(AppBar),
        matching: find.byWidgetPredicate(
          (Widget widget) =>
              widget is SvgPicture &&
              widget.pictureProvider is AssetPicture &&
              (widget.pictureProvider as AssetPicture).assetName ==
                  AppConstants.profile,
        ),
      );

      expect(profileIconFinder, findsOneWidget,
          reason: 'The profile SVG should be present in the AppBar actions.');

      // Ensure the widget is visible (not strictly needed for AppBar, but kept for consistency).
      await tester.ensureVisible(profileIconFinder);
      await tester.tap(profileIconFinder);
      await tester.pumpAndSettle();

      // ----------------------------------------------------------------------
      // Assert – the ProfileScreen is now displayed.
      // ----------------------------------------------------------------------
      expect(find.byType(ProfileScreen), findsOneWidget,
          reason: 'Tapping the profile icon should navigate to ProfileScreen.');
    },
  );
}
