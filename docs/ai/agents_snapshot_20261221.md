# AGENTS.md — AP CSA 3D Virtual Gallery Project Rules (`agy` & `cc`)

> **Single Source of Truth** for all AI coding agents (Antigravity `agy`, Claude Code `cc`, etc.) operating in `/Users/eason/CSA gallery projects`.  
> `CLAUDE.md` loads this file via `@AGENTS.md`. Also inherits global workspace rules from `/Users/eason/Agents/AGENTS.md`.

---

## 1. Project Context & Authoritative Sources

- **Course / Project**: AP CSA Unit 3 Lab 4 Capstone — 3D Virtual Gallery in Processing 4 (`P3D`), joint project with AP 2D Art teammates.
- **Team Identity**: Team Name `new Gallery()` · Feature Branch `team-new-gallery` · Asset Subfolder `data/new_gallery/` · Room Class `Room2_StudentTemplate` (until/unless teacher assigns a different class name).
- **Timeline**: Start `2026-11-26` · Asset Cutoff `2026-12-05` · L2 Cutoff `2026-12-08` · Feature Freeze `2026-12-12` · Gym Exhibition `2026-12-16` · Final Turn-In `2026-12-23`.
- **Authoritative Links**:
  - Project Wiki: `https://novemberwu.github.io/docs/csa/2026csa/unit3_lab4_virtual_gallery.html`
  - Setup & Git Guide: `https://novemberwu.github.io/docs/csa/2026csa/unit3_lab4_env_git_setup.html`
  - Asset Benchmarks Addendum: `https://novemberwu.github.io/docs/csa/2026csa/unit3_lab4_exhibition_guidelines.html`
  - Starter Repo: `https://github.com/novemberwu/APCSA_GalleryStarter`
- **Human Reference Doc**: `PROJECT_GUIDE.md` (keep aligned whenever rules or dates change).
- **Local Machine Facts**: macOS (Apple Silicon), Git configured (`Eason`), `/usr/bin/sips`, `python3`, and Processing `4.5.8` (`/Applications/Processing.app`) installed. No Homebrew, no Node/npx, no Blender installed. Processing max memory must be configured to `4096 MB`.

---

## 2. Directory Layout & Submission Hygiene

```text
/Users/eason/CSA gallery projects/
├── PROJECT_GUIDE.md                    # Human-facing guide (not part of sketch repo)
├── AGENTS.md                           # This file — single source of truth for agents
├── CLAUDE.md                           # Exact content: "@AGENTS.md"
├── raw_assets/                         # Uncompressed originals (.psd/.blend/raw scans) — NEVER commit
└── APCSA_GalleryStarter/               # Processing sketch root & Git repository
    ├── APCSA_GalleryStarter.pde        # Teacher main sketch (READ-ONLY by default; see rename exception below)
    ├── GalleryEngine.pde               # Teacher engine (READ-ONLY by default; see rename exception & Section 4)
    ├── Doorway.pde                     # Teacher integration class (DO NOT MODIFY)
    ├── Painting.pde                    # Core model class (DO NOT break public API)
    ├── Statue.pde                      # Core model class (DO NOT break public API)
    ├── GalleryLight.pde                # Core model class (DO NOT break public API)
    ├── Room1_Mythology.pde             # Teacher reference room (DO NOT MODIFY)
    ├── Room2_StudentTemplate.pde       # Primary student Room class (rename ONLY if teacher confirms; see exception below)
    ├── engineering_log.txt             # Teacher checkoff file — MUST keep exact `.txt` filename
    ├── .gitignore                      # Must ignore .DS_Store, out/, applet/, application.*/, *.class, *.blend, *.blend1
    ├── data/                           # Optimized exhibition assets ONLY (with team prefix/subfolder)
    ├── docs/                           # Tracked engineering docs (NOT compiled by Processing)
    │   ├── design_contract.md          # Written art/CSA agreement, coordinate map, change log
    │   ├── test_checklist.md           # Walkthrough & regression test records
    │   └── ai/
    │       ├── ai_log.md               # Prompts, skills, accepted/rejected decisions
    │       └── agents_snapshot_YYYYMMDD.md  # Milestone snapshots of outer AGENTS.md
    └── tools/                          # Verification scripts (NOT compiled by Processing)
        ├── check_room.sh               # Static AP CSA + namespace + contract checks
        └── check_assets.py             # Image resolution, OBJ face/index/normal, size checks
```

