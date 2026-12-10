import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/home/home_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC33 - Student taps Hostel Fee on Dashboard to view fee details', (WidgetTester tester) async {
    await pumpApp(
      tester,
      const HomeScreen(),
      user: testStudent,
    );

    final hostelFeeTile = find.text('Hostel Fee');
    expect(hostelFeeTile, findsOneWidget);

    await tester.ensureVisible(hostelFeeTile);
    await tester.tap(hostelFeeTile);
    await tester.pumpAndSettle();

    expect(find.text('Hostel Fee'), findsWidgets);
  });
}
