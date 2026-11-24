# Can LLMs Write Useful Tests for a Flutter App?

**Status: in progress. Results expected December 2026.**

This study measures how well large language models (LLMs) turn plain-English manual test cases into automated Flutter widget tests, using a real Flutter + Firebase app: the [Hostel Management System](https://github.com/Hassanat-t/Hostel-Management-system).

## Research questions

- **RQ1:** How often does LLM-generated test code compile?
- **RQ2:** How often do the generated tests pass, and how many of the passing tests actually check the expected behaviour?
- **RQ3:** What kinds of mistakes do LLMs make when writing Flutter tests?
- **RQ4:** Do the generated tests catch real bugs?

## Method

- **App under test:** Hostel Management System (Flutter, Firebase Auth, Cloud Firestore, Provider), with 11 screens and 3 user roles.
- **Test cases:** 60 manual test cases written from the app's real screens and messages ([`test_cases.csv`](test_cases.csv)), covering validation, navigation, display, access control, data and error handling.
- **Models:** two LLMs, one commercial and one open, called at temperature 0.
- **Prompts:** variant A gives the test case only; variant B gives the test case plus the screen's source code ([`prompts/`](prompts)).
- **Measurement:** each generated test is run with `flutter test` and classified as compile error, failed or passed. Passing tests are then reviewed by hand and labelled correct, weak or wrong. For RQ4, the correct tests are rerun against versions of the app with deliberately introduced bugs.
- **Known bugs left in on purpose:** the app's existing bugs are not fixed before generation. These include the "Passwordid required" typo, the hardcoded room and staff email, and a Profile screen crash on first frame (`late` controllers created after `Future.delayed`). Failures in TC48–TC50 caused by the Profile crash are reported separately as "real app bug exposed", not as model errors.

## Results

*Coming soon.*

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

# 5. Summarise
python scripts/summarize.py
```

`run.py` skips runs that are already in `results/results.csv`, so you can stop it and start again at any time. Useful options: `--models`, `--variants A`, `--no-run` (generate tests only) and `--timeout`.

## Repository layout

```
test_cases.csv          60 manual test cases
prompts/                prompt A, prompt B, shared project context
scripts/run.py          generate, save and run each test, record the outcome
scripts/summarize.py    results tables + labelling sheet
generated/              every generated test, by model and prompt
results/results.csv     one row per run; results/raw/ keeps each prompt and reply
analysis/               summary.csv, labels.csv (manual review), charts
```

## Author

**Hassanat Anidu** · [GitHub](https://github.com/Hassanat-t)