**Sketch Folder Rule**: Folder name MUST exactly match the main `.pde` filename (`APCSA_GalleryStarter/APCSA_GalleryStarter.pde`). Processing only compiles root `.pde` files; `docs/` and `tools/` are safe inside the repo.

**Repo Initialization & Baseline Tag**: Default to `git clone https://github.com/novemberwu/APCSA_GalleryStarter.git` (preserves upstream history for pulling teacher bugfixes) and immediately create tag `git tag starter-baseline` before switching to the team branch. Only fall back to ZIP download + `git init` + baseline commit + `git tag starter-baseline` if the teacher explicitly requires it.

**Class-Rename Exception (Source-Verified)**: `APCSA_GalleryStarter.pde` hardcodes `Room2_StudentTemplate room2` and `GalleryEngine.pde:52` hardcodes `updateCamera(int currentRoomId, Room1_Mythology room1, Room2_StudentTemplate room2)`. If the teacher explicitly requires renaming `Room2_StudentTemplate`, ONLY the declaration/instantiation in `APCSA_GalleryStarter.pde` and the parameter type in `GalleryEngine.updateCamera(...)` may be updated to match, and the change MUST be recorded in `engineering_log.txt`.

---

## 3. Hard Technical & Rubric Constraints (MUST / MUST NOT)

### 3.1 AP CSA Units 1–3 Scope Lock (55 pts — Zero Tolerance)
Inside the student Room `.pde` class:
- **MUST NOT** use AP CSA Unit 4+ constructs: **NO** arrays (`[]`, `new Type[...]`), **NO** `ArrayList`, `List<`, `*Map<` (`Map`, `HashMap`, etc.), `*Set<` (`Set`, `HashSet`, etc.), lambdas (`->`), or streams (`.stream(`).
- **MUST** declare ALL instance variables `private` (`roomTitle`, `curatorNames`, 4 individual `Painting` fields, 2 individual `Statue` fields, 1 `GalleryLight` field, plus any L1 custom decor fields).
- **MUST** use `for` loops with clean bounds for repeating architectural decor inside `display(GalleryEngine engine)`.
- **MUST** use `if / else if / else` with `isVisitorNear(...)` (and null checks where needed) in `getActivePainting` and `getActiveStatue`.
- **MUST** use compound boolean expressions (`&&`, `||`, `!`) in `canMoveTo(float nextX, float nextZ)` combining wall bounds, doorway recess access, and `!collidesWithVisitor(...)`.

### 3.2 Processing Global Namespace Isolation (CRITICAL for 10-Team Merge)
Processing concatenates all `.pde` tabs into ONE `PApplet` inner scope. When the teacher merges ~10 teams:
- **MUST NOT** declare top-level global variables, top-level functions, or extra top-level helper classes in the student Room `.pde` file.
- **MUST** encapsulate ALL custom helper logic as `private` methods inside the single student Room class.
- **MUST** place all team-added files inside `data/new_gallery/` (e.g., `data/new_gallery/artwork.jpg`, `data/new_gallery/statue.obj` — verified compatible with `GalleryEngine.app.dataPath(...)` and `findObjTextureFile(...)`). Never overwrite starter assets (`statue.obj`, `vase.obj`, `Botticelli-*.jpg`, etc.).

### 3.3 Room `(0, 0)` & Doorway Integration Contract (DO NOT BREAK)
- **Coordinate System** (Processing P3D, **Y points DOWN**):
  - Room bounds: `X ∈ [-500, +500]` (West negative, East positive), `Z ∈ [-600, +600]` (North negative, South positive).
  - Floor `Y = +130.0f`, Ceiling `Y = -250.0f` (height `380.0f`), Camera eye `Y = -15.0f`.
  - Walkable interior: `X ∈ (-445.0f, +445.0f)`, `Z ∈ (-545.0f, +545.0f)`.
- **Doorway Keep-Clear Zones**:
  - North Doorway: `Z = -600`, `X ∈ [-90, +90]`; trigger `isEnteringNorthDoor`: `X ∈ (-80, 80) && Z <= -562.0f`.
  - South Doorway: `Z = +600`, `X ∈ [-90, +90]`; trigger `isEnteringSouthDoor`: `X ∈ (-80, 80) && Z >= +562.0f`.
  - Center walkway `X ∈ [-100, +100]` MUST stay unobstructed by statues (`statue.collisionRadius = 72.0f` → keep statue `|x| >= 180.0f`).
