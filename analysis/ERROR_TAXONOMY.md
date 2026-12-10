# Error taxonomy (RQ3)

Why generated tests failed to compile or failed when run. Produced by [`scripts/taxonomy.py`](../scripts/taxonomy.py) from `results/results.csv`, and written row by row to [`error_taxonomy.csv`](error_taxonomy.csv).

> **Status: final numbers (10 Dec 2026),** all 240 runs, after the test helper fix described in the README. 134 rows fail: gpt-oss 95 (58 compile errors, 37 run-time failures) and Gemini 39 (4 compile errors, 35 run-time failures). The author still needs to review the categories.

## Method

- Each `compile_error` or `failed` row gets exactly one category, based on its first error.
- Compile errors are classified by rules on the compiler message.
- A few run-time failures need a judgement about the app, for example "is this text really on the screen?" or "is this a known bug?". These were checked by hand against the app source (commit 83ca5da) and are listed in `OVERRIDES` in the script, each with its reason.
- For R4 ("No element"), a likely cause is guessed from patterns in the test code. These guesses were not confirmed by stepping through each test.
- The author should review the categories, like the correct/weak/wrong labels.

## Categories

| Code | Category |
|---|---|
| C1 | Imports a helper file that does not exist |
| C2 | Wrong import path for the real helper |
| C3 | Invented app API (model fields, constructors, methods) |
| C4 | Dart type / null-safety / const error |
| C5 | Missing import or undefined name |
| C6 | Flutter API misuse |
| R1 | Real app bug exposed (known bug); the test is right and the app is wrong |
| R2 | Real app bug exposed (newly found by the tests, not on the known-bug list) |
| R3 | Wrong guess about UI text, icon or data |
| R4 | Tapped or typed into a widget that wasn't found |
| R5 | List items not built (lazy/off-screen list) |
| R6 | Simulated failure did not trigger |
| R7 | Layout overflow at the test screen size |
| R9 | Expected result not reached (other) |
| H1 | Test harness limitation, not the model's fault (none left after the 10 Dec fix) |

## Findings

1. **gpt-oss's compile errors are mostly invented imports.** 47 of its 58 compile errors come from importing files that don't exist (C1, 42) or importing the real helper from the wrong place (C2, 5). The prompt names the helper's path, and the model still imports helper files it made up (`users.dart`, `seed_user.dart`, `seed.dart`, …). Gemini has none of these.
2. **Seeing the source code stops wrong guesses about the UI.** All 13 R3 failures are prompt A (no source). Without the code, models guess labels like "All Issues", but the tile text has a line break ("All\nIssues"). They also guess "Room Availability" for the title "Room Availabilities", and pick the wrong icons. Prompt B has none.
3. **Dropdowns are the most common run-time problem.** 21 failures involve dropdowns: typing into a dropdown as if it were a text field (7), tapping an option that wasn't found (11), and options in a long list that were never built (R5, 3).
4. **16 failures are real app bugs caught (R1).** These tests behaved correctly:
   - the "Passwordid required" typo (4 failures, **all prompt A**; with the source, models copied the typo instead)
   - the Profile screen `LateInitializationError` (9)
   - the hardcoded `staff@gmail.com` (3)
5. **The tests found a bug that wasn't known before (R2).** The Change Room screen has no validators, so submitting it empty shows no error (TC47). Two generated tests (gpt-oss B, Gemini A) failed because of it. **The author decided on 6 Dec 2026 to count these as real app bugs exposed.** The bug is left unfixed, like the known ones.
6. **One category is now empty.** Before the helper fix, three TC54 tests (gpt-oss A, Gemini A, Gemini B) failed because of the test helper, not the model (category H1, "Test harness limitation"). After the fix they pass, so no failing row is H1. See `results/before_harness_fix/CHANGES.md`.

(Counts: all 240 runs, re-checked 10 Dec 2026.)
