#!/usr/bin/env python3
"""tools/check_assets.py — Exhibition asset checks (AGENTS.md §8.3).

Usage (run from anywhere; uses only the macOS system python3 + git):
  python3 tools/check_assets.py                # team-added files in data/ (vs starter-baseline)
  python3 tools/check_assets.py FILE_OR_DIR... # check specific files, e.g. a delivery in ../raw_assets/

Scope in the default mode: files under data/ that were added or changed since the
`starter-baseline` tag (committed, staged or not), plus untracked files in data/.
Starter demo files (Botticelli-*.jpg, meshy_statue.*, ...) are skipped.

Thresholds (WARN = fix if you can, FAIL = must fix before commit):
  Images (.jpg/.jpeg/.png): longest side > 2560 px FAIL; size > 2.5 MB WARN, > 5 MB FAIL
  .obj : faces > 45,000 WARN, > 50,000 FAIL; size > 2.5 MB WARN, > 5 MB FAIL;
         negative (relative) or out-of-range indices FAIL;
         non-triangle faces / no normals (vn) / no UVs (vt) while textured: WARN
  Total footprint per team subfolder of data/ (e.g. data/new_gallery/;
  files directly in data/ count as shared): > 15 MB WARN, > 20 MB FAIL

Exit code: 0 = no FAIL, 1 = at least one FAIL, 2 = usage / git error.
"""
import os
import re
import struct
import subprocess
import sys

MB = 1024 * 1024
BASELINE_TAG = "starter-baseline"
IMAGE_EXT = {".jpg", ".jpeg", ".png"}
REPO_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

IMG_MAX_DIM = 2560
IMG_WARN_BYTES, IMG_FAIL_BYTES = 2.5 * MB, 5 * MB
OBJ_WARN_FACES, OBJ_FAIL_FACES = 45000, 50000
OBJ_WARN_BYTES, OBJ_FAIL_BYTES = 2.5 * MB, 5 * MB
TOTAL_WARN_BYTES, TOTAL_FAIL_BYTES = 15 * MB, 20 * MB


class Report:
    def __init__(self):
        self.fails = 0
        self.warns = 0

    def ok(self, msg):
        print("    OK    " + msg)

    def warn(self, msg):
        self.warns += 1
        print("    WARN  " + msg)

    def fail(self, msg):
        self.fails += 1
        print("    FAIL  " + msg)


def git(*args):
    return subprocess.run(["git", "-C", REPO_ROOT] + list(args),
                          check=True, capture_output=True, text=True).stdout


def team_added_files(report):
    """Return absolute paths of files in data/ added/changed since the baseline."""
    try:
        git("rev-parse", "--verify", "--quiet", BASELINE_TAG + "^{commit}")
    except subprocess.CalledProcessError:
        print("ERROR: git tag '%s' not found — create it on the original starter commit first." % BASELINE_TAG)
        sys.exit(2)
    paths = {}
    # -z keeps file names with spaces / non-ASCII characters intact.
    out = git("diff", "--name-status", "-z", "--no-renames", BASELINE_TAG, "--", "data/")
    parts = [p for p in out.split("\0") if p]
    for status, name in zip(parts[0::2], parts[1::2]):
        if status.startswith("A"):
            paths[name] = "added"
        elif status.startswith("M"):
            paths[name] = "modified"
            report.warn("%s: starter asset was modified — add a new team-prefixed file instead "
                        "(other teams' rooms may use the original)" % name)
        elif status.startswith("D"):
            report.warn("%s: starter asset was deleted — Room1/other rooms may still load it" % name)
    for name in git("ls-files", "--others", "--exclude-standard", "-z", "--", "data/").split("\0"):
        if name:
            paths[name] = "untracked"
    for name in git("ls-files", "--others", "--ignored", "--exclude-standard", "-z", "--", "data/").split("\0"):
        if name and os.path.basename(name) != ".DS_Store":
            report.warn("%s: ignored by .gitignore — Processing will load it locally, "
                        "but it will NOT be submitted" % name)
    return [os.path.join(REPO_ROOT, n) for n in sorted(paths)]


def expand_args(args):
    files = []
    for a in args:
        if os.path.isdir(a):
            for root, _dirs, names in os.walk(a):
                for n in sorted(names):
                    files.append(os.path.join(root, n))
        elif os.path.isfile(a):
            files.append(a)
        else:
            print("ERROR: no such file or folder: %s" % a)
            sys.exit(2)
    return files


# ---------------------------------------------------------------- images ---

