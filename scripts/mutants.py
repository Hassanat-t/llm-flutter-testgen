#!/usr/bin/env python3
"""
RQ4 mutants: small deliberate bugs in the app, one at a time.

Each mutant is one exact text change at a fixed line of the app at commit 83ca5da. They were
designed from the test cases and the app code BEFORE looking at any generated test.
None of them touches the app's known bugs.

Mutants are built in a SEPARATE git worktree of the app (default ../hms-mutants), never in
the app folder the generation runs use.

  python scripts/mutants.py build    # write mutants/Mxx.patch and check each compiles
  python scripts/mutants.py run      # run the tests labelled 'correct' on the original and each mutant

`run` copies the current test helper (test/helpers/pump_app.dart, with the 10 Dec harness fix)
from the app folder and the tests labelled 'correct' in analysis/labels.csv into the worktree,
runs them once on the unmutated app (baseline) and once per mutant, and writes
results/mutation_results.csv (one row per test x mutant) and results/mutation_summary.md.
A mutant is caught by a test if the test passed on the baseline and does not pass on the mutant.
Afterwards the worktree is restored (copied files removed, pump_app.dart checked out).
"""

import argparse
import csv
import json
import shutil
import subprocess
import sys
import time
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PATCH_DIR = ROOT / "mutants"

# id, file, line, exact old text (must appear on that line), new text, description, target cases
MUTANTS = [
    ("M01", "lib/features/auth/screens/login_screen.dart", 159,
     "if (value!.isEmpty) {", "if (false) {",
     "Login: the Email 'required' check is removed", ["TC01", "TC03"]),
    ("M02", "lib/features/auth/screens/login_screen.dart", 174,
     "obscureText: _obscurePassword,", "obscureText: false,",
     "Login: the password is shown in plain text", ["TC08"]),
    ("M03", "lib/features/auth/screens/login_screen.dart", 63,
     "if (userDoc.exists) {", "if (!userDoc.exists) {",
     "Login: the user-record check is inverted", ["TC04", "TC06"]),
    ("M04", "lib/features/auth/screens/register_screen.dart", 48,
     "List.generate(count, ", "List.generate(count - 1, ",
     "Register: each block's room list is one room short", ["TC19", "TC20"]),
    ("M05", "lib/features/auth/screens/register_screen.dart", 75,
     "if (selectedBlock == null || selectedRoom == null) {", "if (false) {",
     "Register: the 'select both block and room' check is removed", ["TC18"]),
    ("M06", "lib/features/home/home_screen.dart", 286,
     "allowedRoles: ['admin'],", "allowedRoles: ['admin', 'staff'],",
     "Dashboard: staff can open Create Staff", ["TC31"]),
    ("M07", "lib/features/home/home_screen.dart", 245,
     "allowedRoles: ['admin', 'staff'],", "allowedRoles: ['admin', 'staff', 'student'],",
     "Dashboard: students can open All Issues", ["TC26"]),
    ("M08", "lib/features/student/screen/room_availability.dart", 63,
     "room['currentCapacity'] < room['capacity']", "room['currentCapacity'] <= room['capacity']",
     "Room Availability: full rooms are shown as Available", ["TC36"]),
    ("M09", "lib/features/admin/screen/create_staff.dart", 106,
     "if (user == null || user.role != 'admin') {", "if (user == null) {",
     "Create Staff: the admin-only check lets any logged-in user in", ["TC51"]),
    ("M10", "lib/features/admin/screen/create_staff.dart", 197,
     "} else if (!emailRegex.hasMatch(value)) {", "} else if (false) {",
     "Create Staff: the email format check is removed", ["TC53"]),
]


def git(worktree: Path, *args: str) -> subprocess.CompletedProcess:
    # The app repo's .git is owned by Administrators on this machine, so mark it safe per call.
    safe = ["-c", f"safe.directory={worktree.as_posix()}",
            "-c", f"safe.directory={(worktree.parent / 'Hostel-Management-system').as_posix()}"]
    return subprocess.run(["git", *safe, *args], cwd=worktree, capture_output=True, text=True,
                          encoding="utf-8", errors="replace")


def apply_change(worktree: Path, file: str, line: int, old: str, new: str) -> None:
    path = worktree / file
    raw = path.read_bytes().decode("utf-8")
    newline = "\r\n" if "\r\n" in raw else "\n"
    lines = raw.split(newline)
    if old not in lines[line - 1]:
        sys.exit(f"{file}:{line} does not contain {old!r} (found {lines[line - 1].strip()!r})")
    lines[line - 1] = lines[line - 1].replace(old, new, 1)
    path.write_bytes(newline.join(lines).encode("utf-8"))


def compiles(worktree: Path, file: str) -> tuple:
    flutter = "flutter.bat" if sys.platform == "win32" else "flutter"
    p = subprocess.run([flutter, "analyze", "--no-fatal-infos", "--no-fatal-warnings", file],
                       cwd=worktree, capture_output=True, text=True, encoding="utf-8",
                       errors="replace", shell=sys.platform == "win32")
    errors = [l.strip() for l in p.stdout.splitlines() if l.strip().startswith("error")]
    return p.returncode == 0 and not errors, errors


