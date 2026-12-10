import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/models/user_model.dart';
import 'package:newhms/features/student/screen/room_availability.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'TC37 – Room Availability screen shows the correct app‑bar title for a student',
    (WidgetTester tester) async {
      // Arrange – a ready‑made student user (role = student)
      final testStudent = UserModel(
        uid: 'student123',
        email: 'student@example.com',
        firstName: 'John',
        lastName: 'Doe',
        username: 'jdoe',
        role: 'student',
        isActive: true,
        block: 'Bowlsant1',
        room: 'B1-05',
        phoneNumber: '1234567890',
      );

      // Act – render the RoomAvailabilityScreen with the student logged in
      await pumpApp(tester, const RoomAvailabilityScreen(), user: testStudent);
      await tester.pumpAndSettle();

      // Assert – the app‑bar title must be exactly "Room Availabilities"
      expect(find.text('Room Availabilities'), findsOneWidget);
    },
  );
}
