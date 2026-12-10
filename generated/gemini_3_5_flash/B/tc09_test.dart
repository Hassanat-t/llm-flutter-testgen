import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC09 - Tap Register link navigates to Register screen', (WidgetTester tester) async {
    await pumpApp(tester, const LoginScreen());

    final registerLink = find.text('Register');
    expect(registerLink, findsOneWidget);

    await tester.ensureVisible(registerLink);
    await tester.tap(registerLink);
    await tester.pumpAndSettle();

    expect(find.text('Register your account'), findsOneWidget);
  });
}