def build(worktree: Path) -> None:
    if git(worktree, "status", "--porcelain").stdout.strip():
        sys.exit(f"{worktree} has uncommitted changes; refusing to build mutants there")
    PATCH_DIR.mkdir(exist_ok=True)
    for mid, file, line, old, new, desc, cases in MUTANTS:
        apply_change(worktree, file, line, old, new)
        diff = git(worktree, "diff", "--", file).stdout
        ok, errors = compiles(worktree, file)
        git(worktree, "checkout", "--", file)  # restore before the next mutant
        if not diff:
            sys.exit(f"{mid}: empty diff")
        (PATCH_DIR / f"{mid}.patch").write_text(diff, encoding="utf-8", newline="\n")
        print(f"{mid}: {'compiles' if ok else 'DOES NOT COMPILE'}  {desc}  -> {', '.join(cases)}")
        for e in errors:
            print("     ", e)
    if git(worktree, "status", "--porcelain").stdout.strip():
        sys.exit("worktree not clean after build")
    print(f"\nPatches in {PATCH_DIR}. Worktree restored to clean state.")


# ----------------------------------------------------------------------------- run

GEN_DIR = "test/generated"  # inside the worktree


def labelled_tests(label: str) -> list:
    """Rows of analysis/labels.csv with this label (default run: 'correct')."""
    with (ROOT / "analysis" / "labels.csv").open(encoding="utf-8", newline="") as f:
        return [r for r in csv.DictReader(f) if r["label"].strip() == label]


def run_suite(worktree: Path, timeout: int) -> dict:
    """Run every test file under test/generated in one `flutter test` call.
    Returns {relative test path: (outcome, first error)}; outcome is passed / failed / compile_error."""
    flutter = shutil.which("flutter")
    if not flutter:
        sys.exit("flutter not found on PATH")
    p = subprocess.run([flutter, "test", GEN_DIR, "--reporter", "json"], cwd=worktree,
                       capture_output=True, text=True, encoding="utf-8", errors="replace",
                       timeout=timeout)
    suites, tests = {}, {}  # suite id -> path ; test id -> (suite id, is loading pseudo-test)
    stats = defaultdict(lambda: {"tests": 0, "passed": 0, "load_failed": False, "error": ""})
    for line in p.stdout.splitlines():
        try:
            ev = json.loads(line)
        except json.JSONDecodeError:
            continue
        kind = ev.get("type")
        if kind == "suite":
            path = Path(ev["suite"]["path"])
            try:
                rel = path.resolve().relative_to(worktree).as_posix()
            except ValueError:
                rel = path.as_posix()
            suites[ev["suite"]["id"]] = rel
        elif kind == "testStart":
            t = ev["test"]
            tests[t["id"]] = (t.get("suiteID"), t.get("name", "").startswith("loading "))
        elif kind == "error":
            sid, loading = tests.get(ev.get("testID"), (None, False))
            if sid in suites:
                s = stats[suites[sid]]
                s["error"] = s["error"] or " ".join((ev.get("error") or "").split())[:200]
                if loading:
                    s["load_failed"] = True
        elif kind == "testDone" and not ev.get("hidden"):
            sid, loading = tests.get(ev.get("testID"), (None, False))
            if sid not in suites or loading:
                continue
            s = stats[suites[sid]]
            s["tests"] += 1
            if ev.get("result") == "success" and not ev.get("skipped"):
                s["passed"] += 1
    out = {}
    for rel in suites.values():
        s = stats[rel]
        if s["load_failed"] or s["tests"] == 0:
            outcome = "compile_error"
        elif s["passed"] == s["tests"]:
            outcome = "passed"
        else:
            outcome = "failed"
        out[rel] = (outcome, s["error"])
    return out


def run(worktree: Path, timeout: int, only: list, label: str = "correct") -> None:
    app = worktree.parent / "Hostel-Management-system"
    status = git(worktree, "status", "--porcelain").stdout.strip()
    if status:
        sys.exit(f"{worktree} is not clean; refusing to run:\n{status}")
    rows = labelled_tests(label)
    if not rows:
        sys.exit(f"no tests labelled {label!r}")
    # Copy the current helper and the tests into the worktree.
    helper = "test/helpers/pump_app.dart"
    shutil.copyfile(app / helper, worktree / helper)
    keys = {}  # worktree-relative test path -> (case, model, variant)
    for r in rows:
        src = ROOT / r["test_file"]
        rel = f"{GEN_DIR}/{Path(r['test_file']).relative_to('generated').as_posix()}"
        (worktree / rel).parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(src, worktree / rel)
        keys[rel] = (r["case_id"], r["model"], r["variant"])
    print(f"{len(keys)} tests labelled {label} copied into {worktree / GEN_DIR}")

    results = {}
    try:
        t0 = time.time()
        results["baseline"] = run_suite(worktree, timeout)
        base = results["baseline"]
        bad = sorted(k for k in keys if base.get(k, ("missing",))[0] != "passed")
        print(f"baseline: {len(keys) - len(bad)}/{len(keys)} pass ({time.time() - t0:.0f}s)")
        for k in bad:
            print(f"   not passing on baseline: {k} {base.get(k)}")
        for mid, file, line, old, new, desc, cases in MUTANTS:
            if only and mid not in only:
                continue
            t0 = time.time()
            apply_change(worktree, file, line, old, new)
            try:
                results[mid] = run_suite(worktree, timeout)
            finally:
                git(worktree, "checkout", "--", file)
            killed = [k for k in keys if base.get(k, ("",))[0] == "passed"
                      and results[mid].get(k, ("missing",))[0] != "passed"]
            print(f"{mid}: caught by {len(killed)} tests ({time.time() - t0:.0f}s)  {desc}")
    finally:
        shutil.rmtree(worktree / GEN_DIR, ignore_errors=True)
        git(worktree, "checkout", "--", helper)
        left = git(worktree, "status", "--porcelain").stdout.strip()
        if left:
            print(f"WARNING: worktree not clean afterwards:\n{left}")

    write_results(keys, results, label)