def image_size(path):
    """(width, height) from the PNG/JPEG header; falls back to macOS sips."""
    with open(path, "rb") as f:
        head = f.read(26)
        if head[:8] == b"\x89PNG\r\n\x1a\n" and head[12:16] == b"IHDR":
            return struct.unpack(">II", head[16:24])
        if head[:2] == b"\xff\xd8":
            f.seek(2)
            while True:
                b = f.read(1)
                while b and b != b"\xff":
                    b = f.read(1)
                while b == b"\xff":
                    b = f.read(1)
                if not b:
                    break
                marker = b[0]
                if marker in (0xD8, 0x01) or 0xD0 <= marker <= 0xD7:
                    continue
                seg_len = struct.unpack(">H", f.read(2))[0]
                if marker in (0xC0, 0xC1, 0xC2, 0xC3, 0xC5, 0xC6, 0xC7, 0xC9, 0xCA, 0xCB, 0xCD, 0xCE, 0xCF):
                    _precision, h, w = struct.unpack(">BHH", f.read(5))
                    return w, h
                f.seek(seg_len - 2, 1)
    try:
        out = subprocess.run(["sips", "-g", "pixelWidth", "-g", "pixelHeight", path],
                             check=True, capture_output=True, text=True).stdout
        w = int(re.search(r"pixelWidth:\s*(\d+)", out).group(1))
        h = int(re.search(r"pixelHeight:\s*(\d+)", out).group(1))
        return w, h
    except (OSError, subprocess.CalledProcessError, AttributeError):
        return None


def gcd(a, b):
    while b:
        a, b = b, a % b
    return a


