#!/usr/bin/env python3
"""Week 1 test setup for the Hostel Management System (Flutter app 'newhms').

Run from anywhere:
    python week1_setup.py /path/to/Hostel-Management-system

What it does (and nothing else; app behaviour and known bugs are unchanged):
  1. Adds firebase_auth_mocks, fake_cloud_firestore, mock_exceptions to
     dev_dependencies in pubspec.yaml.
  2. Adds lib/services/firebase_refs.dart and makes every file in lib/ use
     FirebaseRefs.auth / FirebaseRefs.firestore instead of
     FirebaseAuth.instance / FirebaseFirestore.instance (tests swap in fakes).
  3. Adds Keys to the main text fields, dropdowns and buttons.
  4. Copies test/helpers/pump_app.dart, test/flutter_test_config.dart and a
     new test/widget_test.dart (replaces the default counter test).

Safe to run twice: steps already done are skipped. Uses only the standard
library. Run it on a new git branch so you can review the diff.
"""
import re
import shutil
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
FILES = HERE / "files"

DEV_DEPS = [
    "  firebase_auth_mocks: ^0.14.1",
    "  fake_cloud_firestore: ^3.1.0",
    "  mock_exceptions: ^0.8.2",
]

REFS_IMPORT = "import 'package:newhms/services/firebase_refs.dart';"

# lib files left alone: generated config, the helper itself, and unused
# top-level globals (changing them adds nothing).
SKIP_REFS = {
    "lib/firebase_options.dart",
    "lib/services/firebase_refs.dart",
    "lib/constants/firebase_constants.dart",
}

# file -> widget pattern -> keys in the order the widgets appear in the file
CTF = "CustomTextField"
BTN = "CustomButton"
DD = "DropdownButton<String>"
KEYS = {
    "lib/features/auth/screens/login_screen.dart": {
        CTF: ["login_email", "login_password"],
        BTN: ["login_button"],
    },
    "lib/features/auth/screens/register_screen.dart": {
        CTF: ["register_username", "register_first_name", "register_last_name",
              "register_email", "register_password", "register_phone"],
        DD: ["register_block", "register_room"],
        BTN: ["register_button"],
    },
    "lib/features/student/screen/profile_screen.dart": {
        CTF: ["profile_username", "profile_phone", "profile_first_name",
              "profile_last_name"],
        BTN: ["profile_update_button"],
    },
    "lib/features/student/screen/raise_issue_screen.dart": {
        DD: ["raise_issue_type"],
        CTF: ["raise_issue_comment"],
        BTN: ["raise_issue_submit"],
    },
    "lib/features/student/screen/change_room_screen.dart": {
        DD: ["change_room_block", "change_room_room"],
        CTF: ["change_room_reason"],
        BTN: ["change_room_submit"],
    },
    "lib/features/admin/screen/create_staff.dart": {
        CTF: ["staff_username", "staff_first_name", "staff_last_name",
              "staff_job_role", "staff_email", "staff_password", "staff_phone"],
        BTN: ["create_staff_button"],
    },
}

problems = []


def read(path):
    """Read a text file as LF, remembering if it used CRLF (Windows)."""
    raw = path.read_bytes().decode("utf-8")
    return raw.replace("\r\n", "\n"), "\r\n" in raw


def write(path, text, crlf):
    """Write back with the file's original line endings, on any OS."""
    if crlf:
        text = text.replace("\n", "\r\n")
    path.write_bytes(text.encode("utf-8"))


def log(status, msg):
    print(f"[{status}] {msg}")
    if status == "FAIL":
        problems.append(msg)


def step_pubspec(repo):
    p = repo / "pubspec.yaml"
    text, crlf = read(p)
    if "fake_cloud_firestore" in text:
        log("SKIP", "pubspec.yaml already has the test packages")
        return
    m = re.search(r"^dev_dependencies:\s*\n(\s+flutter_test:\s*\n\s+sdk: flutter\s*\n)",
                  text, re.M)
    if not m:
        log("FAIL", "pubspec.yaml: could not find dev_dependencies/flutter_test")
        return
    insert_at = m.end()
    text = text[:insert_at] + "\n".join(DEV_DEPS) + "\n" + text[insert_at:]
    write(p, text, crlf)
    log("OK", "pubspec.yaml: added " + ", ".join(d.split(":")[0].strip() for d in DEV_DEPS))