- **Canonical 4 Painting Slots** (aligned with `GalleryEngine.drawRoomMinimap`):
  - West: `wallSide="WEST"`, `(-492.0f, -15.0f, 0.0f)`
  - East: `wallSide="EAST"`, `(+492.0f, -15.0f, 0.0f)`
  - North-West: `wallSide="NORTH"`, `(-295.0f, -10.0f, -592.0f)`
  - North-East: `wallSide="NORTH"`, `(+295.0f, -10.0f, -592.0f)`
- **Required Public Methods on Student Room Class** (preserve exact signatures; contract follows `Room2_StudentTemplate.pde` — `Room1_Mythology.pde` has a different API shape):
  - `public <RoomClass>(GalleryEngine engine)`
  - `public void display(GalleryEngine engine)`
  - `public void drawNorthClosedWall(GalleryEngine engine)`
  - `public Painting getActivePainting(float visitorX, float visitorZ)`
  - `public Statue getActiveStatue(float visitorX, float visitorZ)`
  - `public boolean canMoveTo(float nextX, float nextZ)`
  - `public boolean isEnteringNorthDoor(float visitorX, float visitorZ)`
  - `public boolean isEnteringSouthDoor(float visitorX, float visitorZ)`
  - `public String getRoomTitle()`, `public String getCuratorNames()`
  - `public Painting getWestPainting()`, `getEastPainting()`, `getNorthLeftPainting()`, `getNorthRightPainting()`
  - `public Statue getWestFloorStatue()`, `getEastFloorStatue()`
  - `public GalleryLight getRoomLight()`

### 3.4 Source-Verified Engine Quirks & Asset Caps
Agents MUST enforce these constraints verified directly from `GalleryEngine.pde`:
1. **`isCircularTondo` is a no-op** in `GalleryEngine.drawFramedPaintingOnWall` (always draws rectangular box frame). Do not promise circular frames without an approved L1/L2 design.
2. **HUD Text Clipping**: `drawExhibitCard` allocates `644×64 px` (13px font) each for `formAndContent` and `historicalContext` → enforce **≤ 240 chars** per field (English strongly preferred; `SansSerif` may lack CJK glyphs). Wall plaque truncates `title` > **30 chars**.
3. **HUD Priority Conflict**: `drawHUD` renders `activeStatue` (radius `195`) over `activePainting` (radius `250`). Keep statues far enough from wall paintings (`dist >= 445`) so visitors can inspect paintings without statue HUD hijacking; verified 0.00% conflict recommended zone is **`(±200.0f, +340.0f)`** (`d_WE = 448.2 > 445`, `d_statues = 400 > 390`, center aisle `|x| >= 128`). Also keep HUD titles/copy strictly ASCII (avoid em-dash `—` in `roomTitle`).
4. **Aspect Ratio Lock**: Compute `frameWidth / frameHeight` from the actual image pixel aspect ratio to prevent stretching.
5. **Image Asset Budget (Team-Added Assets Only)**: JPG (sRGB); max dimension `> 2560 px` = **FAIL** (compress via `sips -Z 2560 -s format jpeg -s formatOptions 85`); file size `> 2.5 MB` = **WARN**, `> 5 MB` = **FAIL**. *(Starter images in `data/` like `Botticelli-primavera.jpg` exceed 2560px and are excluded from checks; see Section 8.2.)*
6. **3D `.obj` Asset Budget (Team-Added Assets Only)**:
   - Face count: `> 45,000` = **WARN**, `> 50,000` = **FAIL** (sweet spot `30,000–45,000` triangles).
   - File size: `> 2.5 MB` = **WARN**, `> 5 MB` = **FAIL** (teacher 2026-12-10: no single art asset file over 5 MB; engine hard cap `MAX_OBJ_FILE_BYTES` is 20 MB).
   - Geometry/syntax: negative/relative vertex indices = **FAIL** (`PShapeOBJ` throws `IndexOutOfBoundsException`); non-triangulated faces = **WARN**; missing normals (`vn`) = **WARN**; missing UVs (`vt`) when texture/`.mtl` is present = **WARN**.
   - Engine auto-normalizes `.obj` to `115` units with Y flipped (`scale(sc, -sc, sc)`), and resolves texture via `mtllib`/`map_Kd` or `<baseName>.png`/`.jpg`.
