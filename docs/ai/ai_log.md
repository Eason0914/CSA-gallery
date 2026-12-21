# AI Engineering & Prompt Archive (`ai_log.md`)

> Records substantive AI-assisted tasks, key prompts, referenced skills/docs, and human/agent decisions as required engineering evidence for AP CSA Unit 3 Lab 4 Capstone.

---

## Entry 1 — 2026-11-26 · Project Requirements Audit, Engineering Standards & Repo Setup

- **Agents & Models**:
  - Antigravity (`agy`, Gemini 4 Neon) — primary researcher & documentation author
  - Claude Code (`cc`, Claude Opus 5.5) — cross-review partner via Agent HUD
- **Task Goal**:
  - Audit all official project docs (Wiki, Env/Git Setup Guide, Exhibition Asset Benchmarks Addendum), full starter codebase (`APCSA_GalleryStarter`), and teacher kickoff lecture notes.
  - Draft human-facing guide (`PROJECT_GUIDE.md`) and shared agent spec (`AGENTS.md` + `CLAUDE.md`), align via cross-review, clone starter repo, tag `starter-baseline`, and scaffold repo hygiene & docs.
- **Skills / Docs Referenced**:
  - Official Wiki (`unit3_lab4_virtual_gallery.html`)
  - Setup & Git Guide (`unit3_lab4_env_git_setup.html`)
  - Asset Benchmarks Addendum (`unit3_lab4_exhibition_guidelines.html`)
  - Starter Repo source (`APCSA_GalleryStarter.pde`, `GalleryEngine.pde`, `Doorway.pde`, `Painting.pde`, `Statue.pde`, `GalleryLight.pde`, `Room1_Mythology.pde`, `Room2_StudentTemplate.pde`)
  - Global shared workspace rules (`/Users/eason/Agents/AGENTS.md`)
- **Prompt Summary**:
  <details>
  <summary>Verbatim key prompts</summary>

  1. User kickoff prompt (2026-11-26): *"总结任务要求，制定任务规范，然后写一个专门给人读的文档，和一篇专门给 Agent （agy和cc）读的文档，放在CSA这个文件夹。可以跟cc讨论。然后计划下一步要干什么"* + official URLs + teacher kickoff lecture transcript.
  2. User confirmation prompt (2026-11-26): *"1.agent 可以自行提交 2.同意 3.采用 processing 下载好了"*

  </details>
