#!/usr/bin/env bash
# ============================================================================
# tools/check_room.sh — Static checks for the student Room class (AGENTS.md §8.2)
#
# Usage (run from anywhere):
#   bash tools/check_room.sh                      # checks Room2_StudentTemplate.pde
#   bash tools/check_room.sh MyRoom.pde [...]     # checks the given .pde file(s)
#
# What it checks (after stripping // comments, /* */ comments, "strings", 'chars'):
#   FAIL  AP CSA Unit 4+ tokens: [ ]  ArrayList  List<  *Map<  *Set<  ->  .stream(
#   FAIL  anything at the top level except ONE class named after the file
#         (no global variables, global functions, imports, or extra classes)
#   FAIL  any instance field that is not `private`
#   FAIL  a required public method / constructor is missing
#   FAIL  isEnteringNorthDoor / isEnteringSouthDoor differ from starter-baseline
#   WARN  rubric hints: for-loop in display(), if/else-if/else in getActive*,
#         && / || / ! in canMoveTo(), field counts (4 Painting, 2 Statue, 1 Light)
#
# Exit code: 0 = no FAIL (WARNs allowed), 1 = at least one FAIL, 2 = usage error.
# Only needs the macOS system python3 (3.9+) and git.
# ============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

if [ "$#" -eq 0 ]; then
  set -- "$REPO_ROOT/Room2_StudentTemplate.pde"
fi

# -I: isolated mode, so nothing in the current folder can shadow Python modules.
exec python3 -I - "$REPO_ROOT" "$@" <<'PY'
import os
import re
import subprocess
import sys

REPO_ROOT = sys.argv[1]
FILES = sys.argv[2:]
BASELINE_TAG = "starter-baseline"
BASELINE_ROOM = "Room2_StudentTemplate.pde"

BANNED = [
    (r"\[", "array brackets [ ] (Unit 4)"),
    (r"\]", "array brackets [ ] (Unit 4)"),
    (r"\bArrayList\b", "ArrayList (Unit 4)"),
    (r"\bList\s*<", "List<...> (Unit 4)"),
    (r"\b\w*Map\s*<", "Map<...> / HashMap<...>"),
    (r"\b\w*Set\s*<", "Set<...> / HashSet<...>"),
    (r"->", "lambda arrow ->"),
    (r"\.stream\s*\(", ".stream()"),
]

DOOR_METHODS = ["isEnteringNorthDoor", "isEnteringSouthDoor"]


def strip_code(src):
    """Blank out comments, string literals and char literals.

    Every removed character becomes a space (newlines are kept), so line
    numbers and column positions in the result still match the original file.
    """
    out = []
    i, n = 0, len(src)
    while i < n:
        c = src[i]
        nxt = src[i + 1] if i + 1 < n else ""
        if c == "/" and nxt == "/":
            while i < n and src[i] != "\n":
                out.append(" ")
                i += 1
        elif c == "/" and nxt == "*":
            out.append("  ")
            i += 2
            while i < n and not (src[i] == "*" and i + 1 < n and src[i + 1] == "/"):
                out.append("\n" if src[i] == "\n" else " ")
                i += 1
            if i < n:
                out.append("  ")
                i += 2
        elif c == '"' or c == "'":
            quote = c
            out.append(" ")
            i += 1
            while i < n and src[i] != quote and src[i] != "\n":
                if src[i] == "\\" and i + 1 < n:
                    out.append("  ")
                    i += 2
                    continue
                out.append(" ")
                i += 1
            if i < n and src[i] == quote:
                out.append(" ")
                i += 1
        else:
            out.append(c)
            i += 1
    return "".join(out)


def line_of(text, pos):
    return text.count("\n", 0, pos) + 1


def norm(s):
    return re.sub(r"\s+", " ", s).strip()


def extract_method(code, name):
    """Return the normalized text of method `name` (signature + body), or None."""
    m = re.search(r"\b" + re.escape(name) + r"\s*\([^)]*\)\s*\{", code)
    if not m:
        return None
    start = code.rfind("\n", 0, m.start()) + 1
    depth, i = 0, m.end() - 1
    while i < len(code):
        if code[i] == "{":
            depth += 1
        elif code[i] == "}":
            depth -= 1
            if depth == 0:
                return norm(code[start:i + 1])
        i += 1
    return None


def method_body(code, name):
    m = re.search(r"\b" + re.escape(name) + r"\s*\([^)]*\)\s*\{", code)
    if not m:
        return None
    depth, i = 0, m.end() - 1
    while i < len(code):
        if code[i] == "{":
            depth += 1
        elif code[i] == "}":
            depth -= 1
            if depth == 0:
                return code[m.end():i]
        i += 1
    return None