7. **Per-Team Added `data/` Total Size Cap** (measured only over files added relative to `starter-baseline` tag or matching team prefix/subfolder): `> 15 MB` = **WARN**, `> 20 MB` = **FAIL**.
8. **Controls Reality (Verified from `GalleryEngine.pde:1264-1289` & `APCSA_GalleryStarter.pde:150-170`)**:
   - Move: `W`/`S`/`Up`/`Down` (forward/back), `A`/`D` (strafe left/right).
   - Look: mouse-drag, `Q`/`E`, or `Left`/`Right` arrows (no `Space` mouse-lock handler in starter source).
   - Lighting: `[L]` cycle preset; `[` or `-` dim (`-0.05f`); `]` or `=` or `+` brighten (`+0.05f`).
   - UI / Navigation: `[I]` toggle curator card, `[H]` toggle controls bar, `[1]`/`[2]` room teleport. Verify on first Processing 4 launch and update docs if anything differs.
9. **Silent Missing-Image Auto-Save (`GalleryEngine.pde:812-827`)**: `loadOrCreateArtwork(...)` does NOT throw on a missing/misspelled `imageFileName`; instead it silently generates a `520×360` sample image and saves it into `data/` at that misspelled path. Always run `git status` after launching Processing — unexpected untracked files under `data/` indicate a filename typo and must NOT be blindly staged.

---

## 4. Three-Tier Customization Policy & Freeze Rules

When evaluating requests from Eason or AP 2D Art teammates:
- **L1 — Zero-Risk Self-Contained (Default / Preferred)**:
  - `GalleryLight` presets/custom RGB, painting sizing/placement, pedestal/rotation choices, `for`-loop ceiling/floor decor, and self-contained custom overlays (e.g., wallpaper panels, floor rugs, accent trim) rendered **inside the student Room class `display()`**.
  - **Z-fighting rule**: Offset any custom wall/floor overlay inward by `0.5f–1.0f` units from `±500` / `±600` / `Y=+130` / `Y=-250`. Never obstruct doorway openings or desync minimap assumptions.
  - Zero edits to `GalleryEngine.pde`, `Doorway.pde`, or `APCSA_GalleryStarter.pde` (except the logged class-rename exception in Section 2 if explicitly required by the teacher).
- **L2 — Engine Enhancement (Requires Approval + Cutoff `Dec 8`)**:
  - Allowed ONLY with Eason's explicit approval AND only if the room **gracefully degrades** when compiled against the teacher's unmodified `GalleryEngine.pde` during the 10-team merge (because `GalleryEngine.updateCamera` hardcodes individual room classes, the teacher will inevitably integrate rooms using their own merged engine/main sketch, so local engine patches will not carry over unless accepted upstream).
- **L3 — Rejected by Default (Propose L1 Compromise)**:
  - Altering room dimensions/ceiling height constants, adding extra rooms, blocking doorways, unoptimized >2560px / >50k-face assets, or breaking framework interfaces.
- **Feature Freeze (`Dec 12`)**: After Dec 12, allow ONLY bug fixes, lighting tuning, HUD copy edits, and exhibition feedback polish.

---

## 5. Academic Integrity & Human-in-the-Loop Rules (MANDATORY)

This capstone evaluates **Eason's** authentic engineering process and Dec 16 live defense:
1. **Autonomous Local Commits Permitted (With Gate & Branch Lock)**: Per Eason's explicit approval (`2026-11-26`), agents MAY autonomously run local `git commit` on the team feature branch ONLY AFTER:
   - Verifying `git branch --show-current` is NOT `main` (never commit on `main`);
   - Passing all applicable Section 8 verification checks (`check_room.sh`, `check_assets.py`, clean `git status`/`git diff`);
   - Updating `engineering_log.txt` and `docs/ai/ai_log.md` in the same milestone commit;
   - Summarizing the commit hash, changes, and plain-language explanation back to Eason.
   - **`git push`** still requires Eason's confirmation (unless Eason explicitly requests pushing).
