#!/usr/bin/env python3
"""
Error taxonomy for RQ3: why did generated tests fail to compile or fail at run time?

  python scripts/taxonomy.py

Reads results/results.csv, puts every compile_error / failed row into one category,
prints counts per model x prompt, and writes analysis/error_taxonomy.csv.

Most rows are classified by rules on the first error message. A few run-time failures
need a judgement about the app (is the expected text really there? is it a known bug?).
Those are listed in OVERRIDES with the reason, after checking the app source at 83ca5da.
"""

import csv
import re
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RESULTS = ROOT / "results" / "results.csv"
OUT = ROOT / "analysis" / "error_taxonomy.csv"

CATEGORIES = {
    # compile errors
    "C1": "Imports a helper file that does not exist",
    "C2": "Wrong import path for the real helper",
    "C3": "Invented app API (model fields, constructors, methods)",
    "C4": "Dart type / null-safety / const error",
    "C5": "Missing import or undefined name",
    "C6": "Flutter API misuse",
    "C9": "Other compile error",
    # run-time failures
    "R1": "Real app bug exposed (known bug)",
    "R2": "Real app bug exposed (newly found by the tests)",
    "R3": "Wrong guess about UI text, icon or data",
    "R4": "Tapped/entered text into a widget that wasn't found",
    "R5": "List items not built (lazy/off-screen list)",
    "R6": "Simulated failure did not trigger",
    "R7": "Layout overflow in the test screen size",
    "R9": "Expected result not reached (other)",
    "H1": "Test harness limitation (not the model's fault)",
}

# (case, model, variant) -> (category, reason). Checked by hand against the app source.
OVERRIDES = {}
def _o(keys, cat, reason):
    for k in keys:
        OVERRIDES[k] = (cat, reason)

G, O = "gemini-3.5-flash", "gpt-oss-120b"
_o([("TC01", O, "A"), ("TC01", G, "A"), ("TC02", O, "A"), ("TC02", G, "A")], "R1",
   "Expects 'Password is required'; the app shows the known typo 'Passwordid required'.")
_o([("TC58", O, "B"), ("TC58", G, "A"), ("TC58", G, "B")], "R1",
   "Expects the staff member's own email; the app hardcodes 'Email: staff@gmail.com' (known bug).")
_o([("TC47", O, "B"), ("TC47", G, "A")], "R2",
   "Change Room screen has no validators, so no validation error appears. "
   "Counted as a real app bug (author's decision, 6 Dec 2026); not fixed.")
_o([("TC25", O, "A")], "R3", "Looks for 'Room Availability'; the title is 'Room Availabilities'.")
_o([("TC26", G, "A"), ("TC27", G, "A"), ("TC28", G, "A"), ("TC29", G, "A"),
    ("TC30", G, "A"), ("TC31", G, "A"), ("TC33", O, "A"), ("TC33", G, "A")], "R3",
   "Looks for the dashboard tile text on one line; the labels contain a line break ('All\\nIssues').")
_o([("TC32", O, "A"), ("TC32", G, "A")], "R3", "Guessed the wrong profile icon.")
_o([("TC34", O, "A"), ("TC34", G, "A")], "R3",
   "Assumed real room numbers; the screen shows hardcoded dummy rooms 101/102.")
_o([("TC19", O, "A"), ("TC19", G, "A"), ("TC20", O, "A")], "R5",
   "Dropdown menu builds only the visible items, so later rooms aren't found.")
_o([("TC44", O, "B"), ("TC44", G, "B")], "R6",
   "The way the test made the Firestore write fail did not reach the app's error path.")
# H1 (harness limitation): TC54 (gpt A, Gemini A, Gemini B) failed here until the pumpApp fix of
# 10 Dec 2026 (screen was the only route, so Navigator.pop left no Scaffold for the SnackBar).
# After the fix and re-check they pass, so no failing row is H1 any more.
# See results/before_harness_fix/CHANGES.md.
_o([("TC60", O, "B"), ("TC59", G, "A"), ("TC59", G, "B"), ("TC60", G, "A"), ("TC60", G, "B")], "R7", "RenderFlex overflow in room_change_request_screen.dart:316 at the test size.")


