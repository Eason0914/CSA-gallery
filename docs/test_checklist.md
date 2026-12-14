# Verification & Walkthrough Test Checklist

Run this checklist before every milestone commit (automated checks) and before the Dec 12 feature freeze / Dec 16 exhibition / Dec 23 submission (full runtime walkthrough).

## 1. Automated Gate (Pre-Commit)
- [ ] Branch check: `git branch --show-current` is NOT `main`
- [ ] Static AP CSA & namespace check: `bash tools/check_room.sh` passes with 0 failures
- [ ] Asset budget check: `python3 tools/check_assets.py` passes with 0 failures
- [ ] CLI compile check: `/Applications/Processing.app/Contents/MacOS/Processing cli --sketch="$(pwd)" --output=/tmp/csa_build_check --force --build` exits `0`
- [ ] Repo hygiene: `git status` clean (no `.DS_Store`, `out/`, raw assets, or unintended teacher-file edits)

## 2. Processing 4 Runtime Walkthrough (`4096 MB` Heap)
- [ ] Launches cleanly with zero console errors or warnings
- [ ] Controls verified: `W/A/S/D` & `Up/Down` move, mouse-drag & `Q/E`/`Left/Right` look, `[L]`/`[`/`-`/`]`/`=`/`+` light, `[I]` HUD toggle, `[H]` help toggle, `[1]`/`[2]` teleport
- [ ] Standing in Room 1 looking North: Room 2 artworks & rotating statues visible through open archway
- [ ] Seamless walkthrough Room 1 → North archway → Room 2, and Room 2 → South archway → Room 1
- [ ] All 4 paintings render sharp, properly proportioned (no stretching), no z-fighting, no glare/whiteout
- [ ] All 4 painting HUD cards display full `formAndContent` and `historicalContext` with zero text clipping
- [ ] Both floor statues render upright, textured/shaded properly, and rotate smoothly
- [ ] Both statue HUD cards display cleanly without hijacking adjacent wall paintings
- [ ] Wall collision solid on all 4 walls; circular pedestal collision (`radius 72`) blocks walking through both statues

