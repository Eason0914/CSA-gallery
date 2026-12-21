# Submission Guide — Team `new Gallery()` (`nature`)

**Course:** AP Computer Science A Unit 3 Lab 4 Capstone (Joint with AP 2D Art)  
**Repository:** `https://github.com/Eason0914/CSA-gallery` (branch: `team-new-gallery`, baseline tag: `starter-baseline`)  
**Team Members:** Cao Yi & Qian Yixi (AP 2D Art), Wang Yixuan (Eason) & Yan Zexuan (Chris) (AP CSA)  
**Room Class:** `Room2_StudentTemplate.pde` (`nature`)  
**Asset Directory:** `data/new_gallery/` (`12.64 MiB` total)

## Quick Start

1. Open Processing 4 (`4.5.8` tested on both macOS and Windows).
2. Set maximum memory to **`4096 MB`** (`Preferences` -> `Increase maximum available memory to: 4096`).
3. Open `APCSA_GalleryStarter.pde` inside the `APCSA_GalleryStarter/` folder (folder name matches main `.pde` file) and click **Run**.

### Controls

| Key | Action |
| :--- | :--- |
| `W` / `A` / `S` / `D` or `Up` / `Down` | Move forward / backward / strafe |
| Mouse drag or `Q` / `E` / `Left` / `Right` | Look around |
| `1` / `2` / `3` | Teleport to Room 1 (Botticelli), Room 2 (`nature`), or Room 3 (`The Unwritten Atlas`) |
| `V` | Focus straight-on on a nearby painting, or orbit a nearby sculpture (`V` or walk to exit) |
| `T` | Toggle continuous Exhibition Auto-Tour across Rooms 2 & 3 (any move/drag pauses) |
| `L`, `[` / `-`, `]` / `=` / `+` | Cycle room lighting preset and adjust intensity |
| `I` / `H` | Toggle exhibit card / bottom controls bar |

## Rubric-to-Evidence Map

| Rubric Area | Max | Primary Evidence |
| :--- | :---: | :--- |
| **A1. Encapsulation & Composition (Unit 3)** | 15 | `Room2_StudentTemplate.pde`: all fields `private`, 4 `Painting` + 2 `Statue` + 1 `GalleryLight`, single top-level class, zero globals; `tools/check_room.sh` PASS (0 FAIL, 0 WARN) |
| **A2. Constructors, Overloading & 3D Placement (Unit 3)** | 15 | Overloaded 1-param -> 2-param `Room2_StudentTemplate` constructor via `this(engine, 1.15f)`; 11-arg `GalleryLight`; aspect ratio error <= 0.11%; doorways and center aisle clear |
| **A3. Iterative Architectural Decor (Unit 2)** | 10 | `for` loops in `display()` (28 ring stones, 4+4 gate stones, 4 ruined stumps, 4 wind bands) plus nested `for`/`while` loops in scenery and text wrap |
| **A4. Selection, Proximity & Collision (Unit 2)** | 15 | `getActivePainting` / `getActiveStatue` (`if / else if / else`, null guards, `[V]` painting and statue HUD locks, nearest-work tie-breakers); `canMoveTo` (`&&`, `||`, `!`); exact `starter-baseline` Doorway methods; zero ternary `? :` operators |
| **B1. Design, Planning & Interface Contract** | 10 | `docs/design_contract.md` (theme, coordinate map, L1/L2/L3 decisions, change log), `docs/code_guide.md`, `docs/defense_qa.md` |
| **B2. Git Version Control & Incremental SDLC** | 15 | Dedicated `team-new-gallery` branch (`main` untouched at `starter-baseline`), incremental multi-week commits by 2 authors, clean `.gitignore`, `engineering_log.txt`, `docs/ai/ai_log.md`, `docs/ai/agents_snapshot_*.md` |
| **B3. Testing, Verification & Asset Optimization** | 10 | `docs/test_checklist.md`, `tools/check_room.sh`, `tools/check_assets.py` (fixed CWD calculation), 30/30 live Processing 4.5.8 assertions PASS, 12/12 `starter-baseline` parity assertions PASS, 2-cycle 60 FPS Auto-Tour sim (0 collisions) |
| **C1. AP 2D Art Curatorial & Visual Quality** | 10 | Cohesive `nature` theme, custom frames (branch / museum metal / acrylic), water-ripple stone base, unified dusk meadow with Room 3, bilingual acrylic plaques, HiDPI statue preview thumbnails, titles 7-22 chars (<= 30), FFCC copy 137-188 chars (<= 240) |

## Standalone Room 2 Compatibility

Although this repository launches as a 3-room live showcase (Rooms 1 `<->` 2 `<->` 3 with stencil portals and Auto-Tour), **Team `new Gallery()`'s deliverable (`Room2_StudentTemplate.pde` + `data/new_gallery/`) does not depend on any edits to teacher framework files**. Dropping those two items into an unmodified `starter-baseline` (`ff8d633`) checkout builds cleanly (`Processing.exe cli --build` exit `0`) and passes 12/12 live runtime assertions.

## Known Tradeoffs

1. **Joint 3-Room Framework Changes:** Files modified relative to `starter-baseline` (`APCSA_GalleryStarter.pde`, `GalleryEngine.pde`, `Painting.pde`, `Statue.pde`, `Room1_Mythology.pde`) support the joint PR #1 stencil-portal exhibition with Room 3 and the `[T]` Auto-Tour. Room 2's own `isEnteringNorthDoor` and `isEnteringSouthDoor` remain byte-identical to `starter-baseline`.
2. **Partner Team Room 3 Files:** `Room3_UnwrittenAtlas.pde`, `DuskCourtyard.pde`, and `ExhibitInfo.pde` belong to the partner team integrated via PR #1 (`4ab2348`) and are separate from Team `new Gallery()`'s grading scope in `Room2_StudentTemplate.pde`.
3. **Harmless Startup `.obj` Texture Warnings:** Teacher's `GalleryEngine.loadNormalizedObjStatue` passes bare texture basenames to `loadImage(...)`, which prints console messages for subfolder textures (`cy_sculpture.jpg`, `wrong_classification.jpg`, `ethereal-woman.jpg`, `fantasy-gown.jpg`). Processing's `.mtl` loader already binds and renders the textures properly (`cabinet.enableStyle()` keeps the cabinet style intact).
4. **Asset Budgets (Binary MiB vs Decimal MB):** `data/new_gallery/` totals `12.64 MiB` (largest file `wrong_classification.obj` at `4.45 MiB` / `4.66 MB`, `33,784` triangles). Partner directory `data/unwritten_atlas/` totals `13.78 MiB` (`ethereal-woman.obj` and `fantasy-gown.obj` are `4.86 MiB` and `4.88 MiB`, `44,999` triangles each, both under `check_assets.py`'s 5 MiB binary cap though decimal displays show `5.1 MB`). Shared CJK font `data/NotoSansCJK-SC-Gallery.otf` (`3.28 MiB`) includes `data/NotoSansCJK-LICENSE.txt`.
5. **Processing / Java APIs Inside Room 2:** `Room2_StudentTemplate.pde` uses `PShape`, `PShader`, `PGraphics`, `java.io.File` (already imported by starter `GalleryEngine.pde`), and `java.awt.Font` (avoids missing `"SansSerif.bold"` console warnings) strictly inside `private` methods with safe fallbacks. See `docs/code_guide.md` section 9.
