# Outcomes changed by the pumpApp fix (10 Dec 2026)

Re-run of all 240 saved tests with `run.py --retest` after the test helper fix described in the README. No tests were regenerated or edited.

**3 of 240 outcomes changed.**

| Case | Model | Prompt | Before | After | Error after |
|---|---|---|---|---|---|
| TC54 | gemini-3.5-flash | A | failed | passed |  |
| TC54 | gemini-3.5-flash | B | failed | passed |  |
| TC54 | gpt-oss-120b | A | failed | passed |  |


The fix was made in two steps. The first version put an empty page under every screen. It changed no outcome, but it gave the dashboard a back arrow, and that changed TC32 Gemini B's failure reason (from the Profile screen bug to finding two buttons in the app bar). The final version opens Login and the dashboard alone, as in the real app, and TC01-TC09 and TC25-TC33 were re-run with it. In the final results, TC32 fails for its original reason again. `results_after_fix1.csv` holds the results from the first version.
