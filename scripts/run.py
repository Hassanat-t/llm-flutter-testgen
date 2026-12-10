#!/usr/bin/env python3
"""
Run the LLM test-generation experiment.

For every test case x model x prompt variant:
  1. build the prompt (variant A = test case only, B = test case + screen source code)
  2. ask the model for a Flutter widget test
  3. save the generated test into the app's test/generated/ folder
  4. run `flutter test` on it and record: compile_error / failed / passed / timeout
  5. append one row to results/results.csv (re-running skips rows already done)

Uses only the Python standard library. Any OpenAI-compatible API works
(OpenAI, Groq, OpenRouter, Together, a local Ollama server, ...).

Examples:
  python scripts/run.py --dry-run --limit 3        # check the setup without calling any API
  python scripts/run.py --only TC01,TC02           # a couple of cases first
  python scripts/run.py                            # the full experiment
"""

import argparse
import csv
import json
import os
import re
import shutil
import subprocess
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RESULT_FIELDS = [
    "case_id", "screen", "category", "model", "variant", "outcome",
    "tests_found", "tests_passed", "first_error", "gen_seconds", "run_seconds",
    "prompt_tokens", "completion_tokens", "test_file", "timestamp",
]


# ----------------------------------------------------------------------------- setup

def load_env(path: Path) -> None:
    """Minimal .env loader: KEY=value lines, # comments, optional quotes."""
    if not path.exists():
        return
    for line in path.read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        key, value = line.split("=", 1)
        os.environ.setdefault(key.strip(), value.strip().strip('"').strip("'"))


def load_config(path: Path) -> dict:
    cfg = json.loads(path.read_text(encoding="utf-8"))
    for key in ("app_dir", "package_name", "models", "screen_files"):
        if key not in cfg:
            sys.exit(f"config is missing '{key}' ({path})")
    cfg["app_dir"] = Path(cfg["app_dir"]).expanduser().resolve()
    return cfg


def load_cases(path: Path) -> list:
    with path.open(newline="", encoding="utf-8") as f:
        return list(csv.DictReader(f))


def done_keys(results_path: Path) -> set:
    if not results_path.exists():
        return set()
    with results_path.open(newline="", encoding="utf-8") as f:
        return {(r["case_id"], r["model"], r["variant"]) for r in csv.DictReader(f)}


def append_result(results_path: Path, row: dict) -> None:
    new = not results_path.exists()
    with results_path.open("a", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=RESULT_FIELDS)
        if new:
            w.writeheader()
        w.writerow(row)


# ----------------------------------------------------------------------------- prompts

def read_app_file(app_dir: Path, rel: str) -> str:
    p = app_dir / rel
    if not p.exists():
        return f"// (file not found: {rel})"
    return p.read_text(encoding="utf-8")


def build_prompt(case: dict, variant: str, cfg: dict) -> str:
    template = (ROOT / "prompts" / f"prompt_{variant.lower()}.txt").read_text(encoding="utf-8")
    context_path = ROOT / "prompts" / "project_context.md"
    project_context = context_path.read_text(encoding="utf-8") if context_path.exists() else ""

    source_code = ""
    if variant.upper() == "B":
        files = list(cfg["screen_files"].get(case["screen"], []))
        files += cfg.get("extra_files", [])
        parts = []
        for rel in dict.fromkeys(files):  # keep order, drop duplicates
            parts.append(f"// ===== {rel} =====\n{read_app_file(cfg['app_dir'], rel)}")
        source_code = "\n\n".join(parts) or "// (no source files mapped for this screen)"

    return template.format(
        package_name=cfg["package_name"],
        project_context=project_context.strip(),
        case_id=case["id"],
        screen=case["screen"],
        role=case.get("role", ""),
        preconditions=case.get("preconditions", ""),
        steps=case["steps"],
        expected=case["expected_result"],
        source_code=source_code,
    )


# ----------------------------------------------------------------------------- model call