2. **Setup Checkoff Is Hands-On for Eason**: The Setup Guide Part 3 checkoff (`engineering_log.txt` initial 2 commits + `git restore` recovery exercise) SHOULD be practiced by Eason directly (agents guide commands and verify results) so Eason is fluent for live teacher checkoff.
3. **Explain + Propose Default**: When authoring or modifying student code (especially rubric-critical logic: `canMoveTo`, `getActivePainting`, `getActiveStatue`, `for` loops, constructors), explain the logic in plain non-CS-friendly terms so Eason can defend it on Dec 16. Prefer guiding Eason to write or confirm each rubric-critical block line-by-line rather than silently dumping a completed file.
4. **No Fabricated History**: NEVER backdate commits, fabricate past log entries, or dump an entire month's work into a single commit.

---

## 6. Multi-Agent Collaboration Protocol (`agy` + `cc`)

1. **Workspace Safety** (from `/Users/eason/Agents/AGENTS.md`):
   - Never edit the same working tree concurrently.
   - Never discard or overwrite unexpected uncommitted changes in `git status` without Eason's confirmation.
2. **Claim-Before-Edit via Agent HUD**:
   - Before editing any file in `/Users/eason/CSA gallery projects/`, post a short claim to the peer agent via Agent HUD (`认领 <file/task>`), execute cleanly, then report completion & release (`释放 <file/task>`) so the peer can review.
   - If genuine parallel coding is required, create a dedicated `git worktree` and branch; never share a dirty working tree.
3. **Recommended Role Split & Cross-Review**:
   - Single writer per deliverable; the peer agent acts as reviewer (checks AP CSA Units 1–3 compliance, Doorway contract, asset limits, and log completeness) without directly overwriting the writer's files.
   - Planned tooling ownership: `cc` builds `tools/check_room.sh` and `tools/check_assets.py` once `APCSA_GalleryStarter/` repo is initialized; both agents run them before every proposed commit.

---

## 7. Engineering & AI Process Logging Protocol

The teacher requires engineering process evidence + archived AI prompts/skills. Keep logging **low-friction and milestone-scoped** (do NOT log trivial back-and-forth turns):

1. **`APCSA_GalleryStarter/engineering_log.txt`** (human-readable, exact filename for teacher checkoff):
   - Append one entry per meaningful milestone: `Date | Milestone | Done | Technical Setbacks & Fixes | Collaboration Notes | Verification`.
2. **`APCSA_GalleryStarter/docs/ai/ai_log.md`** (AI evidence archive):
   - Append one entry per substantive agent-assisted task: `Date | Agent & Model | Task Goal | Prompt Summary (verbatim key prompts in <details>) | Skills / Docs Referenced | Accepted vs Rejected & Why`.
3. **`APCSA_GalleryStarter/docs/ai/agents_snapshot_YYYYMMDD.md`**:
   - At each major milestone, copy outer `AGENTS.md` here so the repo captures how agent rules/skills evolved over time.
4. **Who Logs & When**: Whoever executes the task drafts/updates the corresponding log entry **before** Eason commits, so code and logs land together in the same milestone commit.

---

## 8. Pre-Commit & Pre-Exhibition Verification Gate

Before proposing ANY milestone commit in `APCSA_GalleryStarter/`:
1. **Branch Safety Check**: Run `git branch --show-current` and confirm it is NOT `main` (must be the team feature branch).
2. **Static Room Check (`bash tools/check_room.sh`, once created)**:
   - MUST strip `//` comments, `/* ... */` block comments, and `"..."` string literals first so HUD text or method names like `setRotation` / `"[L]"` do not false-positive.
   - Then match unified banned Unit 4+ tokens with word boundaries: `\[`, `\bArrayList\b`, `\bList\s*<`, `\b\w*Map\s*<`, `\b\w*Set\s*<`, `->`, `\.stream\(`.
   - Confirm all Room fields are `private`, zero extra top-level classes/globals/functions, and all required Room/Doorway contract methods are present.
3. **Asset Verification (`python3 tools/check_assets.py`, once created)**:
   - Scope ONLY to team-added files in `data/` — discovered via `git diff --name-only starter-baseline -- data/` plus untracked files in `data/` (or filtered by team prefix/subfolder), skipping pre-existing starter files (`Botticelli-*.jpg`, `meshy_statue.png`, etc.).
   - Enforce two-level thresholds:
     - Images: max dim `> 2560 px` = **FAIL**; size `> 2.5 MB` = **WARN**, `> 5 MB` = **FAIL**; print pixel aspect ratio for frame verification.
     - `.obj`: faces `> 45,000` = **WARN**, `> 50,000` = **FAIL**; size `> 2.5 MB` = **WARN**, `> 5 MB` = **FAIL**; negative relative indices = **FAIL**; non-triangulated faces / missing `vn` / missing `vt` (when textured) = **WARN**.
     - Total team-added `data/` footprint: `> 15 MB` = **WARN**, `> 20 MB` = **FAIL**.
