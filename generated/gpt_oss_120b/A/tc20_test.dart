import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import '../../../helpers/pump_app.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';

void main() {
  testWidgets(
    'TC20 – Register screen shows rooms B2-01 … B2-30 after selecting block Bowlsant2',
    (WidgetTester tester) async {
      // ----------------------------------------------------------------------
      // 1️⃣  Set up a fake Firestore with the expected rooms for Bowlsant2.
      // ----------------------------------------------------------------------
      final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();

      // Seed 30 rooms for block Bowlsant2 (room IDs B2-01 … B2-30).
      for (int i = 1; i <= 30; i++) {
        final String roomId = 'B2-${i.toString().padLeft(2, '0')}';
        await firestore.collection('rooms').add({
          'block': 'Bowlsant2',
          'room': roomId,
        });
      }

      // ----------------------------------------------------------------------
      // 2️⃣  Pump the RegisterScreen inside the test harness.
      // ----------------------------------------------------------------------
      await pumpApp(tester, const RegisterScreen(), firestore: firestore);
      await tester.pumpAndSettle();

      // ----------------------------------------------------------------------
      // 3️⃣  Select the block "Bowlsant2".
      // ----------------------------------------------------------------------
      final Finder blockField = find.byKey(const Key('register_block'));
      await tester.ensureVisible(blockField);
      await tester.tap(blockField);
      await tester.pumpAndSettle();

      // The block selector is a dropdown – tap the desired entry.
      final Finder bowlsant2Option = find.text('Bowlsant2').last;
      await tester.tap(bowlsant2Option);
      await tester.pumpAndSettle();

      // ----------------------------------------------------------------------
      // 4️⃣  Open the room selector.
      // ----------------------------------------------------------------------
      final Finder roomField = find.byKey(const Key('register_room'));
      await tester.ensureVisible(roomField);
      await tester.tap(roomField);
      await tester.pumpAndSettle();

      // ----------------------------------------------------------------------
      // 5️⃣  Verify that all 30 expected room options are present.
      // ----------------------------------------------------------------------
      for (int i = 1; i <= 30; i++) {
        final String expectedRoom = 'B2-${i.toString().padLeft(2, '0')}';
        expect(find.text(expectedRoom), findsOneWidget,
            reason: 'Room $expectedRoom should be listed for block Bowlsant2');
      }
    },
  );
}