- **Accepted vs Rejected & Why**:
  - **Accepted (from `agy` source audit)**: Enforced ≤ 240-char HUD text limit (`drawExhibitCard` 644×64 box), ≤ 30-char plaque title limit, aspect-ratio frame lock, statue-over-painting HUD priority separation, and documented that `isCircularTondo` is currently a no-op and `Space` mouse-lock is absent in starter source.
  - **Accepted (from `cc` cross-review)**:
    - Added Processing global namespace isolation rule (no extra top-level classes/globals/functions; `data/` prefix/subfolder) to avoid 10-team merge collisions.
    - Added explicit class-rename exception for `GalleryEngine.updateCamera` + `APCSA_GalleryStarter.pde`, proving L2 engine patches must degrade gracefully.
    - Scoped `check_assets.py` via `starter-baseline` tag so pre-existing oversized starter files (`Botticelli-primavera.jpg`, etc.) don't trigger false failures.
    - Unified banned AP CSA Unit 4+ tokens with comment/string stripping regex rules and concrete two-level `WARN`/`FAIL` asset thresholds.
  - **Adjusted (per Eason's decision)**: Updated initial "no autonomous git commit" draft rule to permit autonomous local `git commit` on team feature branch (never `main`, only after passing Section 8 gate and updating logs); kept `git push` human-confirmed.

---

## Entry 2 — 2026-11-26 · Pre-Commit Verification Tools (`tools/check_room.sh`, `tools/check_assets.py`)

- **Agents & Models**: Claude Code (`cc`, Claude Opus 5.5) — author; Antigravity (`agy`) — requester & reviewer via Agent HUD
- **Task Goal**: Build the two Section 8 gate scripts so every future commit can be checked automatically for AP CSA Unit 4 violations, merge-unsafe code, contract breaks, and oversized assets.
- **Skills / Docs Referenced**: `AGENTS.md` §3 and §8 (banned tokens, WARN/FAIL thresholds, `starter-baseline` scope); starter source (`Room2_StudentTemplate.pde`, `GalleryEngine.pde` texture/OBJ limits, `APCSA_GalleryStarter.pde` call sites).
- **Prompt Summary**:
  <details>
  <summary>Key prompt (agy → cc, Agent HUD)</summary>

  *"请你按之前的分工认领并编写 tools/check_room.sh（先剥离注释和字符串字面量，再带词边界匹配 Unit 4 token；检查字段 private、无多余顶层类/全局变量/全局函数、Doorway 与必需公开方法契约完整）和 tools/check_assets.py（仅扫描 starter-baseline 之后新增的 data/ 文件，两级 WARN/FAIL 阈值）……写完后自测，追加日志，确认分支非 main 后自行 git commit。"*

  </details>
- **Accepted vs Rejected & Why**:
  - Accepted: `check_room.sh` is a thin bash wrapper around system `python3 -I` (no installs needed); comment/string stripping keeps line numbers so errors point at the right line.
  - Accepted: Doorway methods are compared to the `starter-baseline` version instead of hard-coding numbers, so any edit to the teacher's DO-NOT-MODIFY block is caught.
  - Accepted: rubric shape checks (for-loop in `display`, `if/else if/else`, `&& || !`) are WARN only, because the starter template legitimately starts without them.
  - Added beyond the request: OBJ index range check (index 0 / past defined vertices), `.mtl` `map_Kd` texture existence check, warning when a starter asset is modified/deleted or a data/ file is git-ignored (would not be submitted); `check_assets.py PATH` mode to pre-check art deliveries in `../raw_assets/` before copying them in.
  - Not done: doorway keep-clear / overlap checks on actual coordinates — needs runtime values; left to the Processing walkthrough in `docs/test_checklist.md`.

---

## Entry 3 — 2026-11-27 · Team `new Gallery()` Skeleton & Placeholder Asset Pipeline

- **Agents & Models**:
  - Antigravity (`agy`, Gemini 4 Neon) — claimed `team-new-gallery` branch and implemented Day 2 Room2 skeleton + placeholder asset pipeline
- **Task Goal**:
  - Lock in team identity (`new Gallery()`, branch `team-new-gallery`, asset subfolder `data/new_gallery/`).
  - Implement a complete, runnable, AP CSA Units 1–3 compliant `Room2_StudentTemplate.pde` skeleton before art theme delivery so iterative SDLC commits progress cleanly.
- **Skills / Docs Referenced**:
  - `AGENTS.md` (§3.1–§3.4, §5, §8)
  - `GalleryEngine.pde` (plaque positioning `y + h*0.5f + 26`, `dataPath` subfolder resolution, HUD priority)
  - `Statue.pde` (full 11-param & overloaded 9-param constructors)
- **Prompt Summary**:
  <details>
  <summary>Verbatim key prompts</summary>

  1. User decision (2026-11-26): *"3 和 4 建文件夹和本地分支+推到 github"*
  2. User kickoff for Day 2 (2026-11-27): *"我说实话，这两个问题不重要，我们组叫new Gallery()，老师也还没回复，先继续吧"*

  </details>
- **Accepted vs Rejected & Why**:
  - **Accepted**: Used `data/new_gallery/` subfolder (verified compatible with `GalleryEngine.app.dataPath` and `findObjTextureFile`) and pre-generated 4 labeled placeholder JPGs via Python + `sips` so `GalleryEngine.loadOrCreateArtwork` does not write untracked placeholder PNGs at runtime and `tools/check_assets.py` is exercised end-to-end.
  - **Accepted**: Demonstrated BOTH `Statue` constructors (11-param for West `COLUMN` statue and overloaded 9-param for East `BLOCK` statue) to explicitly satisfy Unit 3 constructor-overloading rubric criteria.
  - **Adjusted**: Set North-West portrait painting to `y = -20.0f, h = 200.0f` instead of `y = -10.0f, h = 220.0f` after calculating plaque bottom (`y + h/2 + 41`) would otherwise clip into the floor (`y = +130`).

---

## Entry 4 — 2026-11-27 · Cross-Review Fix: 0% HUD Overlap Geometry & Overloaded Room Constructor

- **Agents & Models**:
  - Claude Code (`cc`, Claude Opus 5.5) — cross-review of `cb826e8` with 4-unit walkable-floor HUD priority simulation
  - Antigravity (`agy`, Gemini 4 Neon) — geometric verification & fix implementation
- **Task Goal**:
  - Eliminate statue-over-painting HUD hijacking discovered in cross-review, harden Unit 3 constructor-overloading compliance on `Room2_StudentTemplate`, and keep `roomTitle` strictly ASCII.
- **Skills / Docs Referenced**:
  - `GalleryEngine.pde` (`drawHUD` statue-over-painting priority, `195` vs `250` proximity radii)
  - `AGENTS.md` (§3.3, §3.4.2, §3.4.3)
- **Accepted vs Rejected & Why**:
  - **Accepted & Refined (`cc` Finding 1)**: `cc`'s grid simulation showed `(±210, -140)` hijacked 37% of West/East painting viewing points and proposed `(±200, +330)`. Mathematical check showed `(±200, +330)` still had `28/17,678` (0.16%) boundary overlap (`d_WE = 440.6 < 445`); shifted 10 units South to `(±200, +340)` (`d_WE = 448.2 > 445`, `d_SS = 400 > 390`) for strict `0/17,678 (0.00%)` overlap.
  - **Accepted (`cc` Finding 2)**: Added `public Room2_StudentTemplate(GalleryEngine engine, String lightPreset)` chained via `this(engine, "NATURAL_DAYLIGHT")` from the required 1-param constructor as double insurance for Unit 3 constructor overloading while keeping teacher integration 100% unchanged.
  - **Accepted (`cc` Minor)**: Replaced Unicode em-dash `—` in `roomTitle` with ASCII `-` for clean `SansSerif` rendering.

---

## Entry 5 — 2026-12-02 · Open Meadow Gallery Scene (v1)

- **Agents & Models**: Claude Code (`cc`, Claude Opus 5.5) — planning, implementation, screenshot verification. (No `agy` session was active on this project, so no Agent HUD claim was needed.)
- **Task Goal**: Turn the art team's first scene discussion (open meadow, no walls, artworks on boards/trees, stylized grass like their reference picture) into a runnable Room 2 without touching teacher files or breaking the merge contract.
- **Skills / Docs Referenced**: `AGENTS.md` §3.3–§3.4, §4 (L1/L2/L3), §8; `GalleryEngine.pde` (`begin3DScene` background + far clip, `handleMouseDragged` pitch limit, `drawStandardRoomWalls`, `drawFramedPaintingOnWall`, `drawTexturedQuad`, light fixture in `drawCeilingLightFixture`); `APCSA_GalleryStarter.pde` (neighbour room drawn at `z ± 1208`); `GalleryLight.pde` (11-arg custom constructor).
- **Prompt Summary**:
  <details>
  <summary>Verbatim key prompts</summary>

  1. Eason (2026-12-02), with Lacey's Procreate sketch + a stylized grass reference image: *"我跟艺术生稍微讨论一下这个博物馆的场景，我觉得可以先搭一下，以下是聊天记录：我有个idea就是把这个博物馆做成一个半开放的世界，比如说在一个草地上，四周没有围墙，那些艺术品就用一些牌子，或者树什么的放在那边展示……从人类过度开发侵占自然，到长时间过后自然植物吞没人造物品……最后达到一种共生于平衡吧……我们想要你做出来第二张图片这种草地的质感"*
  2. Eason's answers in plan mode: boundary = **"真正的开放天空"** (not the recommended in-room sky backdrop); painting holders = **"独立折叠展板 (推荐)"**.

  </details>
- **Accepted vs Rejected & Why**:
  - **Accepted (Eason's choice)**: true open sky with a dome and hills beyond our footprint, with the merge risk written down plus mitigations (flat N/S corridor, far ground at `y = 130.5`, `showDistantLandscape` fallback). `cc` had recommended the safer in-room sky backdrop; Eason preferred the immersion.
  - **Accepted**: all scenery built once as `PShape`s with deterministic `Math.sin` hashing (no global `random/noise` seeds that would affect other rooms); unlit vertex colors for a painterly look; stepping-stone and ruined-stump `for` loops replace the ceiling-beam / floor-medallion loops so the Unit 2 loop requirement stays in `display()`.
  - **Rejected**: adding `getY()` / frame-size getters to `Painting.pde` — the teacher's merged `Painting` would not have them, so our room would stop compiling; sizes are passed to `drawFoldingScreen(...)` instead.
  - **Rejected**: trees as painting holders for now (more modelling work, might cover the art); possible later.
  - **Verified by tool, not by eye only**: a scratch copy of the sketch with a screenshot-only main file captured 8 viewpoints and printed fps (~55); the repo's main sketch was not modified.

---

## Entry 6 — 2026-12-02 · Meadow v2: Strip Grass, Sunny Sky, Clouds, Mountains

- **Agents & Models**: Claude Code (`cc`, Claude Opus 5.5)
- **Task Goal**: Revise the v1 meadow per Eason's review and keep the scene merge-safe.
- **Prompt Summary**:
  <details>
  <summary>Verbatim key prompt</summary>

  *"草要做的更细腻柔和，密一些，就比较像长条形的，不要三角形。而且现在天气雾蒙蒙的，我想要比较阳光的蓝天白云，背景是绿色的群山"*

  </details>
- **Accepted vs Rejected & Why**:
  - **Accepted**: blades as 4-segment strips (`QUADS`) whose lean grows with `t*t` for a natural bend and whose width narrows to 30% (soft tip); 10-unit grid; colors with smaller dry/green contrast. Still built once as `PShape`s, measured ~55 fps.
  - **Accepted**: sky as a 4-stop gradient, clouds as rows of flat-bottomed squashed-sphere puffs (white top, blue-gray underside), all generated with `for` loops and `Math`, no image assets needed.
  - **Accepted (bug found by `cc` while planning mountains)**: v1's full sky dome would cut through the room two doors away in a 4+ room chain. Fixed with neighbour detection via `modelX/modelZ` and half-shapes (`skyNorth/skySouth`, `landNorth/landSouth`, `cloudsNorth/cloudsSouth`). Mountains are allowed in the N/S corridor only beyond `|z| = 1830`.
  - **Fixed after screenshot review**: bright streak on the north valley wall (path color leaking to the mountains + steep sun-facing slope).
  - **Not done**: drifting clouds (would move clouds across the half boundary); can revisit if wanted.

---

## Entry 7 — 2026-12-02 · Meadow v3: Reproducing a Reference Video's Look

- **Agents & Models**: Claude Code (`cc`, Claude Opus 5.5)
- **Task Goal**: Analyse a reference video and reproduce its feel in Room 2 as closely as Processing (Units 1-3, no teacher-file edits) allows.
- **Prompt Summary**:
  <details>
  <summary>Verbatim key prompts</summary>

  1. *"我想要这个视频里这种感觉，你拆解分析一下，然后尽量复刻"* (video sent from WeChat)
  2. *"你下载一个 FFMPEG 呗，以后也用得上"* → `cc` explained ffmpeg would not get past the macOS app-folder block and asked before downloading a third-party arm64 build; no download happened.
  3. *"我把这个视频另存为到桌面了"*

  </details>
- **Breakdown used** (16 frames extracted with a Swift + AVFoundation script into the session scratchpad, not the repo): saturated cerulean sky with towering cel-shaded cumulus (white tops, lavender bellies) and a low cloud bank; layered depth (snowy rocky peak -> bluish far range -> dark forested green mountains); a valley lower than the viewer with patchwork fields, round trees, orange-roofed village, windmill, pond; foreground of very bright lush grass with white/yellow wildflowers, a dirt path, boulders, a big framing tree; wind waves; a day-to-sunset color shift.
- **Accepted vs Rejected & Why**:
  - **Accepted**: cel shading via `sunFacing()` + `celColor()` (flat color steps) applied to all new geometry; one reusable `addBlob()` for clouds, tree crowns, rocks and the windmill cap.
  - **Accepted**: land height rewritten as valley drop + mountains + 4 `snowPeak()` terms; corridor rule kept so neighbour rooms stay untouched.
  - **Accepted**: 4 wind bands (`windBand()`), each swaying a quarter-cycle later, to imitate rolling gusts.
  - **Rejected**: copying the video's character (not ours, and not needed for a gallery); committing frames from the video (someone else's content).
  - **Deferred**: the sunset/lavender phase (would need a second pre-built color set or a time-of-day system).

---

## Entry 8 — 2026-12-02 · Meadow v4: Toon Shader, Comic Clouds/Trees, Sunset Switch

- **Agents & Models**: Claude Code (`cc`, Claude Opus 5.5)
- **Prompt Summary**:
  <details>
  <summary>Verbatim key prompt</summary>

  *"加上晚霞切换，还有，你这个云朵跟树木也太糙了吧？能不能学下视频那种漫画风的感觉？"*

  </details>
- **Accepted vs Rejected & Why**:
  - **Accepted**: a GLSL toon shader in `data/new_gallery/` (allowed team asset folder) instead of more polygons, because the comic look depends on crisp per-pixel light/shadow edges, which vertex colors cannot give. The Java side only uses `loadShader`, `shader`, `PShader.set` and `resetShader` — no arrays, no new top-level code.
  - **Accepted**: normal bending toward the crown/cloud centre (common stylized-tree trick) so many small lumps read as one big shaded volume.
  - **Accepted**: reuse the existing `[L]` key (teacher code calls `cyclePreset()`) as the time-of-day switch by reading `getPresetStyle()`; no teacher-file edits.
  - **Accepted**: `File.exists()` guard + plain-lighting fallback so a merge without the `data/` folder cannot crash the museum; tested by deleting the shader files in a scratch copy.
  - **Rejected**: inverted-hull outlines (needs face-culling through low-level OpenGL calls; rim-based ink in the shader is simpler and safe).
  - **Tuned after screenshots**: fish-scale cloud outlines, mostly-lavender backlit clouds, muddy sunset trees, red trunks, storm-gray fallback clouds.

---

## Entry 9 — 2026-12-02 · Painted Cloud Cards

- **Agents & Models**: Claude Code (`cc`, Claude Opus 5.5)
- **Prompt Summary**:
  <details>
  <summary>Verbatim key prompts</summary>

  1. *"云还是不够精细，看起来就像一个一个球，做得更一体化，过渡更柔和一点的，然后增加手绘的边缘纹理。后面的山地都是贴图比较空，可能等艺术生出完东西之后，我们可以再添加一些装饰"*
  2. *"我觉得现在云挺好的了，就是山那个贴图实在是太丑了"* (clouds accepted; mountains next)

  </details>
- **Accepted vs Rejected & Why**:
  - **Accepted**: clouds as procedurally painted textures on camera-facing cards (how anime backgrounds treat clouds) instead of more 3D puffs; generated in code so no image asset is needed.
  - **Accepted**: no arrays — density stored in a `PImage`, read with `get()`.
  - **Rejected**: drawing density with Java2D `blendMode(ADD)` sprites (renderer-dependent); manual stamping is deterministic.

---

## Entry 10 — 2026-12-02 · Painted Mountain Ranges

- **Agents & Models**: Claude Code (`cc`, Claude Opus 5.5)
- **Prompt Summary**:
  <details>
  <summary>Verbatim key prompt</summary>

  *"我觉得现在云挺好的了，就是山那个贴图实在是太丑了"*

  </details>
- **Accepted vs Rejected & Why**:
  - **Accepted**: mountains as painted panorama rings (same idea as the clouds) instead of a vertex-colored 3D mesh, because a painted backdrop can carry crisp ridgelines, snow, rock streaks and haze layers.
  - **Accepted**: "widening window" slope for shading so light/shadow follows small ridges at the top and big masses below (first attempt with one slope per column looked like folded paper — rejected after screenshot review).
  - **Accepted**: back-to-front layer painting into one `PImage` (no arrays) with per-layer haze.
  - **Accepted**: sky dome without depth writes (fixes peaks hidden beyond the dome radius); renamed `cloud_*.glsl` to `paint_*.glsl` since it now serves clouds and mountains.

---

## Entry 11 — 2026-12-02 · Blunt Grass Blades

- **Agents & Models**: Claude Code (`cc`, Claude Opus 5.5)
- **Prompt Summary**:
  <details>
  <summary>Verbatim key prompt</summary>

  *"那个艺术生问能弄成钝头的草吗（尖头的草看起来太碎了"*

  </details>
- **Accepted vs Rejected & Why**:
  - **Accepted**: near-constant blade width (taper 15% instead of 70%) + a 2-quad rounded cap aimed along the tip's tangent; wider blades so the field reads as fewer, fuller strips.
  - **Kept**: density, colors, wind bands, flowers.

---

## Entry 12 — 2026-12-02 · Ghibli-Style Meadow: Ground/Grass Blend, Clumps, Mounds

- **Agents & Models**: Claude Code (`cc`, Claude Opus 5.5)
- **Prompt Summary**:
  <details>
  <summary>Verbatim key prompt</summary>

  *"就感觉这个草和地面有很明显的色差，然后草长势和地面平整度可能过于齐整了（可以尝试拷打ai让它弄个吉卜力风格类似的草？"* (+ 2 stylized-grass reference images from the art team)

  </details>
- **Analysis of the references**: grass roots share the ground's color; growth is clumpy (tall/short, dense/thin, some dark clumps); ground is painted with brush strokes and is not flat; tufts fan out and lean together.
- **Accepted vs Rejected & Why**:
  - **Accepted**: single `meadowColor()` field for ground + grass + land (removes the two-layer look at the source).
  - **Accepted**: painted ground texture + bumped mesh, with bumps forced flat wherever objects stand or visitors walk on the path/doorways (no collision or placement change).
  - **Accepted**: growth field, fan-out + comb leaning, blade face turned perpendicular to its lean so blades bend over their flat side.
  - **Not done**: grass collision / walking through clumps (visual only, as before).

---

## Entry 13 — 2026-12-03 · Shared cy/qxy Layout + Stone Ring Path

- **Agents & Models**: Claude Code (`cc`, Claude Opus 5.5)
- **Prompt Summary**:
  <details>
  <summary>Verbatim key prompts</summary>

  1. *"就是3d那东西在中间，然后那个石板路就绕这个东西一圈（那个石径上除了石板的部分也放草吧（可以略微比两边的草矮一点"*
  2. *"cy和qxy是共用一个房间的，里面有cy的3个2d一个3d，和qxy的1个2d和一个3d。按图片这个俯视图安排"* (+ top-view sketch: yellow = path, green = 2D, blue = 3D, red = cy, black = qxy)

  </details>
- **Accepted vs Rejected & Why**:
  - **Accepted**: sketch layout as drawn; 4 Painting + 2 Statue fields kept for the rubric; 4th painting = second West screen (NE slot empty).
  - **Accepted**: ring path built with `for` loops (28 ring stones, 4 + 4 gate stones) and helper methods (`ringStoneX/Z`, `pathDistance`, `onSteppingStone`, `nearScreenSlot`), all private, no arrays.
  - **Kept**: teacher getter names; North/South doorways and centre aisle clear.
  - **Mistake + fix**: `python3 -I` hid the PIL module; the chained `git rm` still deleted the old placeholders. Regenerated the new ones immediately; nothing was lost (old files are in Git history).

---

## Entry 14 — 2026-12-03 · Muted Painted Grass Colors

- **Agents & Models**: Claude Code (`cc`, Claude Opus 5.5)
- **Prompt Summary**:
  <details>
  <summary>Verbatim key prompt</summary>

  *"是这些草颜色太亮还是都太高了吗（感觉甚是突兀，就是艺术生说想把草做成照片的样子"* (+ 2 stylized-grass reference renders)

  </details>
- **Analysis**: rendered a before view and compared it with the references. Ours: saturated lime green, bright yellow-white tips, every tuft randomly lighter/darker, white flower dots, thin blades. References: muted olive greens, nearly one tone per clump, light/shade in big soft patches, wide ribbon blades. Height was close enough.
- **Accepted vs Rejected & Why**:
  - **Accepted**: new muted palette in `meadowColor()` (ground + grass + nearby land all follow it), patch-based tuft shading, smaller root-to-tip gradient, wider blades, ~10% shorter ordinary grass, rarer muted flowers.
  - **Rejected for now**: distance fog in the shader, because the far land already has haze painted in and would be hazed twice.

---

## Entry 15 — 2026-12-03 · Oil-Paint Look (Kuwahara Filter)

- **Agents & Models**: Claude Code (`cc`, Claude Opus 5.5)
- **Prompt Summary**:
  <details>
  <summary>Verbatim key prompt</summary>

  *"草要更模糊，油画的感觉"*

  </details>
- **Accepted vs Rejected & Why**:
  - **Accepted**: screen-space smooth Kuwahara filter (`oil_frag.glsl`) via Processing `filter(PShader)` in the middle of `display()`: scenery before it, artworks after it. No teacher file changed.
  - **Accepted**: guard so it only runs in the visitor's room, plus missing-file fallback and an on/off field.
  - **Rejected**: plain Gaussian blur (looks out of focus, not painted); blurring the artworks too (they must stay readable); clearing depth after the filter (would let Room 1 draw over our foreground grass).

---

## Entry 16 — 2026-12-06 · Painted Grass Clumps (Billboards)

- **Agents & Models**: Claude Code (`cc`, Claude Opus 5.5)
- **Prompt Summary**:
  <details>
  <summary>Verbatim key prompt</summary>

  *"这个草还是不行，看起来像打马赛克了。你就往这个图的质感那边靠近的改吧（就是一种温馨的感觉的，比较矮的低饱和草簇在一起的感觉）"* (+ 1 reference image)

  </details>
- **Accepted vs Rejected & Why**:
  - **Rejected (removed)**: screen-space Kuwahara oil filter: it averages square blocks of pixels, which read as mosaic.
  - **Rejected (tried)**: 3 crossed cards per clump: edge-on cards look like vertical streaks.
  - **Accepted**: one procedurally painted clump picture + ~8,000 camera-facing clump cards (billboard vertex shader, offsets stored in the normal slot), cut-out pixel shader, meadow-color tint per clump, size variety, wind bands kept.
  - **Kept**: thin-blade grass as the fallback when shader files are missing.

---

## Entry 17 — 2026-12-06 · Dense Short Grass, Anime-Style Coloring

- **Agents & Models**: Claude Code (`cc`, Claude Opus 5.5)
- **Prompt Summary**:
  <details>
  <summary>Verbatim key prompts</summary>

  1. *"这也太假了一眼贴图，还有什么办法吗"*
  2. *"1，实在不行你用代码手绘地面图或者我让其他ai生成图片给你"* (chose option 1: real grass geometry with anime-style shading)

  </details>
- **Accepted vs Rejected & Why**:
  - **Rejected (removed)**: billboard clump cards: always facing the camera and procedurally painted strokes read as flat pictures.
  - **Accepted**: real blades, short/wide/dense; root color = ground paint; patch colors shared by neighbours; one light value (mound slope) for ground and grass; no new shader.
  - **Fixed**: wind-stripe seams (ping-pong band order, smaller phase steps) and grid-line stripes from a too-short slope measurement.
  - **Not needed yet**: AI-generated or code-painted ground art (kept as the next step if the art team wants more painterly color patches).

---

## Entry 18 — 2026-12-06 · Softer Meadow, No Trees, Olive Hills

- **Agents & Models**: Claude Code (`cc`, Claude Opus 5.5)
- **Prompt Summary**:
  <details>
  <summary>Verbatim key prompts</summary>

  1. *"草的颜色过度要更柔和，有些画框旁边的草要和地面齐平。后面不用有树，那个山的颜色贴近草地"*
  2. *"画框旁边的草要和旁边的草齐平，我说错了"* (correction while the change was in progress)

  </details>
- **Accepted vs Rejected & Why**:
  - **Accepted**: wider, gentler meadow color blends; trees removed; hills/fields/haze in the meadow's olive palette; smooth distance-based fades near the screens.
  - **Reverted before commit**: grass flush with the ground beside the screens (user correction: it should match the surrounding grass).

---

## Entry 19 — 2026-12-06 · Remove Background Houses, Push

- **Agents & Models**: Claude Code (`cc`, Claude Opus 5.5)
- **Prompt Summary**:
  <details>
  <summary>Verbatim key prompt</summary>

  *"把背景的小房子也删了，push 到 github"*

  </details>
- **Accepted vs Rejected & Why**:
  - **Accepted**: villages removed with their helper methods; pond and windmill kept (not houses).
  - **Accepted**: `git push` of `team-new-gallery` (explicitly requested by Eason).

---

## Entry 20 — 2026-12-06 · Remove Windmill/Pond, Extend Grass Past the Edges

- **Agents & Models**: Claude Code (`cc`, Claude Opus 5.5)
- **Prompt Summary**:
  <details>
  <summary>Verbatim key prompt</summary>

  *"风车和池塘也删了。现在的草到区域外就突然没了，有点割裂。你觉得要不要给它稍微拓展一下，还是说会有很大的性能开销？"*

  </details>
- **Accepted vs Rejected & Why**:
  - **Accepted**: windmill + pond removed; grass extension only East/West with a smooth fade (sparser, shorter, land-colored roots).
  - **Rejected**: extending grass North/South: those areas belong to neighbouring rooms in the merged museum.

---

## Entry 21 — 2026-12-06 · Real 3D Hills Replace the Painted Near Range

- **Agents & Models**: Claude Code (`cc`, Claude Opus 5.5)
- **Prompt Summary**:
  <details>
  <summary>Verbatim key prompts</summary>

  *"旁边的山全是贴图，有什么办法可以让它更沉浸一点吗？"* → then *"A"* (option A: real 3D rolling hills, keep the painted far snowy peaks).

  </details>
- **Accepted vs Rejected & Why**:
  - **Accepted**: `landHeight` now builds a front hill row + tall back ridges; `landColor` uses soft olive patches, slope-based sun lighting (`landLight`) and stronger blue-gray haze; finer land mesh; painted mid range removed.
  - **Rejected (for now)**: turning the far snowy peaks into 3D too: they would need to sit beyond the sky dome edge or be very tall, and as a painting at that distance they already look fine.

---

## Entry 22 — 2026-12-06 · Grass and Texture on the Hills

- **Agents & Models**: Claude Code (`cc`, Claude Opus 5.5)
- **Prompt Summary**:
  <details>
  <summary>Verbatim key prompt</summary>

  *"我就是想说，这些山坡上都是光秃秃的。你在山坡上加些草和纹理"*

  </details>
- **Accepted vs Rejected & Why**:
  - **Accepted**: code-painted brush texture multiplied into the land colors (paint shader mode 2); distance-scaled sparse hill tufts (`buildHillGrass`, `addHillTuft`) colored from `landColor`.
  - **Rejected**: the meadow's dense 7-unit grass on the hills (millions of blades, far too slow); wind sway on hill grass (the floor-anchored shear would slide raised tufts sideways).

---

## Entry 23 — 2026-12-06 · Finer Hill Grass, Unstretched Hill Texture

- **Agents & Models**: Claude Code (`cc`, Claude Opus 5.5)
- **Prompt Summary**:
  <details>
  <summary>Verbatim key prompt</summary>

  *"山坡上的草可以再细一些或者短小一些。下一个 room 那边山上草地的贴图有点拉伸的感觉，重新画一下。"*

  </details>
- **Accepted vs Rejected & Why**:
  - **Accepted**: thinner/shorter/denser hill tufts; texture coordinates "unrolled" by land height; gentler, lower slope at the corridor end; hill grass allowed there past r = 1880.
  - **Rejected**: a full triplanar texture in the shader: more shader code for the same result here, since the hills rise mostly toward the rim.

---

## Entry 24 — 2026-12-09 · Final 2D Works, White Walls, Custom Frames, Freestanding Door

- **Agents & Models**: Claude Code (`cc`, Claude Opus 5.5)
- **Prompt Summary**:
  <details>
  <summary>Verbatim key prompt (art team message relayed by Eason, shortened)</summary>

  *"2D的都出来了……12呢，他们两个是共用一张墙，然后3也是一张墙……门就像哆啦A梦一样，就是只有一个门框和门本身……第一个就是类似于木头的材质……第二个就是很普通的金属的框……中间是一截儿突出来的白色……第三个……底板是玻璃的吧，反正就是一种透明的底板……墙的话，就是很普通的那种白色的，有点体积的那种墙就行了。"* + *"开始把这些按照他说的改，然后把作品放到我们的 gallery 里面"*

  </details>
- **Skills / Docs Referenced**: art team sketch (plan + elevations II/III), 3 reference photos (branch frame, museum frame, acrylic display), `GalleryEngine.drawFramedPaintingOnWall` / `drawTexturedQuad` / `createWallPlaqueTexture` source.
- **Accepted vs Rejected & Why**:
  - **Accepted**: images extracted from the PDFs' embedded JPEGs (no re-render), sRGB, 2048 px max; walls, frames and door drawn inside the Room class (L1).
  - **Accepted**: drawing the images with the engine's public `drawTexturedQuad` instead of `Painting.display()`, because the engine's fixed gold frame + label position cannot fit the requested frames. No teacher file changed.
  - **Rejected**: copying the look of the famous cartoon door (pink); the door is a plain wooden door in a white frame, freestanding as asked.
  - **Open**: the plan view numbering differs from the elevations/text; the text + elevations (1 + 2 on one wall, 3 beside the door) were followed. Titles/FFCC are drafts.

---

## Entry 25 — 2026-12-09 · Sculptures Toward the Middle

- **Agents & Models**: Claude Code (`cc`, Claude Opus 5.5)
- **Prompt Summary**:
  <details>
  <summary>Verbatim key prompt</summary>

  *"两个雕塑往中间移一点"*

  </details>
- **Accepted vs Rejected & Why**:
  - **Accepted**: x = ±180 (the AGENTS.md walkway limit) and nearer-statue card selection.
  - **Rejected (needs Eason's decision)**: going closer than ±180, which would put the pedestals into the centre walkway the project rules keep clear.

---

## Entry 26 — 2026-12-09 · Detailed Branch Frame

- **Agents & Models**: Claude Code (`cc`, Claude Opus 5.5)
- **Prompt Summary**:
  <details>
  <summary>Verbatim key prompt</summary>

  *"第一幅画的木头边框，这个木棍做得稍微歪歪扭扭一点，绳子更粗一些，要有细节"*

  </details>
- **Accepted vs Rejected & Why**:
  - **Accepted**: crooked tube branches (bow + kinks, taper, bark patches, knot bumps, twig stubs, sawn ends); twisted rope lacing that wraps over each branch; 5-turn corner lashings with X wrap, knot and tails.
  - **Rejected**: knots as full rings (looked like metal bands); a bark image texture (more files and memory for a small frame).

---

## Entry 27 — 2026-12-10 · cy's 3D Sculpture

- **Agents & Models**: Claude Code (`cc`, Claude Opus 5.5)
- **Prompt Summary**:
  <details>
  <summary>Verbatim key prompt</summary>

  *"cy的3d作品"* (with `abstract-glass-sculpture.obj.zip`)

  </details>
- **Skills / Docs Referenced**: `GalleryEngine.loadNormalizedObjStatue` / `findObjTextureFile` / `loadSafeArtworkImage`, AGENTS.md §3.4 asset caps.
- **Accepted vs Rejected & Why**:
  - **Accepted**: smooth normals added, texture 4096 → 2048 px, renamed into `data/new_gallery/cy_sculpture.*`; small emissive glow while drawing this statue.
  - **Rejected**: metallic / roughness maps (engine ignores them, +0.5 MB); copying the texture to `data/` root to silence the engine's missing-file message (breaks the team subfolder rule); brightening the texture file itself (would change cy's colors).

---

## Entry 28 — 2026-12-10 · Water Stone, Wider Wall III, Weathered Door

- **Agents & Models**: Claude Code (`cc`, Claude Opus 5.5)
- **Prompt Summary**:
  <details>
  <summary>Verbatim key prompt</summary>

  *"cy想要的门和雕塑台子参考，作品3（单独的那个）的白墙拓宽点。门参考铃芽之旅，门边有点砖块。仔细修改"* (with cy's sketch, 2 stone-with-water photos, an annotated screenshot and a door reference frame)

  </details>
- **Accepted vs Rejected & Why**:
  - **Accepted**: Room-drawn stone + animated water + foot grass, sculpture ×1.22 and still; wall III 300 wide; door with procedural peeling-paint overlay, ivy and brick/plaster rubble.
  - **Rejected**: making the sculpture bigger than ×1.22 (its ends would leave the statue collision circle and the visitor could walk into it); an image file for the door wear (painted in code instead, no new assets); copying any element of the film's look beyond the general idea of a lone weathered door (kept to our own simple design).

---

## Entry 29 — 2026-12-10 · Smoother Stone, Cleaner Door

- **Agents & Models**: Claude Code (`cc`, Claude Opus 5.5)
- **Prompt Summary**:
  <details>
  <summary>Verbatim key prompt</summary>

  *"石头侧面怎么都是马赛克？门现在像粘了很多土很脏，稍微有点划痕掉漆就行"*

  </details>
- **Accepted vs Rejected & Why**:
  - **Accepted**: smooth per-corner normals and no color grain on the stone; door overlay reduced to small edge chips and faint scratches.
  - **Rejected**: keeping rust streaks / grime (read as dirt, not age).

---

## Entry 30 — 2026-12-10 · Sculpture Parallel to Work II

- **Agents & Models**: Claude Code (`cc`, Claude Opus 5.5)
- **Prompt Summary**:
  <details>
  <summary>Verbatim key prompt</summary>

  *"把雕塑方向改一下，和画平行，这是从2号画看的视角"* (with cy's front render of the sculpture)

  </details>
- **Accepted vs Rejected & Why**:
  - **Accepted**: turn the whole stone group by -90 degrees (one field `cyTurn`), found from the model's geometry which end is the wave.
  - **Rejected**: turning only the sculpture (the oval stone top would then run across it).

---

## Entry 31 — 2026-12-10 · Bigger Middle Drops, Rock Texture

- **Agents & Models**: Claude Code (`cc`, Claude Opus 5.5)
- **Prompt Summary**:
  <details>
  <summary>Verbatim key prompt</summary>

  *"主体的那对水滴也放大1.5倍（感觉小了），那个石头底座把柱面质感搞好一点"* — clarified by Eason: the two big drops in the middle of the sculpture.

  </details>
- **Accepted vs Rejected & Why**:
  - **Accepted**: scale only the middle pair in the OBJ (connected-part analysis, colored preview to pick them); painted seamless granite texture on the stone sides.
  - **Rejected**: scaling the whole sculpture 1.5x (not what was meant; would also need a bigger collision zone).

---

## Entry 32 — 2026-12-10 · Stone Label to the West Side

- **Agents & Models**: Claude Code (`cc`, Claude Opus 5.5)
- **Prompt Summary**: *"石头的介绍牌放到另一边"* (with a screenshot circling the East-side label).
- **Accepted vs Rejected & Why**: Accepted: remove the East label, keep the West (front) one. Rejected: two labels (the art team wants the path side clear).

## Entry 33 — 2026-12-10 · 5 MB Per-File Asset Limit

| Date | Agent & Model | Task Goal |
| :--- | :--- | :--- |
| 2026-12-10 | Claude Code (`cc`), Claude Opus 5.5 | Check our assets against the teacher's 5 MB note and tighten the asset checker |

**Prompt summary:** Eason relayed that the teacher advises no art asset file over 5 MB and shared the exhibition guidelines link.

<details><summary>Key prompt (verbatim)</summary>

> 老师说艺术素材文件不建议超过 5m，可以把这个链接喂给 AI https://novemberwu.github.io/docs/csa/2026csa/unit3_lab4_exhibition_guidelines.html

</details>

**Docs referenced:** Unit 3 Lab 4 exhibition guidelines (image sweet spot 2560 px, 1-2.5 MB; 4K hard cap < 5 MB; 2-statue .obj sweet spot ~1.5-2.5 MB, 30k-45k faces).

**Accepted:** .obj FAIL threshold lowered from 20 MB to 5 MB in `tools/check_assets.py`, AGENTS.md and PROJECT_GUIDE.md, so one rule (5 MB) covers every art file. All current team files pass (largest 1.39 MB).
**Rejected:** Raising the 2560 px image cap to the page's 4K hard cap: we stay at 2560 px because the engine subsamples anything larger anyway.

## Entry 34 — 2026-12-10 · Sunset Fix, Denser Hill Grass, Wider Meadow, [V] Viewing

| Date | Agent & Model | Task Goal |
| :--- | :--- | :--- |
| 2026-12-10 | Claude Code (`cc`), Claude Opus 5.5 | Fix glowing background grass / orange stones at sunset, denser hill grass, remove air walls, add one-key viewing |

**Prompt summary:** Three messages from Eason (relaying the art team).

<details><summary>Key prompts (verbatim)</summary>

> 晚霞的时候背景的草会发荧光，石头变成橙色，土丘草给的密集一些，至少看起来跟展厅的差不多密

> 空气墙能不能去掉？再加一个在画和雕塑旁边可以直接一键观赏，雕塑要360读移动镜头观看

> 我不要晚霞的时候背景的草会发荧光，石头变成橙色！！！

</details>

**Skills / docs referenced:** Processing PShader rules (a LIGHT shader is replaced when lights are off), GalleryEngine camera fields (camX, camZ, yaw, pitch, camY are public; showToast), AGENTS.md §3.1 (canMoveTo compound booleans).

**Accepted:** Hill grass density 2.5x at 51-56 fps. Root-cause fix for the sunset glow (lights on for the hill-grass shader draw) plus one shared dusk grade for grass, land and mountains; rocks stay gray. Wider walkable meadow East/West with solid walls and rocks. [V] viewing written inside the Room (reads Processing's key state, eases the engine's public camera fields), so the teacher files stay unchanged.
**Rejected:** My first reading of the sunset message (add a fluorescent glow and orange stones): the art team meant those were bugs; reverted before commit. Removing the bounds completely: would let visitors walk into neighbour rooms or float over the valley, and the rubric requires a bounds check in canMoveTo.

## Entry 35 — 2026-12-10 · Self-Opening Exit Door

| Date | Agent & Model | Task Goal |
| :--- | :--- | :--- |
| 2026-12-10 | Claude Code (`cc`), Claude Opus 5.5 | Make the exit door open by itself when the visitor comes near |

<details><summary>Key prompt (verbatim)</summary>

> 靠近这个门的时候门自动打开

</details>

**Accepted:** Hinged swing (eased, ~95 degrees) driven by distance from the visitor's camera to the door; opens away from the visitor so it does not cut through the ivy.
**Rejected:** Opening toward the visitor (sweeps through the hanging ivy). Letting visitors walk through the door: it is the closed North doorway of the contract, so canMoveTo still stops them at z = -545.

## Entry 36 — 2026-12-10 · Code Study Guide + Read-Only Review

| Date | Agent & Model | Task Goal |
| :--- | :--- | :--- |
| 2026-12-10 | Claude Code (`cc`), Claude Opus 5.5 + a read-only review subagent | Explain the Room code by AP CSA topic; list optimizations that keep the picture identical |

<details><summary>Key prompt (verbatim)</summary>

> 老师说AI 写的代码要能看懂，需要经得起问啊，那个项目代码的问题可能会出现在期末试卷里。比如他的 instance variables 和 method 举例说明几个。跟 ap csa 学过的知识相关的，要能说出一，二，三。所以你先用一个 sub agent 来看一下我们代码有什么可以优化的地方（不要影响现在的画面质量），然后再讲一下每个代码有什么用处，我要了解一下。

</details>

**Accepted:** docs/code_guide.md (study guide with examples, traces, and self-test). Review items kept as proposals for Eason to choose from (helpers such as boxAt, one source for painting sizes, named constants, removing unused code, stale comments, sphereDetail/textureMode safety, faster start-up).
**Rejected:** The reviewer's claim that GalleryEngine.drawTexturedQuad leaves lights off (it re-enables them at the end; verified in source and by a run with no shader warnings), and the fix built on it.

## Entry 37 — 2026-12-10 · Readability Refactor (picture unchanged)

| Date | Agent & Model | Task Goal |
| :--- | :--- | :--- |
| 2026-12-10 | Claude Code (`cc`), Claude Opus 5.5 | Apply review groups 1 + 2: clearer, shorter code with the same picture |

<details><summary>Key prompt (verbatim)</summary>

> 12

(answer to: which groups to apply — 1 = readability changes with no visual change, 2 = split long methods)

</details>

**Method:** baseline screenshots of 16 fixed views first; after each step, compile, render the same views, and compare pixel by pixel (noise floor measured by running the old code twice: only the time-driven water and Room 1's statue differ).
**Accepted:** named final constants, one source for painting sizes, boxAt helper, constructor and door split into named helpers, grass-band loop, rock-position helpers, isMyRoom, unused-code removal, comment fixes, sphereDetail/textureMode set locally, faster start-up order.
**Rejected / deferred:** speed changes that may alter pixels (branch frame as a retained shape, cheaper water), per-frame-to-time-based animation steps (would change speeds the art team approved).

## Entry 38 — 2026-12-12 · Review teammate's qxy works + East card fix

| Date | Agent & Model | Task Goal |
| :--- | :--- | :--- |
| 2026-12-12 | Claude Code (`cc`), Claude Opus 5.5 | Check Chris's pushed commits, run them locally, fix the painting/cabinet card overlap |

<details><summary>Key prompts (verbatim)</summary>

> 他说加进去了，你看一下,然后在我本地跑一下

> 他说改好了再看看

> 你来改吧

</details>

**Found:** both commits fast-forward cleanly onto our refactor; checks pass; the first cabinet export looked blocky (low face count), which Chris then re-exported; standing in front of the dragon painting showed the cabinet card (engine gives sculptures priority).
**Accepted:** "closer wins" rule in getActiveStatue for the cabinet vs the East painting, matching the existing rule between the two sculptures.
**Rejected:** moving the cabinet farther from the painting (changes the art team's layout).

## Entry 39 — 2026-12-12 · cy's acrylic introduction labels

| Date | Agent & Model | Task Goal |
| :--- | :--- | :--- |
| 2026-12-12 | Claude Code (`cc`), Claude Opus 5.5 | Show cy's full introductions on acrylic labels beside her works; final names |

<details><summary>Key prompt (verbatim)</summary>

> cy的介绍，材质参考这个图，她说，如果介绍不能只放在画的下面，就放在右边。如果墙不够长，就眼宽一点，能放下就行。顺序是2d（1，2，3），3d。 cy叫曹懿，qxy我问了还没回，然后我是王弈瑄，chris是严泽煊

> QXY是钱忆溪

(attachments: introduction.docx with cy's four texts; museum photo of a clear acrylic label; cy's sketch: label to the right of the work on the wall)

</details>

**Accepted:** cy's text word for word on the labels (only a double space removed); HUD cards shortened from her sentences to fit 240 characters; labels to the right (not enough wall below); longer walls; a slanted stand for the sculpture (free-standing work, no wall).
**Rejected:** a tall upright sign for the sculpture (would hide the sculpture from the entrance and block the [V] orbit).

## Entry 40 — 2026-12-12 · Teacher HUD: fit instead of hide

<details><summary>Key prompt (verbatim)</summary>

> cy 和我都觉得老师给这些模板，比如说下面那个讲解，还有左上角的sala II team……有点丑，不符合我们整体的风格。这些可以去掉吗？或者隐藏？
> 如果这是老师的模板，实在改不了的话，那至少让文字不要超出格子吧。

</details>

**Accepted:** shorten our HUD strings, measured with the engine's own font. **Rejected:** editing GalleryEngine to hide the HUD (teacher file; would not survive the merge).

## Entry 41 — 2026-12-12 · Sculpture preview pictures

> 这是两个雕塑的预览图，替换掉现在讲解上这个小人的图片

**Accepted:** copy the art team's pictures into the existing preview image object (public getter, no teacher-file change). **Rejected:** adding a setter to Statue.pde (teacher class).

## Entry 42 — 2026-12-12 · Seam on cy's stone

> CY的雕塑，这个石头平面和侧边中间有个缝，没有连接好，补一下

**Accepted:** a lid built from the rim's own corners (no gap possible). **Rejected:** making the water bigger (ripples would poke through the stone's side).

## Entry 43 — 2026-12-12 · Fixes from agy's multi-room integration report (cross-agent review)

> 我让 agy 检查了一下，有这些问题，你改

| Report item | Decision |
| :--- | :--- |
| No North doorway recess in canMoveTo | Accepted (narrowed to |x| < 50 to stay inside our door frame) |
| Sun drawn with depth test off shows through neighbour walls | Accepted (depth mask off instead); reproduced and verified |
| NW wall overlaps a teacher North archway | Accepted (wall end moved to x = -122) |
| Grass pokes through Room 1's North wall | Accepted |
| Outer grass ignores showDistantLandscape | Accepted |
| [V] state survives teleports; stand inside orbit | Accepted |
| Lights re-enabled inside a turned frame | Accepted |
| Font warning, PGraphics returned | Accepted |
| Door leaf into Room 3 / door shut from Room 3 | Not changed: only if the teacher draws both our door and a Doorway (contract replaces drawNorthClosedWall) |
| activeRoomLight overwritten by a neighbour | Not changed: same behaviour as the teacher's Room 1 |
| try/catch around loadShader | Rejected: compile errors happen at draw time; exceptions are outside Units 1-3 |
| Start-up 4.5 s / +579 MB heap | Deferred (noted) |

## Entry 44 — 2026-12-12 · Middle room: door into display(), opens South; neighbour mode

> 我们应该是中间的展厅，展厅应该是南北连成一串。
> 要不就是离开我们房间的时候，自动把墙外的东西都关掉，然后门改成往南开。push

**Accepted:** door in display() (survives the teacher's Doorway swap), South swing, opening measured in our coordinates; neighbour mode without sun, hill grass and outer grass. **Changed from the request (explained to Eason):** the far sky and mountains stay when seen from a neighbour, otherwise Room 1's archway would show black.

## Entry 45 — 2026-12-13 · agy regression report on 40927e4

> /Users/eason/.gemini/antigravity/brain/787e8f36-.../regression_test_report.md

**Accepted (P1):** stand light leak, land under Room 3 corners, door/rubble collision with "can always walk out" rule, grass |x| edge, NW skirting. **Accepted (P2):** [V] jump reset. **Rejected / deferred:** activeRoomLight (teacher Room 1 does the same), try/catch for broken shaders (outside AP scope), lowering texture sizes at feature freeze (changes the look; fps fine), extending the half land for extreme oblique views (would overlap the other half in our own room).

## Entry 46 — 2026-12-13 · Hill grass mosaic -> soft patches

> 背景的小山坡上的草的颜色怎么又变成一格一格的马赛克了？过渡要柔和

**Accepted:** replaced the hard-edged grid colour pick in landColor with two smooth noises (lerpColor between 4 field colours).

## Entry 47 — 2026-12-14 · Review + merge PR #1, cleanup, defense Q&A

> 检查最新的 PR，加上了我们组的另一个房间，做了一个任意门的效果，没问题的话就合并。最后精简一次代码，弄得简单一些。
> （附老师的 10 个答辩问题）……写一个讲解给我

**Accepted:** merged after 2 fixes (Room2 compiles with the teacher's engine; per-team data budget). Cleanup without visible change (one scenery method, simpler sky rule, removed duplicate door workarounds). Wrote docs/defense_qa.md. **Flagged, not changed:** Room 3 rubric gaps (their team's code); pushing the PR branch was not allowed from here, so the merge is local until Eason pushes.

## Entry 48 — 2026-12-14 · agy rubric review of e55f546 -> bug fixes

> push，我要让 agy 再 review 一遍代码，对照 rubric 给我们评个分，再跟我答辩。帮我写一个 prompt
> /Users/eason/.gemini/antigravity/brain/9fef0ecc-.../code_review_report.md

- **Agents**: Claude Code (Claude Opus 5.5) wrote the review prompt (outside the repo); Antigravity agy wrote the read-only report (91/100); Claude Code fixed the bugs.
- **Accepted:** [V] card fix (viewingPainting), cards only in front of their wall, West rock off the wall, screenDistance from the wall constants, outer grass in portal view, qxy texture recompressed, stale docs.
- **Rejected / deferred:** console "missing" lines (teacher engine bug, would need a teacher-file edit); smaller land/mountain textures and water grid (look change after freeze, fps fine); fewer roomLight.display calls (works, low value); room title (art team); teacher files changed by PR #1 (teacher decides the submission format). Room 3 issues passed on to their team, not changed.

## Entry 49 — 2026-12-15 · Final room title

> 我的展厅叫nature
> 改并 push

- **Agents**: Claude (Claude Duet task, cloud session) made the change and pushed on Eason's "改并 push".
- **Accepted:** roomTitle = "nature"; design_contract.md updated. Team name new Gallery() left as is.

## Entry 50 — 2026-12-15 · One style for Rooms 2 and 3

> 草退回细的版本（p2）。保留room3的天空&光线，保留room2的草地；两个房间合并成一种风格。room3衣服的那个雕塑直接放地上，大一点，然后效果就像我这个照片里一样，然后调整他雕塑人脸的方向和衣服的正面是同一个方向
> (Answers: both rooms change; keep Room 2's hills/mountains/clouds tinted to dusk; bilingual texts come later.)

- **Accepted:** thin 12-02 grass in Room 2; Room 3's dusk sky colors, North sun and light in Room 2; Room 2's ground and grass in Room 3 (copied into DuskCourtyard, graded to match); garment life-size on the grass; both Room 3 sculptures still and facing South.
- **Deferred:** bilingual boards + enlarged on-screen intro (waiting for the texts).

## Entry 51 — 2026-12-15 · Bilingual intro boards + large intro card

> 老师说要双语介绍，左边英文右边中文，加到板子上。靠近的作品的时候会有右下角这种作品的简介的放大版
> 这里是双语介绍，亚克力板的就左边英文右边中文合在一块板上。还差啥？

- **Agent**: Claude Code (Claude Opus 5.5).
- **Accepted:** two-column bilingual acrylic labels for cy's works (wider labels, works II/III shifted), Chinese character wrap, large bilingual card bottom left for both rooms (Room 2 via getIntroCard in the main sketch; Room 3 via ExhibitInfo.getCard), Room 3 JSON texts from the PDF + Leporungula document.
- **Open:** 02 English text, qxy Chinese texts, PDF p4 title.

## Entry 52 — 2026-12-15 · Last bilingual texts

> （附 Volanpisces / Rhodophaga / Wrong Classification 三个 docx）覆生复制下来忘改了，用那个Interwoven life，流日期是12/10

- **Agent**: Claude Code (Claude Opus 5.5).
- **Accepted:** qxy's two works get bilingual boards (East wall lengthened North; mirrored stand for the cabinet) and large cards; Room 3 02 bilingual. 01 and the 12/10 date were already in place.
- **Flagged:** one sentence of the Wrong Classification Chinese text has no English counterpart.

## Entry 53 — 2026-12-15 · Smaller intro card

> 这个介绍卡片太大了，有点挡视野

- **Accepted:** card 680 px wide, 12 px text, more see-through, both rooms.

## Entry 54 — 2026-12-15 · agy review -> fixes

> \Users\eason\.gemini\antigravity\brain\14988f96-...\code_review_report.md 改完push

- **Agents**: Antigravity agy wrote the read-only review (Room 2 90/100); Claude Code (Claude Opus 5.5) fixed and pushed.
- **Accepted:** West painting yields to its card; 2-piece far hill grass; lighter water mesh; stands outside the [V] orbit with matching collision; work I label gap; large card hides at doorways and the engine bar returns after [I]; stale doc numbers.
- **Rejected / explained:** 5.3 FPS came from several Processing windows at once (alone 51-53 FPS); smaller textures (look change); .mtl paths (teacher engine); Room 3 structure (other team).

## Entry 55 — 2026-12-15 · Remove the large intro card

> 不用靠近的作品的时候会有右下角这种作品的简介的放大版了，删了，看这个亚克力介绍够了

- **Accepted:** large card code removed from both rooms, ExhibitInfo and the main sketch; acrylic labels kept.

## Entry 56 — 2026-12-16 · Portal frustum and closed-door culling (`80340f9`)

- **Goal:** Skip stencil and vertex submission for off-screen or closed-door neighbour rooms without changing visible output.
- **Changes:** Added `isExitDoorOpen()` and single-frame `lastDoorUpdateFrame` guard in `Room2_StudentTemplate.pde` plus conservative 60-degree view-cone checks (`isPortalInView` / `isPointInViewCone`) in `APCSA_GalleryStarter.pde`.
- **Verification:** `check_room.sh` PASS, Processing 4.5.8 `--build` PASS, live 3-room run verified smooth opening from both sides.

## Entry 57 — 2026-12-16 · Exhibition Auto-Tour `[T]` (`b56673d`)

- **Goal:** Add a continuous `[V]`-style automated exhibition tour mode for gym exhibition viewing.
- **Changes:** Added Auto-Tour state machine, full-frame painting sweeps, curved statue orbits, portal crossings, manual-input yield, and on-screen badge in `APCSA_GalleryStarter.pde`, plus `"Tour: [T]"` in the `GalleryEngine.pde` bottom help bar.
- **Verification:** Processing 4.5.8 `--build` PASS and live 3-room walkthrough.

## Entry 58 — 2026-12-16 · Restrict Auto-Tour to Rooms 2 and 3 (`10b9bd2`)

- **Goal:** Loop exhibition Auto-Tour strictly through the team's showcase rooms (Rooms 2 and 3, 19 shots).
- **Changes:** Updated `startAutoTour`, `updateAutoTour`, and `evaluateTourShot` in `APCSA_GalleryStarter.pde` to skip Room 1 (jumping to Room 2 entrance if started from Room 1).

## Entry 59 — 2026-12-21 · Independent Blind Rubric Audit, Bug Fixes, Live QA & Packaging

- **Goal:** Audit the repo blindly against the official Unit 3 Lab 4 rubric before the Dec 23 turn-in, fix all defects found, run live Processing 4.5.8 verification and screenshot QA, and package submission materials.
- **Agents:** Antigravity `research` subagent (context-free blind rubric audit, initial score 91.0/100) + main execution session (fixes, live verification, docs sync, packaging).
- **Accepted:**
  - `viewingStatue()` HUD lock (prevents West/East painting cards hijacking `[V]` sculpture orbits).
  - Nearest-painting distance tie-breaker for West/NW painting overlap (`THE OVERGROWN` vs `THE COEXIST` vs `THE CUT`).
  - `STAND_Z` moved `235 -> 245` (`10`-unit clearance outside `175`-unit `[V]` orbit).
  - Replaced all 9 ternary (`? :`) operators in `Room2_StudentTemplate.pde` with `if / else`.
  - Added `setSuppressViewHint(boolean)` (starter-compatible) to mute `[V]` toasts during Auto-Tour.
  - Added `usePreviewPicture` existence check and switched `thumb.copy(...)` to `pixelWidth/pixelHeight` after live screenshot QA caught quarter-frame clipping on 2x HiDPI displays.
  - Restored `size(1440, 900, P3D)` in `APCSA_GalleryStarter.pde` (removed uncommitted `1280x800` edit that overlapped Auto-Tour badge with the exhibit card by 6 px).
  - Rerouted Auto-Tour Shots 1, 2, 4, 5, 6, 7, and 14 so 2 full 60 FPS simulated cycles (11,715 frames) report 0 obstacle collisions at both `1440x900` and `1280x800`.
  - Fixed `tools/check_assets.py` to compute per-team subfolder budgets relative to `REPO_ROOT` instead of `os.getcwd()`.
  - Synced `engineering_log.txt`, `docs/design_contract.md`, `docs/test_checklist.md`, `docs/code_guide.md`, `docs/defense_qa.md`, saved `docs/ai/agents_snapshot_20261221.md`, and created `SUBMISSION_README.md`.
- **Rejected / Documented as Known Tradeoffs:** Leaving partner team's Room 3 structure and joint PR #1 portal engine changes intact for the live 3-room showcase (while confirming `Room2_StudentTemplate.pde` + `data/new_gallery/` drop cleanly into unmodified `starter-baseline`); leaving teacher engine `loadNormalizedObjStatue` untouched despite harmless startup basename warnings for subfolder OBJ textures.
- **Verification:** `check_room.sh` PASS (0 FAIL, 0 WARN); strict AP CSA scan 0 hits; `check_assets.py` PASS from both CWDs (0 FAIL, 3 WARN); Auto-Tour 2-cycle sim 0 hits; Processing 4.5.8 `--build` PASS on both 3-room and `starter-baseline` + Room 2; live 3-room run 30/30 assertions PASS (`39.3 FPS`, JVM `2231/4096 MB`); live `starter-baseline` parity run 12/12 PASS; visual inspection of screenshots verified.
