# Week 1: make the Hostel app testable

This sets up the Hostel app so that widget tests (yours and the LLM-generated ones) can run without real Firebase. It doesn't change what the app does, and it leaves the known bugs alone because the experiment needs them.

## Run it (about 10 minutes)

```bash
cd Hostel-Management-system
git checkout -b test-setup              # so you can review/undo
python /path/to/week1/week1_setup.py .
flutter pub get
flutter test test/widget_test.dart      # 3 smoke tests should pass
git diff                                # review the changes
```

When the 3 smoke tests pass, commit and merge the branch. If anything fails, send me the full output.

## What changes

| Change | Why |
|---|---|
| `pubspec.yaml`: add `firebase_auth_mocks`, `fake_cloud_firestore` and `mock_exceptions` under dev_dependencies | Fake Firebase for tests (the versions match firebase_auth 5 and cloud_firestore 5) |
| New `lib/services/firebase_refs.dart`, with `FirebaseAuth.instance` replaced by `FirebaseRefs.auth` and `FirebaseFirestore.instance` by `FirebaseRefs.firestore` in 9 files | One switch: the app uses real Firebase, and tests point it at fakes. It also works when a screen navigates to another screen |
| Keys added to 21 text fields, 5 dropdowns and 6 buttons on 6 screens | Tests can find widgets reliably, e.g. `find.byKey(const Key('login_email'))` |
| `test/helpers/pump_app.dart` | `pumpApp()`, `seedUser()`, `authFor()`, and the test users `testStudent`, `testStaff` and `testAdmin` |
| `test/flutter_test_config.dart` | Stops google_fonts from downloading fonts during tests, since tests have no internet |
| `test/widget_test.dart` | Replaces the default counter test, which could never pass, with 3 smoke tests for the setup |

`lib/constants/firebase_constants.dart` is left alone because nothing uses those globals.

## Example test (the pattern the LLMs will follow)

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newhms/features/auth/screens/login_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('empty email shows error', (tester) async {
    await pumpApp(tester, const LoginScreen());
    await tester.tap(find.byKey(const Key('login_button')));
    await tester.pumpAndSettle();
    expect(find.text('Email is required'), findsOneWidget);
  });
}
```

## If something fails

- **pub get version conflict**: send me the message. The fix is usually one version number.
- **google_fonts error in a test**: tell me. The fallback is to bundle the Inter and Poppins font files in `assets/`.
- **The script prints `[FAIL] expected N ... found M`**: the file changed since I read it. Nothing was written to that file, so send me the message.

## Found while setting up (not fixed, on purpose)

**ProfileScreen crashes on its first frame.** Its four text controllers are `late` and are only created inside `Future.delayed`, but `build()` uses them straight away. When a user is already logged in, this throws `LateInitializationError`. In the app you may see a brief red screen. In tests, TC48–TC50 will fail for every model. You have two options:

- **Keep it.** It's a real bug that the tests expose, which is a good thing to report in the paper.
- **Fix it before the experiment** (create the controllers in `initState`). The Profile cases then measure the LLMs rather than this bug.

**Decision (23 Nov 2026): keep it.** TC48–TC50 are expected to fail. When you label results, tag those failures as "real app bug", not as model mistakes.
