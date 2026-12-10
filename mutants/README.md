# Mutants for RQ4

Ten small, deliberate bugs, each a one-line change to the app at commit `83ca5da`. For RQ4, the generated tests labelled *correct* are re-run against each mutant, one at a time. A mutant is **caught** if a test that passed on the original app fails on the mutant.

The mutants were designed from the test cases and the app code **before any generated test was examined**, so they were not chosen to suit the tests. None of them touches the app's known bugs (the "Passwordid required" typo, hardcoded room 101, hardcoded staff email, empty Hostel Fee screen, Profile crash).

| ID | Screen | Change | Test cases that should catch it |
|---|---|---|---|
| M01 | Login | Email "required" check removed | TC01, TC03 |
| M02 | Login | Password shown in plain text | TC08 |
| M03 | Login | User-record check inverted (`exists` → `!exists`) | TC04, TC06 |
| M04 | Register | Each block's room list one room short | TC19, TC20 |
| M05 | Register | "Please select both block and room" check removed | TC18 |
| M06 | Dashboard | Staff can open Create Staff | TC31 |
| M07 | Dashboard | Students can open All Issues | TC26 |
| M08 | Room Availability | Full rooms shown as Available (`<` → `<=`) | TC36 |
| M09 | Create Staff | Admin-only check lets any logged-in user in | TC51 |
| M10 | Create Staff | Email format check removed | TC53 |

The exact changes are defined in [`scripts/mutants.py`](../scripts/mutants.py), and each one is saved as a patch here (`M01.patch` … `M10.patch`). They are built in a separate git worktree of the app, so the folder used for test generation is never modified:

```
git worktree add -b mutants-base ../hms-mutants 83ca5da    # run inside the app repo
python scripts/mutants.py build                            # writes the patches and checks each compiles
```

All 10 mutants compile (checked with `flutter analyze`).

## Running them

```
python scripts/mutants.py run      # baseline + all 10 mutants, about 20 minutes
```

This copies the 91 tests labelled *correct* (from `analysis/labels.csv`) and the current test helper into the worktree. It runs them once on the unmutated app, then once per mutant, and restores the worktree afterwards. Results: [`results/mutation_summary.md`](../results/mutation_summary.md) (table) and `results/mutation_results.csv` (one row per test and mutant).

## Results (10 Dec 2026)

All 91 correct tests pass on the unmutated app.

| | Gemini A | Gemini B | gpt-oss A | gpt-oss B |
|---|---|---|---|---|
| Mutants caught | 6/10 | 9/10 | 1/10 | 3/10 |

- Every correct test whose case targets a mutant caught that mutant, and no test caught a mutant its case did not target. So the differences come from **which cases each model produced a correct test for**, not from correct tests missing bugs.
- **M08 was caught by no correct test.** Its only target case is TC36, and all four TC36 tests that passed were labelled *weak*: they check that "Unavailable" appears somewhere, not that room 102 shows it.
- **Side check:** `python scripts/mutants.py run --labels weak` runs the 13 weak tests the same way (results in `results/mutation_summary_weak.md`, not part of the main numbers). They catch M01 (TC03 A) and M08 (TC36 A and B, TC35 B). M08 makes both rooms "Available", so "Unavailable" disappears and even the weak check notices; a bug that swapped the two statuses would not be noticed.