## 3. Test Execution Log
| Date | Commit / Milestone | Automated Gate | Runtime Walkthrough | Notes / Issues Found |
| :--- | :--- | :--- | :--- | :--- |
| 2026-11-26 | Baseline starter build verification | CLI `--build` verified | Confirmed by Eason (`4096 MB` set, starter gallery runs cleanly) | `Processing 4.5.8` verified |
| 2026-11-27 | Day 2 Room2 skeleton & `data/new_gallery/` placeholders | `check_room.sh` + `check_assets.py` + CLI `--build` | Pending Eason interactive walkthrough of Room 2 | 4 placeholder paintings (3:2 & 4:5), 2 statues (full + overloaded ctors), 2 `for`-loops |
| 2026-12-02 | Open meadow scene v1 (sky dome, hills, grass, folding screens) | `check_room.sh` + `check_assets.py` + CLI `--build` | Automated 8-view screenshot run on a scratch copy (~55 fps, no sky gaps, Room 1 -> North archway shows meadow); Eason walkthrough pending | Screenshots in `docs/screenshots/20261202_*.jpg`; check `[L]` presets still look OK outdoors |
| 2026-12-02 | Meadow v2: strip grass, sunny sky, clouds, mountains, neighbour half-sky | `check_room.sh` + `check_assets.py` + CLI `--build` | Automated 9-view screenshot run (~55 fps); Room 1 -> North archway shows north-half sky + mountains only; Eason walkthrough pending | Fixed a bright streak on the north valley wall (gentler valley slopes, path color limited to the room) |
| 2026-12-02 | Meadow v3: anime-style landscape (cel shading, valley, village, windmill, snowy peaks, wind bands) | `check_room.sh` + `check_assets.py` + CLI `--build` | Automated 9-view screenshot run (~55 fps); neighbour view from Room 1 OK; Eason walkthrough pending | Village/valley mostly hidden behind the folding screens from the entrance view; visible from the corners |
| 2026-12-02 | Meadow v4: toon shader (comic clouds/trees), `[L]` time of day incl. sunset | `check_room.sh` + `check_assets.py` + CLI `--build` | Automated 12-view run incl. 3 sunset views (~55 fps); fallback run with shader files removed: no crash, plain white clouds | Eason: press `[L]` a few times in Room 2 and check the fade + that screens/statues are still readable at sunset |
| 2026-12-02 | Painted clouds + painted mountain ranges | `check_room.sh` + `check_assets.py` + CLI `--build` | Automated 12-view run ~55 fps, start-up ~5-6 s; fallback without shader files OK | Start-up is slower because clouds/mountains are painted at launch |
| 2026-12-03 | New layout: cy/qxy shared room, stone ring path, grass on path | `check_room.sh` + `check_assets.py` + CLI `--build` | Automated 14-view run (~50 fps), fallback OK; Eason walkthrough pending | Check: both West cards, statue cards from the ring, walking the ring South gate -> North gate |
| 2026-12-03 | Muted painted grass colors (art team references) | `check_room.sh` + `check_assets.py` + CLI run | 3-view before/after run (~49-51 fps); Eason walkthrough pending | Art team to confirm the new olive tone; tell us if it should be greener or more yellow |
| 2026-12-03 | Oil-paint filter on the landscape | `check_room.sh` + `check_assets.py` + CLI run | 14-view run ~48-52 fps; Room 1 not blurred; sunset OK; fallback OK; Eason walkthrough pending | Eason: walk Room 1 -> Room 2 (the paint look switches on when you step through) |
| 2026-12-06 | Painted grass clumps (billboards), oil filter removed | `check_room.sh` + `check_assets.py` + CLI run | 14-view run ~50-55 fps; Room 1 view and sunset OK; fallback OK; Eason walkthrough pending | Check: grass while turning the camera (cards turn with you), stones not covered, plaques readable |
| 2026-12-06 | Dense short grass, anime-style coloring (clump cards removed) | `check_room.sh` + `check_assets.py` + CLI run | 14-view run ~49-54 fps; Room 1 view and sunset OK; fallback OK; Eason walkthrough pending | Check: no straight seams in the grass while it sways; plaques visible over the short grass |
| 2026-12-06 | Softer meadow colors, no trees, olive hills, normal grass beside screens | `check_room.sh` + `check_assets.py` + CLI run | 14-view run ~48-54 fps; Room 1 view and sunset OK; fallback OK; Eason walkthrough pending | Check: plaques under the screens still readable over the grass |
| 2026-12-06 | Background houses removed | `check_room.sh` + `check_assets.py` + CLI run | 6-view run ~54-55 fps; fallback OK; Eason walkthrough pending | - |
| 2026-12-06 | No windmill/pond; grass fades out past East/West edges | `check_room.sh` + `check_assets.py` + CLI run | 8-view run ~55-57 fps; fallback OK; Eason walkthrough pending | Check: looking East/West over the edge, no hard grass line |
| 2026-12-06 | Painted near range replaced by real 3D hills | `check_room.sh` + `check_assets.py` + CLI run | 8-view run ~54-57 fps; Room 1 view and sunset OK; fallback OK; Eason walkthrough pending | Check: walking around, hills shift with parallax (no flat picture) |
| 2026-12-06 | Grass + brush texture on the 3D hills | `check_room.sh` + `check_assets.py` + CLI run | 8-view run ~54-56 fps; sunset and Room 1 view OK; fallback OK; Eason walkthrough pending | Check: start-up time in Processing (texture painted at start) |
| 2026-12-06 | Finer hill grass; no texture streaks on the corridor-end hill | `check_room.sh` + `check_assets.py` + CLI run | 9-view run ~53-56 fps; Room 1 doorway view OK; fallback OK; Eason walkthrough pending | Check: look North from Room 1 through the doorway |
| 2026-12-09 | Final 2D works on white walls, 3 custom frames, freestanding door | `check_room.sh` + `check_assets.py` + CLI run | 13-view run ~54-56 fps; fallback OK; Eason walkthrough pending | Check: all 4 cards readable; labels not hidden by grass; acrylic looks clear |
| 2026-12-09 | Sculptures at x = ±180; nearer statue card | `check_room.sh` + `check_assets.py` + CLI run | 13-view run ~55-56 fps; fallback OK; Eason walkthrough pending | Check: walk between the statues, card switches at the middle |
| 2026-12-09 | Detailed branch frame (Work I) | `check_room.sh` + `check_assets.py` + CLI run | 14-view run ~54-56 fps; fallback OK; Eason walkthrough pending | Check: frame up close and from the ring path |
| 2026-12-10 | cy sculpture (OBJ) on the West pedestal | `check_room.sh` + `check_assets.py` + CLI run | 16-view run ~51-54 fps; texture shows; fallback OK; Eason walkthrough pending | Check: sculpture card text; looks right while turning; start-up message about cy_sculpture.jpg is expected |
| 2026-12-10 | Water stone + bigger still sculpture; wall III wider; weathered door with ivy and rubble | `check_room.sh` + `check_assets.py` + CLI run | 21-view run ~50-55 fps; fallback OK; Eason walkthrough pending | Check: ripples move; walk around the stone (no clipping into the sculpture); door from the ring path |
| 2026-12-10 | Smooth stone shading; cleaner door (edge chips + faint scratches) | `check_room.sh` + `check_assets.py` + CLI run | 21-view run ~50-53 fps; fallback OK; Eason walkthrough pending | Check: stone side up close; door from the ring path |
| 2026-12-10 | Sculpture turned parallel to work II | `check_room.sh` + `check_assets.py` + CLI run | view from work II matches cy reference; ~50-54 fps; Eason walkthrough pending | Check: stand at work II and look at the sculpture |
| 2026-12-10 | Middle pair of drops x1.5; granite texture on the stone | `check_room.sh` + `check_assets.py` + CLI run | ~49-51 fps; fallback OK; Eason walkthrough pending | Check: stone side up close; pair size from work II |
| 2026-12-10 | Denser hill grass; sunset grass/rocks fix (shader was replaced on the hill grass) | `check_room.sh` + `check_assets.py` + CLI run | day and sunset views ~51-54 fps; hill grass no longer brighter than the land at sunset; rocks gray; Eason walkthrough pending | Check: press [L] to sunset and look East/West at the hills |
| 2026-12-10 | Wider walkable meadow (East/West), solid walls and rocks; [V] one-key viewing | `check_room.sh` + `check_assets.py` + CLI run with simulated keys | walking West stops at the West wall and at r 680; [V] at work II = straight-on view; [V] at cy's sculpture = slow orbit; [V] again ends it; ~51-56 fps; Eason walkthrough pending | Check: [V] at each of the 4 paintings and 2 sculptures; walk behind the West wall; door walk both ways still works |
| 2026-12-10 | Exit door opens by itself | `check_room.sh` + `check_assets.py` + CLI run | shut from the centre; open at (-40, -400) and (160, -470); shut again after walking back; ~50-55 fps; Eason walkthrough pending | Check: walk up to the door and away; look through the open door |
| 2026-12-12 | Intro labels for cy's works + stand for her sculpture; longer walls; final names and texts | `check_room.sh` + `check_assets.py` + CLI run | 16 standard views + 9 label views (day, dramatic light, sunset); labels readable from the ring path; stand below eye level, legs not through the plate; fallback OK; Eason walkthrough pending | Check: read each label up close; [V] at works I-III still frames the work; walk around the stand |
| 2026-12-14 | agy rubric review fixes: [V] card, cards only in front of walls, West rock, wall-end grass, portal outer grass | `check_room.sh` + `check_assets.py` + CLI run (teacher's original engine + main) | [V] at work II: card THE OVERGROWN, no sculpture card; [V] at work I: card THE CUT stays; behind the West wall: no card; rock clear of the wall; Eason walkthrough pending | Check: [V] at all 4 paintings (card stays), walk behind the West wall (no card) |