def write_results(keys: dict, results: dict, label: str = "correct") -> None:
    out_dir = ROOT / "results"
    suffix = "" if label == "correct" else f"_{label}"
    cmd = "python scripts/mutants.py run" + ("" if label == "correct" else f" --labels {label}")
    base = results["baseline"]
    mutant_ids = [m[0] for m in MUTANTS if m[0] in results]
    targets = {m[0]: m[6] for m in MUTANTS}
    descs = {m[0]: m[5] for m in MUTANTS}
    rows = []
    for rel, (case, model, variant) in sorted(keys.items(), key=lambda kv: kv[1]):
        b = base.get(rel, ("missing", ""))[0]
        for mid in mutant_ids:
            o, err = results[mid].get(rel, ("missing", ""))
            rows.append({"mutant": mid, "case_id": case, "model": model, "variant": variant,
                         "baseline": b, "outcome": o,
                         "caught": "yes" if b == "passed" and o != "passed" else "no",
                         "targeted": "yes" if case in targets[mid] else "no",
                         "first_error": err if o != "passed" else ""})
    with (out_dir / f"mutation_results{suffix}.csv").open("w", encoding="utf-8", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0].keys()))
        w.writeheader()
        w.writerows(rows)

    groups = sorted({(m, v) for (_, m, v) in keys.values()})
    lines = ["# Mutation testing results (RQ4)", "",
             f"Produced by `{cmd}`. Tests used: the generated tests labelled "
             f"**{label}**. A mutant is **caught** by a set of tests if at least one test that passed "
             f"on the unmutated app fails on the mutant. Per-test rows: `mutation_results{suffix}.csv`.", "",
             "## Mutants caught by each model and prompt", ""]
    header = "| Mutant | Description | Target cases | " + " | ".join(f"{m} {v}" for m, v in groups) + " |"
    lines += [header, "|" + "---|" * (3 + len(groups))]
    caught_count = defaultdict(int)
    for mid in mutant_ids:
        cells = []
        for g in groups:
            by = sorted({r["case_id"] for r in rows if r["mutant"] == mid and r["caught"] == "yes"
                         and (r["model"], r["variant"]) == g})
            if by:
                caught_count[g] += 1
            cells.append(", ".join(by) if by else "–")
        lines.append(f"| {mid} | {descs[mid]} | {', '.join(targets[mid])} | " + " | ".join(cells) + " |")
    lines.append("| **Caught** | | | " + " | ".join(f"**{caught_count[g]}/{len(mutant_ids)}**" for g in groups) + " |")
    lines += ["", f"## Tests labelled {label} per model and prompt", ""]
    for g in groups:
        n = sum(1 for k in keys.values() if (k[1], k[2]) == g)
        nb = sum(1 for rel, k in keys.items() if (k[1], k[2]) == g and base.get(rel, ("",))[0] == "passed")
        lines.append(f"- {g[0]} {g[1]}: {n} tests labelled {label}, {nb} pass on the unmutated app")
    (out_dir / f"mutation_summary{suffix}.md").write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"\nWrote results/mutation_results{suffix}.csv and results/mutation_summary{suffix}.md")


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("command", choices=["build", "run"])
    ap.add_argument("--worktree", default=str(ROOT.parent / "hms-mutants"))
    ap.add_argument("--only", help="run: comma-separated mutant ids, e.g. M01,M02")
    ap.add_argument("--timeout", type=int, default=1800, help="run: seconds per flutter test call")
    ap.add_argument("--labels", default="correct",
                    help="run: which label to test (default correct); other labels write "
                         "results/mutation_*_<label> files, e.g. --labels weak")
    args = ap.parse_args()
    worktree = Path(args.worktree).resolve()
    if worktree.name == "Hostel-Management-system":
        sys.exit("refusing to mutate the app folder used by the generation runs")
    if args.command == "build":
        build(worktree)
    else:
        run(worktree, args.timeout, args.only.split(",") if args.only else [], args.labels)


if __name__ == "__main__":
    main()