def baseline_room_code():
    try:
        src = subprocess.run(
            ["git", "-C", REPO_ROOT, "show", BASELINE_TAG + ":" + BASELINE_ROOM],
            check=True, capture_output=True, text=True,
        ).stdout
    except (subprocess.CalledProcessError, FileNotFoundError):
        return None
    return strip_code(src)


def check_file(path):
    fails, warns, oks = [], [], []
    with open(path, encoding="utf-8") as f:
        raw = f.read()
    code = strip_code(raw)
    lines = raw.split("\n")
    class_name = os.path.splitext(os.path.basename(path))[0]

    # 1. Banned AP CSA Unit 4+ tokens --------------------------------------
    banned_hits = 0
    seen = set()
    for pattern, label in BANNED:
        for m in re.finditer(pattern, code):
            ln = line_of(code, m.start())
            banned_hits += 1
            if (ln, label) in seen:
                continue  # report each problem once per line
            seen.add((ln, label))
            fails.append("line %d: %s -> %s" % (ln, label, lines[ln - 1].strip()))
    if banned_hits == 0:
        oks.append("no AP CSA Unit 4+ tokens (arrays, ArrayList, List/Map/Set, lambdas, streams)")

    # 2. Walk braces: top-level items and class-level (depth 1) statements ---
    top_level_classes = []
    stray_top = []
    depth1_statements = []   # (text, terminator, start_pos)
    depth = 0
    seg_start = 0
    for i, c in enumerate(code):
        if c == "{":
            seg = code[seg_start:i]
            if depth == 0:
                m = re.fullmatch(
                    r"\s*(?:(?:public|private|protected|static|final|abstract)\s+)*class\s+(\w+)"
                    r"(?:\s+(?:extends|implements)\s+[\w\s,.<>]+)?\s*", seg)
                if m:
                    top_level_classes.append((m.group(1), seg_start + len(seg) - len(seg.lstrip())))
                elif seg.strip():
                    stray_top.append(seg_start + len(seg) - len(seg.lstrip()))
            elif depth == 1:
                depth1_statements.append((seg, "{", seg_start))
            depth += 1
            seg_start = i + 1
        elif c == "}":
            if depth == 1:
                seg = code[seg_start:i]
                if seg.strip():
                    depth1_statements.append((seg, "}", seg_start))
            depth -= 1
            seg_start = i + 1
        elif c == ";":
            seg = code[seg_start:i]
            if depth == 0 and seg.strip():
                stray_top.append(seg_start + len(seg) - len(seg.lstrip()))
            elif depth == 1:
                depth1_statements.append((seg, ";", seg_start))
            if depth <= 1:
                seg_start = i + 1
    tail = code[seg_start:]
    if depth == 0 and tail.strip():
        stray_top.append(seg_start + len(tail) - len(tail.lstrip()))
    if depth != 0:
        fails.append("unbalanced braces { } (depth %d at end of file)" % depth)

    if len(top_level_classes) == 0:
        fails.append("no top-level class found")
    for name, pos in top_level_classes:
        if name != class_name:
            fails.append("line %d: extra/misnamed top-level class '%s' (only '%s' allowed — merge collision risk)"
                         % (line_of(code, pos), name, class_name))
    if len(top_level_classes) == 1 and top_level_classes[0][0] == class_name and not stray_top:
        oks.append("exactly one top-level class '%s', no globals / global functions" % class_name)
    for pos in stray_top:
        ln = line_of(code, pos)
        fails.append("line %d: top-level code outside the class (global variable/function/import?) -> %s"
                     % (ln, lines[ln - 1].strip()))

    # 3. Fields must be private -------------------------------------------
    field_types = {"Painting": 0, "Statue": 0, "GalleryLight": 0}
    nonprivate = 0
    for seg, term, start in depth1_statements:
        text = seg.strip()
        if not text:
            continue
        if term == "{":
            if re.search(r"\bclass\b", text):
                warns.append("line %d: nested class inside the Room — keep helpers as private methods if possible"
                             % line_of(code, start + len(seg) - len(seg.lstrip())))
            continue
        if term != ";":
            continue
        pos = start + len(seg) - len(seg.lstrip())
        if not re.search(r"\bprivate\b", text):
            nonprivate += 1
            ln = line_of(code, pos)
            fails.append("line %d: field is not private -> %s" % (ln, lines[ln - 1].strip()))
        decl = re.sub(r"=.*", "", text, flags=re.S)
        for t in field_types:
            if re.search(r"\b" + t + r"\b", decl):
                field_types[t] += len(decl.split(","))
    if nonprivate == 0:
        oks.append("all instance fields are private")
    expected = {"Painting": 4, "Statue": 2, "GalleryLight": 1}
    for t, want in expected.items():
        if field_types[t] != want:
            warns.append("found %d %s field(s), rubric expects %d" % (field_types[t], t, want))

    # 4. Required public contract ----------------------------------------
    flat = norm(code)
    required = [
        ("constructor %s(GalleryEngine)" % class_name,
         r"public %s\s*\(\s*GalleryEngine \w+\s*\)" % re.escape(class_name)),
        ("void display(GalleryEngine)", r"public void display\s*\(\s*GalleryEngine \w+\s*\)"),
        ("void drawNorthClosedWall(GalleryEngine)", r"public void drawNorthClosedWall\s*\(\s*GalleryEngine \w+\s*\)"),
        ("Painting getActivePainting(float, float)", r"public Painting getActivePainting\s*\(\s*float \w+\s*,\s*float \w+\s*\)"),
        ("Statue getActiveStatue(float, float)", r"public Statue getActiveStatue\s*\(\s*float \w+\s*,\s*float \w+\s*\)"),
        ("boolean canMoveTo(float, float)", r"public boolean canMoveTo\s*\(\s*float \w+\s*,\s*float \w+\s*\)"),
        ("boolean isEnteringNorthDoor(float, float)", r"public boolean isEnteringNorthDoor\s*\(\s*float \w+\s*,\s*float \w+\s*\)"),
        ("boolean isEnteringSouthDoor(float, float)", r"public boolean isEnteringSouthDoor\s*\(\s*float \w+\s*,\s*float \w+\s*\)"),
        ("String getRoomTitle()", r"public String getRoomTitle\s*\(\s*\)"),
        ("String getCuratorNames()", r"public String getCuratorNames\s*\(\s*\)"),
        ("Painting getWestPainting()", r"public Painting getWestPainting\s*\(\s*\)"),
        ("Painting getEastPainting()", r"public Painting getEastPainting\s*\(\s*\)"),
        ("Painting getNorthLeftPainting()", r"public Painting getNorthLeftPainting\s*\(\s*\)"),
        ("Painting getNorthRightPainting()", r"public Painting getNorthRightPainting\s*\(\s*\)"),
        ("Statue getWestFloorStatue()", r"public Statue getWestFloorStatue\s*\(\s*\)"),
        ("Statue getEastFloorStatue()", r"public Statue getEastFloorStatue\s*\(\s*\)"),
        ("GalleryLight getRoomLight()", r"public GalleryLight getRoomLight\s*\(\s*\)"),
    ]
    missing = [label for label, rx in required if not re.search(rx, flat)]
    for label in missing:
        fails.append("missing required public method: %s" % label)
    if not missing:
        oks.append("all %d required public methods present (teacher integration contract)" % len(required))

    # 5. Doorway methods must match the starter exactly ---------------------
    base = baseline_room_code()
    if base is None:
        warns.append("could not read %s:%s — Doorway methods not compared" % (BASELINE_TAG, BASELINE_ROOM))
    else:
        same = True
        for name in DOOR_METHODS:
            mine, theirs = extract_method(code, name), extract_method(base, name)
            if mine is not None and theirs is not None and mine != theirs:
                same = False
                fails.append("%s() differs from %s — this is the teacher's DO-NOT-MODIFY Doorway interface"
                             % (name, BASELINE_TAG))
        if same:
            oks.append("Doorway methods identical to %s" % BASELINE_TAG)

    # 6. Rubric structure hints (WARN only) ---------------------------------
    body = method_body(code, "display")
    if body is not None and not re.search(r"\bfor\s*\(", body):
        warns.append("display() has no for-loop yet (rubric: for-loop architectural decor, 10 pts)")
    for name in ["getActivePainting", "getActiveStatue"]:
        body = method_body(code, name)
        if body is not None and not (re.search(r"\belse\s+if\b", body) and re.search(r"\belse\b(?!\s+if)", body)):
            warns.append("%s() should use if / else if / else (rubric)" % name)
    body = method_body(code, "canMoveTo")
    if body is not None:
        for op, label in [("&&", "&&"), ("||", "||"), ("!", "!")]:
            hit = re.search(r"!(?!=)", body) if op == "!" else (op in body)
            if not hit:
                warns.append("canMoveTo() has no %s (rubric: compound booleans with && || !)" % label)

    return fails, warns, oks


def display_path(path):
    rel = os.path.relpath(path, os.getcwd())
    return path if rel.startswith("..") else rel


def main():
    total_fail = 0
    for path in FILES:
        if not path.endswith(".pde") or not os.path.isfile(path):
            print("usage: bash tools/check_room.sh [Room.pde ...]   (not a .pde file: %s)" % path)
            sys.exit(2)
        fails, warns, oks = check_file(path)
        print("== check_room: %s" % display_path(path))
        for msg in oks:
            print("  OK    " + msg)
        for msg in warns:
            print("  WARN  " + msg)
        for msg in fails:
            print("  FAIL  " + msg)
        print("  -> %s (%d FAIL, %d WARN)" % ("FAIL" if fails else "PASS", len(fails), len(warns)))
        total_fail += len(fails)
    sys.exit(1 if total_fail else 0)


main()
PY