class DailyQuotaExhausted(RuntimeError):
    """The provider's per-day limit is reached: skip this model for the rest of the run."""


def call_model(model: dict, prompt: str, timeout: int = 300) -> dict:
    """POST to an OpenAI-compatible /chat/completions endpoint. Retries on 429/5xx."""
    api_key = os.environ.get(model.get("api_key_env", ""), "")
    url = model["base_url"].rstrip("/") + "/chat/completions"
    body = {
        "model": model["model"],
        "messages": [{"role": "user", "content": prompt}],
        "temperature": model.get("temperature", 0),
        "max_tokens": model.get("max_tokens", 4000),
    }
    # Groq sits behind Cloudflare, which rejects urllib's default User-Agent (HTTP 403, code 1010).
    headers = {"Content-Type": "application/json", "User-Agent": "llm-flutter-testgen/1.0"}
    if api_key:
        headers["Authorization"] = f"Bearer {api_key}"

    for attempt in range(5):
        req = urllib.request.Request(url, data=json.dumps(body).encode(), headers=headers)
        try:
            with urllib.request.urlopen(req, timeout=timeout) as resp:
                data = json.loads(resp.read().decode())
            usage = data.get("usage") or {}
            choice = data["choices"][0]
            return {
                "text": choice["message"].get("content") or "",
                # "length" means the reply hit max_tokens (thinking models spend hidden tokens).
                "finish_reason": choice.get("finish_reason", ""),
                "total_tokens": usage.get("total_tokens", ""),
                "prompt_tokens": usage.get("prompt_tokens", ""),
                "completion_tokens": usage.get("completion_tokens", ""),
            }
        except urllib.error.HTTPError as e:
            full = e.read().decode(errors="replace")
            detail = full[:300]
            # A daily quota will not recover by retrying (Gemini free tier: about 20 requests/day).
            if e.code == 429 and re.search(r"per ?day", full, flags=re.I):
                raise DailyQuotaExhausted(f"daily quota used up for {model['name']}") from e
            if e.code in (429, 500, 502, 503, 504) and attempt < 4:
                wait = 2 ** attempt * 5
                print(f"    HTTP {e.code}, retrying in {wait}s ...")
                time.sleep(wait)
                continue
            raise RuntimeError(f"HTTP {e.code} from {url}: {detail}") from e
        except urllib.error.URLError as e:
            if attempt < 4:
                time.sleep(2 ** attempt * 5)
                continue
            raise RuntimeError(f"could not reach {url}: {e.reason}") from e
        except (TimeoutError, ConnectionError) as e:
            # A read timeout mid-response is not a URLError; without this the whole run crashed.
            if attempt < 4:
                print(f"    {type(e).__name__} after {timeout}s, retrying ...")
                time.sleep(2 ** attempt * 5)
                continue
            raise RuntimeError(f"no reply from {url}: {type(e).__name__}") from e
    raise RuntimeError("model call failed after retries")


def fake_model(case: dict, cfg: dict) -> dict:
    """Used with --dry-run: returns a tiny, always-passing test so the pipeline can be checked."""
    text = (
        "```dart\n"
        "import 'package:flutter_test/flutter_test.dart';\n\n"
        "void main() {\n"
        f"  test('{case['id']} dry run', () {{\n"
        "    expect(1 + 1, 2);\n"
        "  });\n"
        "}\n"
        "```"
    )
    return {"text": text, "prompt_tokens": 0, "completion_tokens": 0}


def extract_dart(text: str) -> str:
    """Take the largest ```dart (or plain ```) block; fall back to the whole reply."""
    blocks = re.findall(r"```(?:dart)?\s*\n(.*?)```", text, flags=re.S)
    code = max(blocks, key=len) if blocks else text
    return code.strip() + "\n"


# ----------------------------------------------------------------------------- running tests