def check_image(path, size, report):
    dims = image_size(path)
    if dims is None:
        report.fail("cannot read image header (corrupt file or not really a JPG/PNG?)")
        return
    w, h = dims
    g = gcd(w, h) or 1
    ratio = "%d:%d" % (w // g, h // g) if w // g <= 50 and h // g <= 50 else "%.4f" % (w / h)
    msg = "%d x %d px, aspect %s (= %.4f; frameWidth / frameHeight must match)" % (w, h, ratio, w / h)
    if max(w, h) > IMG_MAX_DIM:
        report.fail(msg + " — longest side > %d px. Fix: sips -Z 2560 -s format jpeg "
                    "-s formatOptions 85 IN --out OUT.jpg" % IMG_MAX_DIM)
    else:
        report.ok(msg)
    check_bytes(size, IMG_WARN_BYTES, IMG_FAIL_BYTES, report)
    if path.lower().endswith(".png") and size > 1 * MB:
        report.warn("large PNG — a JPG (quality 85) is usually 3-5x smaller for paintings")


def check_bytes(size, warn_at, fail_at, report):
    msg = "file size %.2f MB" % (size / MB)
    if size > fail_at:
        report.fail(msg + " (> %.1f MB)" % (fail_at / MB))
    elif size > warn_at:
        report.warn(msg + " (> %.1f MB recommended max)" % (warn_at / MB))
    else:
        report.ok(msg)


# ------------------------------------------------------------------ obj ---

def check_obj(path, size, report):
    counts = {"v": 0, "vt": 0, "vn": 0}
    faces = non_tri = 0
    negative = zero_or_range = 0
    first_bad = None
    face_has_uv = face_has_normal = True
    mtllibs = []
    with open(path, encoding="utf-8", errors="replace") as f:
        for ln, line in enumerate(f, 1):
            if line.startswith("v "):
                counts["v"] += 1
            elif line.startswith("vt"):
                counts["vt"] += 1
            elif line.startswith("vn"):
                counts["vn"] += 1
            elif line.startswith("mtllib"):
                mtllibs.append(line[6:].strip())
            elif line.startswith("f "):
                faces += 1
                verts = line.split()[1:]
                if len(verts) != 3:
                    non_tri += 1
                for vert in verts:
                    idx = vert.split("/")
                    if len(idx) < 2 or not idx[1]:
                        face_has_uv = False
                    if len(idx) < 3 or not idx[2]:
                        face_has_normal = False
                    for kind, s in zip(("v", "vt", "vn"), idx):
                        if not s:
                            continue
                        try:
                            n = int(s)
                        except ValueError:
                            zero_or_range += 1
                            first_bad = first_bad or ln
                            continue
                        if n < 0:
                            negative += 1
                            first_bad = first_bad or ln
                        elif n == 0 or n > counts[kind]:
                            # index points at a vertex not defined (yet)
                            zero_or_range += 1
                            first_bad = first_bad or ln

    msg = "%d faces, %d vertices" % (faces, counts["v"])
    if faces > OBJ_FAIL_FACES:
        report.fail(msg + " — over the %d-face hard cap (decimate in Blender)" % OBJ_FAIL_FACES)
    elif faces > OBJ_WARN_FACES:
        report.warn(msg + " — over the %d-face recommended max" % OBJ_WARN_FACES)
    elif faces == 0:
        report.fail("no faces (f lines) found — not a usable mesh")
    else:
        report.ok(msg)
    check_bytes(size, OBJ_WARN_BYTES, OBJ_FAIL_BYTES, report)
    if negative:
        report.fail("%d negative (relative) indices, first at line %d — PShapeOBJ crashes with "
                    "IndexOutOfBoundsException. Re-export with 'Relative Index' OFF" % (negative, first_bad))
    if zero_or_range:
        report.fail("%d indices are 0, non-numeric, or point past the defined vertices "
                    "(first near line %d)" % (zero_or_range, first_bad))
    if not negative and not zero_or_range:
        report.ok("all face indices positive and in range")
    if non_tri:
        report.warn("%d non-triangle faces — re-export with 'Triangulated Mesh' ON" % non_tri)
    if counts["vn"] == 0 or not face_has_normal:
        report.warn("missing normals (vn) — lighting will look flat; export with 'Write Normals' ON")

    base = os.path.splitext(path)[0]
    folder = os.path.dirname(path)
    textured = bool(mtllibs) or any(os.path.exists(base + e) for e in (".png", ".jpg", ".jpeg"))
    if textured and (counts["vt"] == 0 or not face_has_uv):
        report.warn("has a material/texture but no UVs (vt) — texture will not map; export 'UV Coordinates' ON")
    for lib in mtllibs:
        mtl = os.path.join(folder, lib)
        if not os.path.isfile(mtl):
            report.warn("mtllib '%s' not found next to the .obj" % lib)
            continue
        with open(mtl, encoding="utf-8", errors="replace") as m:
            for line in m:
                if line.strip().startswith("map_Kd"):
                    tex = line.strip()[6:].strip().split()[-1] if line.strip()[6:].strip() else ""
                    if tex and not os.path.isfile(os.path.join(folder, tex)):
                        report.warn("texture '%s' (map_Kd in %s) not found" % (tex, lib))


# ----------------------------------------------------------------- main ---

def main():
    report = Report()
    args = sys.argv[1:]
    if args and args[0] in ("-h", "--help"):
        print(__doc__)
        sys.exit(0)
    if args:
        files = expand_args(args)
        scope = "given paths"
    else:
        print("== check_assets: team-added files in data/ (vs %s)" % BASELINE_TAG)
        files = team_added_files(report)
        scope = "data/ since %s" % BASELINE_TAG
    files = [p for p in files if os.path.basename(p) != ".DS_Store"]

    if not files:
        print("  No team-added assets found in %s — nothing to check yet." % scope)
    total = 0
    team_totals = {}
    for path in files:
        if not os.path.isfile(path):
            continue  # deleted in working tree
        size = os.path.getsize(path)
        total += size
        parts = os.path.normpath(os.path.relpath(path, os.getcwd())).split(os.sep)
        team = parts[1] + "/" if len(parts) > 2 and parts[0] == "data" else "(shared data/ root)"
        team_totals[team] = team_totals.get(team, 0) + size
        ext = os.path.splitext(path)[1].lower()
        rel = os.path.relpath(path, os.getcwd())
        print("  %s" % (path if rel.startswith("..") else rel))
        if ext in IMAGE_EXT:
            check_image(path, size, report)
        elif ext == ".obj":
            check_obj(path, size, report)
        elif ext in (".mtl",):
            report.ok("material file (checked together with its .obj)")
        elif ext in (".glsl", ".vert", ".frag"):
            report.ok("GLSL shader file (text, loaded with loadShader)")
        elif ext == ".json":
            report.ok("JSON text (exhibit data, loaded with loadJSONObject)")
        elif ext in (".otf", ".ttf"):
            report.ok("font file %.2f MB" % (size / MB))
        elif ext == ".txt":
            report.ok("text file (e.g. a font licence)")
        else:
            report.warn("unexpected file type '%s' in exhibition assets" % ext)

    print("  Total %s: %.2f MB" % (scope, total / MB))
    # The budget is per team (AGENTS.md 3.4.7: files in the team's subfolder)
    for team in sorted(team_totals):
        print("  %s %.2f MB" % (team, team_totals[team] / MB))
        if team_totals[team] > TOTAL_FAIL_BYTES:
            report.fail("%s over %d MB budget" % (team, TOTAL_FAIL_BYTES / MB))
        elif team_totals[team] > TOTAL_WARN_BYTES:
            report.warn("%s over %d MB recommended budget" % (team, TOTAL_WARN_BYTES / MB))
    print("  -> %s (%d FAIL, %d WARN)" % ("FAIL" if report.fails else "PASS", report.fails, report.warns))
    sys.exit(1 if report.fails else 0)


if __name__ == "__main__":
    main()
