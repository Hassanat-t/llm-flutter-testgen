import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/helpers/pump_app.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import 'package:cloud_firestore_mocks/cloud_firestore_mocks.dart';

void main() {
  testWidgets('TC21: Changing block updates room selector', (WidgetTester tester) async {
    // -----------------------------------------------------------------------
    // 1️⃣  Seed fake Firestore with rooms for two different blocks.
    // -----------------------------------------------------------------------
    final fs = FakeFirebaseFirestore();

    // Rooms belonging to Bowlsant1
    await fs.collection('rooms').add({'block': 'Bowlsant1', 'room': 'B1-05'});
    await fs.collection('rooms').add({'block': 'Bowlsant1', 'room': 'B1-06'});

    // Rooms belonging to Bowlsant2
    await fs.collection('rooms').add({'block': 'Bowlsant2', 'room': 'B2-01'});
    await fs.collection('rooms').add({'block': 'Bowlsant2', 'room': 'B2-02'});

    // -----------------------------------------------------------------------
    // 2️⃣  Show the Register screen (no logged‑in user).
    // -----------------------------------------------------------------------
    await pumpApp(tester, const RegisterScreen(), firestore: fs);

    // -----------------------------------------------------------------------
    // 3️⃣  Select block Bowlsant1.
    // -----------------------------------------------------------------------
    final blockFinder = find.byKey(const Key('register_block'));
    await tester.ensureVisible(blockFinder);
    await tester.tap(blockFinder);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Bowlsant1').last);
    await tester.pumpAndSettle();

    // -----------------------------------------------------------------------
    // 4️⃣  Select room B1-05 (a room that belongs to Bowlsant1).
    // -----------------------------------------------------------------------
    final roomFinder = find.byKey(const Key('register_room'));
    await tester.ensureVisible(roomFinder);
    await tester.tap(roomFinder);
    await tester.pumpAndSettle();

    await tester.tap(find.text('B1-05').last);
    await tester.pumpAndSettle();

    // -----------------------------------------------------------------------
    // 5️⃣  Change the block to Bowlsant2.
    // -----------------------------------------------------------------------
    await tester.ensureVisible(blockFinder);
    await tester.tap(blockFinder);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Bowlsant2').last);
    await tester.pumpAndSettle();

    // -----------------------------------------------------------------------
    // 6️⃣  Re‑open the room selector and verify it now lists only Bowlsant2 rooms.
    // -----------------------------------------------------------------------
    await tester.ensureVisible(roomFinder);
    await tester.tap(roomFinder);
    await tester.pumpAndSettle();

    // Expected rooms for Bowlsant2 are present.
    expect(find.text('B2-01'), findsOneWidget);
    expect(find.text('B2-02'), findsOneWidget);

    // Rooms from Bowlsant1 must no longer be shown.
    expect(find.text('B1-05'), findsNothing);
    expect(find.text('B1-06'), findsNothing);
  });
}