def classify(r: dict) -> tuple:
    key = (r["case_id"], r["model"], r["variant"])
    if key in OVERRIDES:
        return OVERRIDES[key]
    e = r["first_error"]
    if r["outcome"] == "compile_error":
        if re.search(r"Error when reading '[^']*pump_app\.dart'", e):
            return "C2", "Imports pump_app.dart from the wrong place."
        if "Error when reading" in e:
            m = re.search(r"Error when reading '([^']+)'", e)
            return "C1", f"Imports {m.group(1) if m else 'a missing file'}."
        if re.search(r"UserModel|named parameter", e):
            return "C3", ""
        if re.search(r"can't be assigned|non-'const' constructor", e):
            return "C4", ""
        if re.search(r"Undefined name|isn't a type|Method not found", e):
            return "C5", ""
        if re.search(r"getter '\w+' isn't defined for the type '(TextFormField|TextField)'", e):
            return "C6", ""
        return "C9", ""
    if "LateInitializationError" in e:
        return "R1", "Profile screen LateInitializationError (known bug, kept by decision)."
    if "Bad state: No element" in e:
        return "R4", r4_cause(r)
    return "R9", ""


# For R4 ("No element"), guess the likely cause from the test code. These are code-pattern
# heuristics, not confirmed by stepping through each test.
TYPED_DROPDOWN = re.compile(r"enterText\(\s*[^,;]*(block|room|type)[^,;]*,", re.I)
PICKED_OPTION = re.compile(r"tap\(\s*find\.text\([^)]*\)\.(last|first)\s*\)")

def r4_cause(r: dict) -> str:
    path = ROOT / r["test_file"]
    code = path.read_text(encoding="utf-8") if path.exists() else ""
    if TYPED_DROPDOWN.search(code):
        return "Likely cause: typed text into a dropdown (block/room/type) as if it were a text field."
    if PICKED_OPTION.search(code):
        return "Likely cause: opened a dropdown and tapped an option that wasn't found."
    return "Likely cause: other (not determined from the code)."


def main() -> None:
    rows = list(csv.DictReader(RESULTS.open(newline="", encoding="utf-8")))
    bad = [r for r in rows if r["outcome"] in ("compile_error", "failed")]
    out = []
    for r in bad:
        cat, reason = classify(r)
        out.append({"case_id": r["case_id"], "model": r["model"], "variant": r["variant"],
                    "outcome": r["outcome"], "category": cat, "category_name": CATEGORIES[cat],
                    "reason": reason, "first_error": r["first_error"][:200]})
    OUT.parent.mkdir(parents=True, exist_ok=True)
    with OUT.open("w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=list(out[0].keys()))
        w.writeheader()
        w.writerows(out)

    groups = sorted({(r["model"], r["variant"]) for r in out})
    counts = defaultdict(Counter)
    for r in out:
        counts[r["category"]][(r["model"], r["variant"])] += 1
    head = ["category"] + [f"{m.split('-')[0]} {v}" for m, v in groups] + ["total"]
    table = []
    for cat in CATEGORIES:
        if cat in counts:
            c = counts[cat]
            table.append([f"{cat} {CATEGORIES[cat]}"] + [c[g] for g in groups] + [sum(c.values())])
    widths = [max(len(str(x)) for x in col) for col in zip(head, *table)]
    fmt = lambda cells: "  ".join(str(x).ljust(w) for x, w in zip(cells, widths))
    print(fmt(head)); print(fmt(["-" * w for w in widths]))
    for t in table:
        print(fmt(t))
    print(f"\n{len(out)} failing rows. Wrote {OUT.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
