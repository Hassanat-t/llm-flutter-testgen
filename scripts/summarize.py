#!/usr/bin/env python3
"""
Summarise results/results.csv into the tables for the write-up.

  python scripts/summarize.py

Prints:
  1. outcomes per model x prompt variant (RQ1 compile rate, RQ2 pass rate, and the
     correct/weak/wrong labels once analysis/labels.csv is filled in)
  2. the same broken down by test category
Writes:
  analysis/summary.csv          the main table, ready for a chart
  analysis/labels.csv           one row per PASSED test for you to label correct / weak / wrong
                                (existing labels are kept when you re-run)
"""

import csv
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RESULTS = ROOT / "results" / "results.csv"
LABELS = ROOT / "analysis" / "labels.csv"
SUMMARY = ROOT / "analysis" / "summary.csv"


def pct(part: int, whole: int) -> str:
    return f"{100 * part / whole:.0f}%" if whole else "-"


def load_labels() -> dict:
    if not LABELS.exists():
        return {}
    with LABELS.open(newline="", encoding="utf-8") as f:
        return {(r["case_id"], r["model"], r["variant"]): r for r in csv.DictReader(f)}


def write_labels(rows: list, existing: dict) -> None:
    LABELS.parent.mkdir(parents=True, exist_ok=True)
    # "label" is the author's decision; "proposed_*" are suggestions made while reviewing.
    fields = ["case_id", "model", "variant", "test_file", "label", "note",
              "proposed_label", "proposed_reason"]
    with LABELS.open("w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=fields)
        w.writeheader()
        for r in rows:
            if r["outcome"] != "passed":
                continue
            key = (r["case_id"], r["model"], r["variant"])
            old = existing.get(key, {})
            w.writerow({"case_id": r["case_id"], "model": r["model"], "variant": r["variant"],
                        "test_file": r["test_file"], "label": old.get("label", ""),
                        "note": old.get("note", ""),
                        "proposed_label": old.get("proposed_label", ""),
                        "proposed_reason": old.get("proposed_reason", "")})


def print_table(title: str, header: list, rows: list) -> None:
    widths = [max(len(str(x)) for x in col) for col in zip(header, *rows)]
    line = lambda cells: "  ".join(str(c).ljust(w) for c, w in zip(cells, widths))
    print(f"\n{title}\n" + line(header) + "\n" + line(["-" * w for w in widths]))
    for r in rows:
        print(line(r))


def main() -> None:
    if not RESULTS.exists():
        raise SystemExit("No results yet. Run: python scripts/run.py")
    with RESULTS.open(newline="", encoding="utf-8") as f:
        rows = list(csv.DictReader(f))
    labels = load_labels()
    write_labels(rows, labels)

    groups = defaultdict(list)
    for r in rows:
        groups[(r["model"], r["variant"])].append(r)

    header = ["model", "prompt", "runs", "compiled", "passed", "failed",
              "compile err", "correct", "weak", "wrong", "unlabelled"]
    table = []
    for (model, variant), rs in sorted(groups.items()):
        c = Counter(r["outcome"] for r in rs)
        n = len(rs)
        compiled = n - c["compile_error"] - c["timeout"] - c["not_run"]
        lab = Counter(labels.get((r["case_id"], model, variant), {}).get("label", "").strip().lower()
                      for r in rs if r["outcome"] == "passed")
        table.append([model, variant, n, pct(compiled, n), pct(c["passed"], n), pct(c["failed"], n),
                      pct(c["compile_error"], n), lab["correct"], lab["weak"], lab["wrong"], lab[""]])
    print_table("Outcomes by model and prompt (RQ1, RQ2)", header, table)

    with SUMMARY.open("w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(header)
        w.writerows(table)

    cat = defaultdict(Counter)
    for r in rows:
        cat[(r["category"], r["variant"])][r["outcome"]] += 1
    ctable = []
    for (category, variant), c in sorted(cat.items()):
        n = sum(c.values())
        ctable.append([category or "-", variant, n, pct(c["passed"], n), pct(c["compile_error"], n)])
    print_table("Pass and compile-error rate by test category",
                ["category", "prompt", "runs", "passed", "compile err"], ctable)

    print(f"\nWrote {SUMMARY.relative_to(ROOT)} and {LABELS.relative_to(ROOT)} "
          f"(fill in the 'label' column: correct / weak / wrong).")


if __name__ == "__main__":
    main()
