How tests are set up in this project (the same for every test case):

- Generated tests are saved in test/generated/<model>/<variant>/. Import the shared helper with:
  import '../../../helpers/pump_app.dart';
  and screens with package imports, e.g. import 'package:newhms/features/auth/screens/login_screen.dart';
- Show a screen with: final env = await pumpApp(tester, const LoginScreen(), user: testStudent);
  pumpApp wraps the screen in MaterialApp, ScreenUtilInit (375 x 825) and a UserProvider holding `user`,
  and makes the whole app use fake Firebase. It returns env.auth (MockFirebaseAuth),
  env.firestore (FakeFirebaseFirestore) and env.provider (UserProvider).
  Optional named arguments: auth: (a MockFirebaseAuth), firestore: (a FakeFirebaseFirestore).
- Ready-made users: testStudent (role 'student', block 'Bowlsant1', room 'B1-05'), testStaff (role 'staff'),
  testAdmin (role 'admin'). Users are UserModel objects (package:newhms/models/user_model.dart).
- Data the screen loads when it opens must be seeded BEFORE pumpApp:
  final fs = FakeFirebaseFirestore(); await seedUser(fs, testAdmin); await pumpApp(tester, screen, firestore: fs);
  seedUser writes the user to the 'users' collection. Other collections: fs.collection('issues').add({...}).
- Login/registration: authFor(testStudent) returns a MockFirebaseAuth whose sign-in gives that user's uid.
  To make sign-in fail, use package:mock_exceptions:
  whenCalling(Invocation.method(#signInWithEmailAndPassword, null)).on(auth).thenThrow(FirebaseAuthException(code: 'wrong-password', message: 'Wrong password'));
- Keys: login_email, login_password, login_button; register_username, register_first_name, register_last_name,
  register_email, register_password, register_phone, register_block, register_room, register_button;
  profile_username, profile_phone, profile_first_name, profile_last_name, profile_update_button;
  raise_issue_type, raise_issue_comment, raise_issue_submit; change_room_block, change_room_room,
  change_room_reason, change_room_submit; staff_username, staff_first_name, staff_last_name, staff_job_role,
  staff_email, staff_password, staff_phone, create_staff_button. Use find.byKey(const Key('login_email')).
  Other widgets: find them by text or icon.
- Long forms go below the screen: call await tester.ensureVisible(finder) before tapping.
  After taps that start async work (Firebase, SnackBars, navigation) call await tester.pumpAndSettle().
