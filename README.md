# Can LLMs Write Useful Tests for a Flutter App?

**Status: all 240 runs done and analysed (December 2026).** Results are below.

This study measures how well large language models (LLMs) turn plain-English manual test cases into automated Flutter widget tests, using a real Flutter + Firebase app: the [Hostel Management System](https://github.com/Hassanat-t/Hostel-Management-system).

## Research questions

- **RQ1:** How often does LLM-generated test code compile?
- **RQ2:** How often do the generated tests pass, and how many of the passing tests actually check the expected behaviour?
- **RQ3:** What kinds of mistakes do LLMs make when writing Flutter tests?
- **RQ4:** Do the generated tests catch real bugs?

## Method

- **App under test:** Hostel Management System (Flutter, Firebase Auth, Cloud Firestore, Provider), with 11 screens and 3 user roles.
- **Test cases:** 60 manual test cases written from the app's real screens and messages ([`test_cases.csv`](test_cases.csv)), covering validation, navigation, display, access control, data and error handling.
- **Models:** two LLMs, one commercial and one open, called at temperature 0 through OpenAI-compatible endpoints on free tiers:
  - commercial: Google `gemini-3.5-flash` (Gemini API), `max_tokens` 16000
  - open-weight: `openai/gpt-oss-120b` on Groq, `max_tokens` 8000. This is OpenAI's open-weight model, not one of the paid ChatGPT/GPT-4 models.

  Both are "thinking" models, so replies may vary slightly even at temperature 0.
- **Prompts:** variant A gives the test case only; variant B gives the test case plus the screen's source code ([`prompts/`](prompts)). Both share the same project description ([`prompts/project_context.md`](prompts/project_context.md)): how to pump a screen with fake Firebase, the widget keys, each screen's class name and import path, and the test packages that are installed.
- **Measurement:** each generated test is run with `flutter test` and classified as compile error, failed or passed. Passing tests are then reviewed by hand and labelled correct, weak or wrong. For RQ4, the correct tests are rerun against versions of the app with deliberately introduced bugs.
- **Known bugs left in on purpose:** the app's existing bugs are not fixed before generation. These include the "Passwordid required" typo, the hardcoded room and staff email, and a Profile screen crash on first frame (`late` controllers created after `Future.delayed`). Failures in TC48–TC50 caused by the Profile crash are reported separately as "real app bug exposed", not as model errors. **One more bug was found by the generated tests themselves:** the Change Room screen has no form validation, so submitting it empty shows no error (TC47). It wasn't on the known-bug list before the study. It is left unfixed too, and those failures are counted as "real app bug exposed (newly found)" (author's decision, 6 Dec 2026).

### Changes during the study

- **Models (24 Nov 2026):** the original plan used `gpt-4o` and `llama-3.3-70b-versatile`. The author had no paid OpenAI API access, `gemini-2.5-flash` was no longer available to new API users, and Groq had stopped serving Llama 3.3 70B. They were replaced by the two models above before any results were kept.
- **Pilot run and prompt fix (24 Nov 2026):** a first run (89 of 240 generations, kept in [`results/pilot_v1/`](results/pilot_v1)) showed that the shared project description gave the class name and import path only for the Login screen, and did not list the installed fake-Firebase packages. Under variant A, models had to guess names that can't be guessed (e.g. the Dashboard screen is `HomeScreen` in `features/home/`), and 22 of 33 non-Login tests failed to compile, against 4 of 18 Login tests. That measured knowledge of file paths, not understanding of the test case. The screen table and the package imports were added to the description shared by both variants, and every case was regenerated. The pilot is not used in the results.
- **Test cases TC40 and TC41 corrected (25 Nov 2026, before either was generated in the main run):** they asked the tester to clear Room Number / Block Number on Raise Issue and expected "Room Number is required" / "Block is required". In the app those are read-only text showing the student's profile, and those validators are commented out, so the cases described behaviour the app does not have. They now check that the student's own room (B1-05) and block (Bowlsant1) are shown read-only (category changed from validation to display). An automated check found no other case whose quoted text is missing from the live code.
- **Harness fixes**, made before or during the pilot and applied with no new model calls (`run.py --retest`): dry runs write to a separate folder; read timeouts are retried; the recorded error is the real exception, not "Test failed"; daily free-tier quotas stop that model for the day, not count as errors; a User-Agent header is sent, which Groq's firewall requires; and on Windows the per-test time limit now kills the whole Flutter process tree, which it didn't before.
- **Test helper fix (10 Dec 2026, after all 240 tests were generated):** `pumpApp` used to show the screen as the app's only page (`MaterialApp(home: screen)`). The Create Staff screen closes itself after success (`Navigator.pop`), which left no page to show its "Staff account created successfully" message. As a result, TC54 failed for three models whose tests were correct. `pumpApp` now opens the screen on top of an empty page, as it sits on top of the dashboard in the real app. The exceptions are the Login screen and the dashboard itself: they are first pages in the real app, so they are still opened alone. (A first version of the fix put an empty page under every screen. That gave the dashboard a back arrow it never has in the real app, and changed the failure reason of one test, TC32 Gemini B. So the Login and dashboard cases, TC01–TC09 and TC25–TC33, were re-run again with the final version.) The fix is app commit `75af49d` on the `test-setup` branch. The prompt's description of `pumpApp` is still accurate, so no tests were regenerated. All 240 saved tests were re-run with `run.py --retest` (no model calls). Results from before the fix are kept in `results/before_harness_fix/`, and every outcome that changed is listed there in `CHANGES.md`.
- **Timing columns** (`gen_seconds`, `run_seconds`) are wall-clock times. Runs happened in daily batches on a laptop that sometimes went into standby, so some times include sleep. Timings are not used as results.

## Results

240 tests were generated: 60 test cases × 2 models × 2 prompts, one generation each. All numbers below come from the files in [`results/`](results) and [`analysis/`](analysis), and the charts are drawn from them by [`scripts/charts.py`](scripts/charts.py).

![Outcome of the 60 generated tests per model and prompt](analysis/chart_outcomes.svg)

### RQ1 and RQ2: does it compile, does it pass, does it check the right thing?

| Model | Prompt | Compiled | Passed | Correct | Weak | Wrong |
|---|---|---|---|---|---|---|
| Gemini 3.5 Flash | A: test case only | 56 (93%) | 29 (48%) | 23 | 6 | 0 |
| Gemini 3.5 Flash | B: + source code | 60 (100%) | 52 (87%) | 45 | 7 | 0 |
| gpt-oss-120b | A: test case only | 32 (53%) | 11 (18%) | 11 | 0 | 0 |
| gpt-oss-120b | B: + source code | 30 (50%) | 14 (23%) | 12 | 0 | 2 |

Each row is out of 60 tests. Correct, weak and wrong are hand labels given to the passing tests ([rubric](analysis/LABELLING.md), [labels](analysis/labels.csv)).

- **The two models are far apart.** Gemini's tests almost always compile. Half of gpt-oss's tests don't, so it has few passing tests left to judge.
- **Showing the screen's source code helps a lot when the test compiles.** Gemini's correct tests went from 23 to 45, and its failures at run time dropped from 27 to 8. For gpt-oss the source code did not reduce compile errors (28 vs 30), because those errors are not about the screen (see RQ3).
- **Most passing tests check the right thing,** but not all: 91 of the 106 passing tests are correct. The 13 weak ones mostly check part of the expected result, for example that "Unavailable" appears somewhere rather than on the right room.
- **A passing test can hide a bug.** Three weak Gemini tests (TC33, TC45, TC47, prompt B) pass only because they leave out exactly the check that would have caught a real app bug. With the source code, models also tended to copy the app's typo ("Passwordid required") into the expected result. With prompt A they expected the right text, and those tests failed on the bug.

### RQ3: what kinds of mistakes?

134 tests did not pass. Each was given one category from its first error ([method and full table](analysis/ERROR_TAXONOMY.md), [per test](analysis/error_taxonomy.csv)).

- **gpt-oss mostly fails before the test even runs.** 47 of its 58 compile errors come from importing helper files that don't exist, or importing the real helper from the wrong path, although the prompt names the right one. Gemini has none of these.
- **Without the source, models guess the screen's text wrongly.** All 13 "wrong guess about the UI" failures are prompt A: for example "All Issues" for a tile whose text is "All\nIssues".
- **Dropdowns are the hardest widget.** 21 failures involve them: typing into a dropdown as if it were a text field, tapping an option that wasn't found, or options in a long list that were never built.
- **18 failures were the app's fault, not the model's.** 16 hit known bugs (the typo 4, the Profile screen crash 9, the hardcoded staff email 3). 2 hit a bug that **the generated tests found**: the Change Room screen accepts an empty form (TC47).

### RQ4: do the tests catch real bugs?

Ten small bugs (mutants) were planted in the app one at a time ([list](mutants/README.md)). They were designed before any generated test was examined. The 91 tests labelled correct were run against each one.

![Planted bugs caught by the correct tests](analysis/chart_mutants.svg)

| Model | Prompt | Correct tests | Bugs caught |
|---|---|---|---|
| Gemini 3.5 Flash | A: test case only | 23 | 6 of 10 |
| Gemini 3.5 Flash | B: + source code | 45 | 9 of 10 |
| gpt-oss-120b | A: test case only | 11 | 1 of 10 |
| gpt-oss-120b | B: + source code | 12 | 3 of 10 |

- **Every correct test did its job.** All 91 pass on the unchanged app. Each correct test whose test case targets a planted bug caught that bug, and none failed on a bug its case did not target. So the differences between rows come from **how many cases a model produced a correct test for**, not from correct tests that miss bugs.
- **One bug (M08, full rooms shown as Available) was caught by no correct test.** Its only target case is TC36, and every TC36 test that passed was labelled weak. Which bugs each test caught: [`results/mutation_summary.md`](results/mutation_summary.md).
- **Side check with the 13 weak tests** (`mutants.py run --labels weak`; [results](results/mutation_summary_weak.md)), not counted above. They catch 2 bugs: M01 (TC03 A) and M08 (TC36 A and B, and TC35 B). M08 makes *both* rooms show "Available", so "Unavailable" disappears and the weak TC36 checks notice. They would still miss a bug that swaps the two rooms' statuses, which is why they stay labelled weak. So weak tests are not useless, but which bugs they catch depends on luck in how the bug happens to show up.

### In short

With the screen's source code, Gemini 3.5 Flash turned 45 of 60 plain-English test cases into tests that were correct, and those tests caught 9 of 10 planted bugs. gpt-oss-120b managed 12 correct tests and caught 3, mainly because half of its tests did not compile. A passing test is not enough: 15 of the 106 passing tests were weak or wrong, and some of the weak ones hid real bugs.

## Limitations

- **One generation per test.** Each test case was generated once per model and prompt. Both models are "thinking" models and not fully deterministic, so a re-run could give somewhat different numbers.
- **Labels by one person.** The correct/weak/wrong labels were given by the author. An AI assistant proposed each label with a reason, and the author decided. There is no second, independent labeller.
- **Few, hand-made mutants.** The 10 planted bugs were written by hand for this app, each targeting specific test cases. They show whether the tests catch the kind of bug they are meant to catch. They are not a full mutation-testing score.
- **Free-tier models.** Only two models were compared, both on free API tiers, so larger paid models may do better.
- **The test helper was fixed after generation** (see *Changes during the study*). It changed 3 of 240 outcomes, from failed to passed, and the old results are kept.

- **Helper wording.** The shared project description tells the model to import `../../../helpers/pump_app.dart` and then names `testStudent`, `seedUser` and `authFor`, but it does not say in so many words that these are defined in that file. Some generated tests import helper files that don't exist (e.g. `test/helpers/users.dart`). The prompt was deliberately **not** changed after this was seen in the main run (25–26 Nov 2026): the information is present, and changing the prompt in response to results would bias the comparison. These cases are counted as model errors.
- **One app, author-written cases.** All 60 test cases target one app and were written by the author. Widget keys were added to the app so that fields can be found.
- **Fonts.** Tests render with Roboto in place of the app's Inter/Poppins fonts, and `google_fonts` was upgraded to compile on current Flutter.
- **Models change.** Hosted models are updated over time, and both are "thinking" models that may not be fully deterministic at temperature 0.

## Running the experiment

**Requirements:** Python 3.9+ (no extra packages), the Flutter SDK, a local copy of the Hostel app, and an API key for each model (any OpenAI-compatible API works: OpenAI, Groq, OpenRouter, a local Ollama server).

```bash
# 1. Put this repo next to the app
git clone https://github.com/Hassanat-t/Hostel-Management-system.git
git clone https://github.com/Hassanat-t/llm-flutter-testgen.git
cd llm-flutter-testgen

# 2. Configure
cp config.example.json config.json   # set app_dir and your models
cp .env.example .env                 # add your API keys (never commit .env)

# 3. Check the setup without calling any API
python scripts/run.py --dry-run --limit 2

# 4. Try two cases with real models, then run everything
python scripts/run.py --only TC01,TC02
python scripts/run.py

# 5. Summarise, classify errors, and draw the charts
python scripts/summarize.py
python scripts/taxonomy.py
python scripts/charts.py

# 6. Planted bugs (needs a separate worktree of the app; see mutants/README.md)
python scripts/mutants.py run
```

`run.py` skips runs that are already in `results/results.csv`, so you can stop it and start again at any time. Useful options: `--models`, `--variants A`, `--no-run` (generate tests only) and `--timeout`.

## Repository layout

```
test_cases.csv          60 manual test cases
prompts/                prompt A, prompt B, shared project context
scripts/run.py          generate, save and run each test, record the outcome
scripts/summarize.py    results tables + labelling sheet
scripts/taxonomy.py     sorts every failing test into an error category (RQ3)
scripts/mutants.py      builds the planted bugs and runs the correct tests on them (RQ4)
scripts/charts.py       draws the README charts
generated/              every generated test, by model and prompt
mutants/                the 10 planted bugs as patches
results/results.csv     one row per run; results/raw/ keeps each prompt and reply
results/mutation_*      RQ4 results
analysis/               summary.csv, labels.csv (manual review), error taxonomy, charts
```

## Author

**Hassanat Anidu** · [GitHub](https://github.com/Hassanat-t)
