# Labelling passing tests (RQ2)

Every generated test that **passes** is labelled by hand, because passing alone doesn't mean it checks the right thing.

| Label | Meaning |
|---|---|
| **correct** | Carries out the test case's steps (or an equivalent setup) and checks the stated expected result precisely enough that the test would **fail if that behaviour broke**. |
| **weak** | Related and partly right, but checks too little: part of the expected result is missing, the check is vague (e.g. "a SnackBar appears" without its text), or a key step is skipped. |
| **wrong** | Checks something that **contradicts** the test case (e.g. asserts a known bug's text), tests something else, or would pass even if the feature were broken (e.g. tests its own copy of the screen). |

**Process.** While reviewing, Claude (the AI assistant used to build the pipeline) wrote a proposed label and a one-line reason for each passing test (`proposed_label`, `proposed_reason` in [`labels.csv`](labels.csv)). The author then read each test and decided the final label (`label` column), which is the only one used in the results. Where the author disagreed with a proposal, the reason is recorded in `note`.

**Known-bug cases.** The app's known bugs are left in on purpose (see the README). When a test case expects the correct behaviour (e.g. "Password is required") and a test asserts the buggy behaviour instead (e.g. "Passwordid required"), the test is labelled **wrong**, because it encodes the bug as the expected result.
