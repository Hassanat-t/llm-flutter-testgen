import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/helpers/pump_app.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';

void main() {
  testWidgets('TC21 - Register: changing block updates room list',
      (WidgetTester tester) async {
    // --------------------------------------------------------------
    // 1. Set up fake Firestore with blocks and rooms data.
    // --------------------------------------------------------------
    final FakeFirebaseFirestore fs = FakeFirebaseFirestore();

    // Block Bowlsant1 with rooms B1-05, B1-06
    await fs.collection('blocks').doc('Bowlsant1').set({'name': 'Bowlsant1'});
    await fs
        .collection('blocks')
        .doc('Bowlsant1')
        .collection('rooms')
        .doc('B1-05')
        .set({'name': 'B1-05'});
    await fs
        .collection('blocks')
        .doc('Bowlsant1')
        .collection('rooms')
        .doc('B1-06')
        .set({'name': 'B1-06'});

    // Block Bowlsant2 with rooms B2-01, B2-02
    await fs.collection('blocks').doc('Bowlsant2').set({'name': 'Bowlsant2'});
    await fs
        .collection('blocks')
        .doc('Bowlsant2')
        .collection('rooms')
        .doc('B2-01')
        .set({'name': 'B2-01'});
    await fs
        .collection('blocks')
        .doc('Bowlsant2')
        .collection('rooms')
        .doc('B2-02')
        .set({'name': 'B2-02'});

    // --------------------------------------------------------------
    // 2. Pump the RegisterScreen (user is logged out).
    // --------------------------------------------------------------
    await pumpApp(tester, const RegisterScreen(), firestore: fs);
    await tester.pumpAndSettle();

    // --------------------------------------------------------------
    // 3. Select initial block Bowlsant1.
    // --------------------------------------------------------------
    final Finder blockDropdown = find.byKey(const Key('register_block'));
    await tester.ensureVisible(blockDropdown);
    await tester.tap(blockDropdown);
    await tester.pumpAndSettle();

    // Choose Bowlsant1 from the dropdown menu.
    await tester.tap(find.text('Bowlsant1').last);
    await tester.pumpAndSettle();

    // --------------------------------------------------------------
    // 4. Select a room B1-05 under Bowlsant1.
    // --------------------------------------------------------------
    final Finder roomDropdown = find.byKey(const Key('register_room'));
    await tester.ensureVisible(roomDropdown);
    await tester.tap(roomDropdown);
    await tester.pumpAndSettle();

    await tester.tap(find.text('B1-05').last);
    await tester.pumpAndSettle();

    // --------------------------------------------------------------
    // 5. Change block to Bowlsant2.
    // --------------------------------------------------------------
    await tester.tap(blockDropdown);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Bowlsant2').last);
    await tester.pumpAndSettle();

    // --------------------------------------------------------------
    // 6. Verify that the room selector now lists only Bowlsant2 rooms.
    // --------------------------------------------------------------
    // Open the room dropdown again.
    await tester.tap(roomDropdown);
    await tester.pumpAndSettle();

    // B1-05 (from Bowlsant1) should no longer be present.
    expect(find.text('B1-05'), findsNothing);

    // Rooms belonging to Bowlsant2 should be present.
    expect(find.text('B2-01'), findsOneWidget);
    expect(find.text('B2-02'), findsOneWidget);
  });
}
