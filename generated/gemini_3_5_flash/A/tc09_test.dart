import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';
import 'package:newhms/features/auth/screens/register_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('TC09 - Tap Register link on Login screen navigates to Register screen', (WidgetTester tester) async {
    await pumpApp(tester, const LoginScreen());

    final registerLink = find.textContaining('Register');
    expect(registerLink, findsWidgets);

    await tester.ensureVisible(registerLink.last);
    await tester.tap(registerLink.last);
    await tester.pumpAndSettle();

    expect(find.byType(RegisterScreen), findsOneWidget);
    expect(find.text('Register your account'), findsOneWidget);
  });
}