def summarize_exception(block: str) -> str:
    """From a Flutter 'EXCEPTION CAUGHT' block keep the part between the header and the stack
    trace: the exception type and message (for expect() failures: Expected/Actual lines)."""
    lines = block.splitlines()[1:]  # drop the ══╡ EXCEPTION CAUGHT ... ╞══ header
    keep = []
    for line in lines:
        if line.startswith(("When the exception was thrown", "The test description was")):
            break
        if line.strip():
            keep.append(line.strip())
    return " ".join(keep)


def run_flutter_test(app_dir: Path, test_file: Path, timeout: int) -> dict:
    """Run one test file with the JSON reporter and classify the outcome."""
    flutter = shutil.which("flutter")
    if not flutter:
        return {"outcome": "not_run", "tests_found": 0, "tests_passed": 0,
                "first_error": "flutter not found on PATH", "run_seconds": 0}

    rel = test_file.relative_to(app_dir).as_posix()
    start = time.time()
    proc = subprocess.Popen(
        [flutter, "test", rel, "--reporter", "json"],
        cwd=app_dir, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True,
        encoding="utf-8", errors="replace",
    )
    try:
        stdout, stderr = proc.communicate(timeout=timeout)
    except subprocess.TimeoutExpired:
        # On Windows, killing flutter.bat leaves the dart process holding the pipes, so
        # subprocess.run(timeout=...) never returned. Kill the whole process tree instead.
        if os.name == "nt":
            subprocess.run(["taskkill", "/T", "/F", "/PID", str(proc.pid)],
                           capture_output=True)
        else:
            proc.kill()
        try:
            proc.communicate(timeout=30)
        except subprocess.TimeoutExpired:
            pass
        return {"outcome": "timeout", "tests_found": 0, "tests_passed": 0,
                "first_error": f"no result after {timeout}s", "run_seconds": timeout}
    proc = subprocess.CompletedProcess(proc.args, proc.returncode, stdout, stderr)
    seconds = round(time.time() - start, 1)

    tests, passed, errors, prints, hidden_ids = 0, 0, [], [], set()
    for line in proc.stdout.splitlines():
        try:
            ev = json.loads(line)
        except json.JSONDecodeError:
            continue
        kind = ev.get("type")
        if kind == "testStart" and ev.get("test", {}).get("name", "").startswith("loading "):
            hidden_ids.add(ev["test"]["id"])  # the "loading <file>" pseudo-test
        elif kind == "testDone" and not ev.get("hidden") and ev.get("testID") not in hidden_ids:
            tests += 1
            if ev.get("result") == "success" and not ev.get("skipped"):
                passed += 1
        elif kind == "error":
            errors.append((ev.get("error") or "").strip())
        elif kind == "print":
            prints.append(ev.get("message") or "")

    # Widget-test failures only say "Test failed. See exception logs above." in the error
    # event; the real exception is in a "print" event. Prefer that, so RQ3 can use it.
    exception = next((summarize_exception(p) for p in prints if "EXCEPTION CAUGHT" in p), "")
    stderr = proc.stderr.strip()
    first_error = (exception or next((e for e in errors if e), "")
                   or (stderr if proc.returncode else ""))
    # Drop the long absolute path prefix so the 300 characters hold the actual error.
    first_error = re.sub(r"Compilation failed for testPath=\S+?\.dart:\s*", "", first_error)
    first_error = first_error.replace(app_dir.as_posix() + "/", "").replace(str(app_dir) + "\\", "")
    first_error = " ".join(first_error.split())[:300]

    if tests == 0:
        outcome = "compile_error" if (errors or proc.returncode) else "no_tests"
    elif passed == tests:
        outcome = "passed"
    else:
        outcome = "failed"
    return {"outcome": outcome, "tests_found": tests, "tests_passed": passed,
            "first_error": first_error, "run_seconds": seconds}


# ----------------------------------------------------------------------------- main loop

def slug(text: str) -> str:
    return re.sub(r"[^a-z0-9]+", "_", text.lower()).strip("_")