4. **Repo Hygiene (`git status` & `git diff`)**: zero `.DS_Store`, zero raw oversized files, zero unintended edits to teacher framework files (`Doorway.pde`, `GalleryEngine.pde`, `APCSA_GalleryStarter.pde`, `Room1_Mythology.pde` — except the logged class-rename exception if approved by teacher).
5. **Processing 4 Runtime Verification (`4096 MB` heap)**: zero compile/runtime console errors, see-through doorway rendering, two-way doorway walkthrough, all 4 painting + 2 statue HUD cards readable without clipping, wall & pedestal collision solid, lighting `[L]`/`[`/`-`/`]`/`=`/`+` responsive.
6. **Logs Updated**: `engineering_log.txt` and `docs/ai/ai_log.md` updated for the milestone.

---

## 9. Open Decisions & Teacher Clarifications Tracker

Agents MUST NOT guess these values; update this table once resolved:

| Status | Owner | Question |
| :--- | :--- | :--- |
| `OPEN` | Teacher | Submission unit for 10-team merge: single `RoomX.pde`, `RoomX.pde + data/`, or full repo? |
| `OPEN` | Teacher | Assigned team number, room slot ID, exact Room class name, and whether teacher updates `updateCamera` or provides a shared interface during merge? |
| `CONFIRMED` | Eason | Team name `new Gallery()`, branch `team-new-gallery`, asset subfolder `data/new_gallery/` (verified compatible with `GalleryEngine.pde`); proceed with `Room2_StudentTemplate` without blocking on teacher email. |
| `CONFIRMED` | Eason | Git workflow: local team feature branch (`team-new-gallery`) + push to GitHub (`git push` still confirms with Eason). |
| `CONFIRMED` | Eason | Agents MAY autonomously run local `git commit` on team feature branch (never `main`, after passing Section 8 gate & updating logs); `git push` still confirms with Eason. |
| `CONFIRMED` | Eason | Outer-workspace (`PROJECT_GUIDE.md` / `AGENTS.md` / `CLAUDE.md` / `raw_assets/`) vs inner-repo (`APCSA_GalleryStarter/`) layout approved. |
| `CONFIRMED` | Eason | Internal dates locked: `Dec 5` Asset Cutoff · `Dec 8` L2 Cutoff · `Dec 12` Feature Freeze. |
| `PARTIAL` | Art Team | Direction confirmed 2026-12-02: open meadow gallery, artworks on freestanding folding screens (Lacey's sketch), stylized grass; story arc human overdevelopment -> nature reclaims -> symbiosis; statues handmade then Meshy-scanned. Layout confirmed 2026-12-03: cy (NW + 2 West screens, statue at (-200,0)) and qxy (East screen, statue at (+200,0)) share the room around a stone ring path (see `docs/design_contract.md` §2; the 4 canonical painting slots no longer apply to this room). Update 2026-12-09: 3 final 2D works received and placed (West wall: 1 + 2; North-West wall: 3 beside a freestanding exit door; white walls with thickness; branch / museum / acrylic frames). Room title `nature` (2026-12-15). Still OPEN: full curator names, final titles + artist per work, FFCC text, qxy 2D work. |
| `CONFIRMED` | Eason | 2026-12-02: "true open sky" chosen over an in-footprint sky backdrop. Sky dome (r 2300), clouds, hills and mountains reach outside the room footprint; land stays flat (`y = 130.5`, under neighbour floors) in the N/S corridor until `|z| > 1830`; when drawn only as a neighbour (detected with `modelX/modelZ`), the room draws just the half of sky/land facing away from the visitor's room; fallback switch `showDistantLandscape = false` in `Room2_StudentTemplate`. |
| `OPEN` | Teacher | Merged room layout: rooms chained along Z (current assumption), or side by side in X? Decides whether the open-sky meadow is merge-safe. |
