import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/admin/screen/issue_details_screen.dart';
import 'package:newhms/models/user_model.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/seed_user.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';

void main() {
  testWidgets('TC56 – Staff resolves an open issue and sees confirmation',
      (WidgetTester tester) async {
    // -----------------------------------------------------------------------
    // Arrange – create a fake Firestore with a staff user and one open issue.
    // -----------------------------------------------------------------------
    final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();

    // Seed the staff user (ready‑made testStaff from the test helpers).
    await seedUser(firestore, testStaff);

    // Add a single open issue to the 'issues' collection.
    await firestore.collection('issues').add({
      'title': 'Leaky faucet',
      'description': 'Water is leaking in the bathroom.',
      'status': 'open', // the app treats this as an unresolved issue
      'createdBy': testStaff.uid,
      // any other fields the UI expects can be added here
    });

    // -----------------------------------------------------------------------
    // Act – pump the All Issues screen as the staff user.
    // -----------------------------------------------------------------------
    // pumpApp wraps the screen in MaterialApp, ScreenUtilInit, UserProvider,
    // and injects the fake Firebase instances.
    await pumpApp(tester, const IssueScreen(), user: testStaff,
        firestore: firestore);
    // Let the UI settle after the initial async loads.
    await tester.pumpAndSettle();

    // -----------------------------------------------------------------------
    // Assert – the issue is displayed and can be resolved.
    // -----------------------------------------------------------------------
    // Find the Resolve button for the issue. The button text is assumed to be
    // exactly "Resolve" (as used throughout the app for similar actions).
    final Finder resolveButton = find.text('Resolve');

    // Ensure the button is visible (issues may be in a scrollable list).
    await tester.ensureVisible(resolveButton);
    await tester.pumpAndSettle();

    // Tap the Resolve button.
    await tester.tap(resolveButton);
    await tester.pumpAndSettle();

    // After the resolve action the app shows a SnackBar with the expected
    // confirmation message.
    expect(find.text('Issue marked as resolved'), findsOneWidget);
  });
}