def step_google_fonts(repo):
    """google_fonts 6.2.x no longer compiles on current Flutter (const map
    keyed on FontWeight). 6.3.2 fixed it; same API, so the app is unchanged."""
    p = repo / "pubspec.yaml"
    text, crlf = read(p)
    new, n = re.subn(r"^(\s+google_fonts:\s*)\^6\.[0-2]\.\d+", r"\g<1>^6.3.2", text, flags=re.M)
    if n:
        write(p, new, crlf)
        log("OK", "pubspec.yaml: google_fonts -> ^6.3.2 (fixes the FontWeight compile error)")
    else:
        log("SKIP", "pubspec.yaml: google_fonts already updated")


def copy_files(repo):
    for src in FILES.rglob("*"):
        if src.is_dir():
            continue
        rel = src.relative_to(FILES)
        dst = repo / rel
        dst.parent.mkdir(parents=True, exist_ok=True)
        if dst.exists() and dst.read_bytes() == src.read_bytes():
            log("SKIP", f"{rel} already up to date")
            continue
        shutil.copyfile(src, dst)
        log("OK", f"wrote {rel}")


def add_import(text):
    if REFS_IMPORT in text:
        return text
    # put it after the last import line at the top of the file
    lines = text.split("\n")
    last = -1
    for i, line in enumerate(lines):
        if line.startswith("import "):
            last = i
    lines.insert(last + 1, REFS_IMPORT)
    return "\n".join(lines)


def step_refs(repo):
    for path in sorted((repo / "lib").rglob("*.dart")):
        rel = path.relative_to(repo).as_posix()
        if rel in SKIP_REFS:
            continue
        text, crlf = read(path)
        new_lines, count = [], 0
        for line in text.split("\n"):
            if line.lstrip().startswith("//"):
                new_lines.append(line)
                continue
            line, n1 = re.subn(r"\bFirebaseAuth\.instance\b", "FirebaseRefs.auth", line)
            line, n2 = re.subn(r"\bFirebaseFirestore\.instance\b", "FirebaseRefs.firestore", line)
            count += n1 + n2
            new_lines.append(line)
        if count:
            write(path, add_import("\n".join(new_lines)), crlf)
            log("OK", f"{rel}: {count} Firebase call(s) now go through FirebaseRefs")


def step_keys(repo):
    for rel, groups in KEYS.items():
        path = repo / rel
        if not path.exists():
            log("FAIL", f"{rel} not found")
            continue
        text, crlf = read(path)
        lines = text.split("\n")
        if any("key: const Key('" in l for l in lines):
            log("SKIP", f"{rel}: Keys already added")
            continue
        inserts = []  # (line index, text)
        ok = True
        for widget, names in groups.items():
            pat = re.compile(r"^(\s*)(child:\s*)?" + re.escape(widget) + r"\(\s*$")
            hits = [i for i, l in enumerate(lines) if pat.match(l)]
            if len(hits) != len(names):
                log("FAIL", f"{rel}: expected {len(names)} {widget}( but found {len(hits)}; "
                            f"no Keys added to this file")
                ok = False
                break
            for i, name in zip(hits, names):
                indent = len(lines[i]) - len(lines[i].lstrip()) + 2
                if pat.match(lines[i]).group(2):
                    indent += 2
                inserts.append((i, " " * indent + f"key: const Key('{name}'),"))
        if not ok:
            continue
        for i, text in sorted(inserts, reverse=True):
            lines.insert(i + 1, text)
        write(path, "\n".join(lines), crlf)
        log("OK", f"{rel}: added {len(inserts)} Keys")


def main():
    if len(sys.argv) != 2:
        print(__doc__)
        sys.exit(1)
    repo = Path(sys.argv[1]).expanduser().resolve()
    if not (repo / "pubspec.yaml").exists() or "name: newhms" not in (repo / "pubspec.yaml").read_text():
        print(f"{repo} does not look like the newhms Flutter project.")
        sys.exit(1)

    step_pubspec(repo)
    step_google_fonts(repo)
    copy_files(repo)
    step_refs(repo)
    step_keys(repo)

    print()
    if problems:
        print("Finished with problems:")
        for p in problems:
            print("  -", p)
        sys.exit(2)
    print("Done. Next:\n  flutter pub get\n  flutter test test/widget_test.dart")


if __name__ == "__main__":
    main()