def retest(results_path: Path, cfg: dict, app_gen_dir: Path, case_ids: set,
           model_names: set, variants: set, timeout: int) -> None:
    """Re-run flutter test for recorded rows and rewrite their outcome columns in place.
    The kept copy (generated/...) is the record, so it is copied back into the app first."""
    if not results_path.exists():
        sys.exit(f"no results to retest: {results_path}")
    with results_path.open(newline="", encoding="utf-8") as f:
        rows = list(csv.DictReader(f))
    todo = [r for r in rows if r["case_id"] in case_ids and r["model"] in model_names
            and r["variant"] in variants]
    print(f"retesting {len(todo)} of {len(rows)} rows (no API calls)\n")
    for i, row in enumerate(todo, 1):
        record = ROOT / row["test_file"]
        test_file = app_gen_dir / slug(row["model"]) / row["variant"] / record.name
        test_file.parent.mkdir(parents=True, exist_ok=True)
        test_file.write_text(record.read_text(encoding="utf-8"), encoding="utf-8")
        before = row["outcome"]
        row.update(run_flutter_test(cfg["app_dir"], test_file, timeout))
        print(f"[{i}/{len(todo)}] {row['case_id']} {row['model']} {row['variant']}: "
              f"{before} -> {row['outcome']}  {row['first_error'][:120]}")
    with results_path.open("w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=RESULT_FIELDS)
        w.writeheader()
        w.writerows(rows)
    print(f"\nUpdated {results_path}")


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--config", default=str(ROOT / "config.json"))
    ap.add_argument("--cases", default=str(ROOT / "test_cases.csv"))
    ap.add_argument("--results", help="results CSV (default: results/results.csv, "
                                      "or results/dry_run/results.csv with --dry-run)")
    ap.add_argument("--only", help="comma-separated case ids, e.g. TC01,TC02")
    ap.add_argument("--models", help="comma-separated model names from config (default: all)")
    ap.add_argument("--variants", default="A,B", help="prompt variants to run (default: A,B)")
    ap.add_argument("--limit", type=int, help="stop after this many cases")
    ap.add_argument("--timeout", type=int, default=240, help="seconds per flutter test run")
    ap.add_argument("--dry-run", action="store_true", help="use a fake model instead of calling an API")
    ap.add_argument("--no-run", action="store_true", help="generate tests but do not run flutter test")
    ap.add_argument("--retest", action="store_true",
                    help="no API calls: re-run flutter test on already generated tests and update "
                         "their rows (use after a harness fix; respects --only/--models/--variants)")
    args = ap.parse_args()
    # Show progress line by line even when output is redirected to a log file.
    sys.stdout.reconfigure(line_buffering=True)

    load_env(ROOT / ".env")
    cfg = load_config(Path(args.config))
    cases = load_cases(Path(args.cases))
    if args.only:
        wanted = {c.strip() for c in args.only.split(",")}
        cases = [c for c in cases if c["id"] in wanted]
    if args.limit:
        cases = cases[: args.limit]
    models = cfg["models"]
    if args.models:
        wanted = {m.strip() for m in args.models.split(",")}
        models = [m for m in models if m["name"] in wanted]
    variants = [v.strip().upper() for v in args.variants.split(",") if v.strip()]

    if not cfg["app_dir"].exists():
        sys.exit(f"app_dir not found: {cfg['app_dir']}  (set it in config.json)")

    # A dry run must never touch the real results: otherwise its fake rows would make a
    # later real run skip those cases as "already done".
    if args.dry_run:
        out_root = ROOT / "results" / "dry_run"
        raw_dir = out_root / "raw"
        copy_dir = out_root / "generated"
        app_gen_dir = cfg["app_dir"] / "test" / "generated" / "_dry_run"
        results_path = Path(args.results) if args.results else out_root / "results.csv"
    else:
        raw_dir = ROOT / "results" / "raw"
        copy_dir = ROOT / "generated"
        app_gen_dir = cfg["app_dir"] / "test" / "generated"
        results_path = Path(args.results) if args.results else ROOT / "results" / "results.csv"
    results_path.parent.mkdir(parents=True, exist_ok=True)
    if args.retest:
        retest(results_path, cfg, app_gen_dir, {c["id"] for c in cases},
               {m["name"] for m in models}, set(variants), args.timeout)
        return
    already = done_keys(results_path)

    total = len(cases) * len(models) * len(variants)
    print(f"{len(cases)} cases x {len(models)} models x {len(variants)} variants = {total} runs"
          f"{' (dry run)' if args.dry_run else ''}\n")

    n = 0
    exhausted = set()  # models whose daily quota ran out during this run
    for case in cases:
        for model in models:
            for variant in variants:
                n += 1
                key = (case["id"], model["name"], variant)
                tag = f"[{n}/{total}] {case['id']} {model['name']} {variant}"
                if key in already:
                    print(f"{tag}: already done, skipping")
                    continue
                if model["name"] in exhausted:
                    continue  # daily quota used up; a later run picks these up

                prompt = build_prompt(case, variant, cfg)
                t0 = time.time()
                try:
                    reply = fake_model(case, cfg) if args.dry_run else call_model(model, prompt)
                except DailyQuotaExhausted as e:
                    print(f"{tag}: {e}; skipping its remaining runs today (re-run tomorrow)")
                    exhausted.add(model["name"])
                    continue
                except RuntimeError as e:
                    print(f"{tag}: model error: {e}")
                    continue  # not recorded, so a re-run retries it
                gen_seconds = round(time.time() - t0, 1)
                code = extract_dart(reply["text"])

                # Save prompt + raw reply for reproducibility.
                raw_path = raw_dir / slug(model["name"]) / variant / f"{case['id']}.json"
                raw_path.parent.mkdir(parents=True, exist_ok=True)
                raw_path.write_text(json.dumps(
                    {"prompt": prompt, "reply": reply["text"], "model": model["model"],
                     "finish_reason": reply.get("finish_reason", ""),
                     "total_tokens": reply.get("total_tokens", "")},
                    indent=2), encoding="utf-8")
                if reply.get("finish_reason") == "length" or not reply["text"].strip():
                    print(f"{tag}: WARNING reply empty or cut off at max_tokens "
                          f"(finish_reason={reply.get('finish_reason')!r}); raise max_tokens "
                          f"for this model and re-run it (harness limit, not a model error)")

                # The test must live inside the app so package imports resolve.
                test_file = (app_gen_dir / slug(model["name"]) /
                             variant / f"{case['id'].lower()}_test.dart")
                test_file.parent.mkdir(parents=True, exist_ok=True)
                test_file.write_text(code, encoding="utf-8")
                copy = copy_dir / slug(model["name"]) / variant / test_file.name
                copy.parent.mkdir(parents=True, exist_ok=True)
                copy.write_text(code, encoding="utf-8")

                if args.no_run:
                    result = {"outcome": "not_run", "tests_found": 0, "tests_passed": 0,
                              "first_error": "--no-run", "run_seconds": 0}
                else:
                    result = run_flutter_test(cfg["app_dir"], test_file, args.timeout)

                append_result(results_path, {
                    "case_id": case["id"], "screen": case["screen"],
                    "category": case.get("category", ""), "model": model["name"],
                    "variant": variant, **result, "gen_seconds": gen_seconds,
                    "prompt_tokens": reply["prompt_tokens"],
                    "completion_tokens": reply["completion_tokens"],
                    "test_file": copy.relative_to(ROOT).as_posix(),  # copy_dir is under ROOT
                    "timestamp": time.strftime("%Y-%m-%d %H:%M:%S"),
                })
                print(f"{tag}: {result['outcome']} ({result['tests_passed']}/{result['tests_found']} tests)")

    print(f"\nDone. Results in {results_path}. Next: python scripts/summarize.py")


if __name__ == "__main__":
    main()
