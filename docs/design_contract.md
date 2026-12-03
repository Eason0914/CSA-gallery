# Room Design Contract — Team `new Gallery()` (AP CSA × AP 2D Art)

> Written single source of truth agreed between AP CSA (Eason) and AP 2D Art teammates before final asset integration, preventing miscommunication ("避免口说无凭") and documenting scope trade-offs (Part B: 10 pts).

## 1. Team & Exhibition Metadata
- **Team Name**: `new Gallery()`
- **Git Branch**: `team-new-gallery`
- **Asset Subfolder**: `data/new_gallery/`
- **Room Class Name**: `Room2_StudentTemplate` *(keep starter contract name unless teacher requests rename)*
- **Room Title**: `Sala II: Team new Gallery() - Curatorial Preview` *(awaiting Art Team final theme title; ASCII only)*
- **Curator Names**: `Curated by: cy & qxy (AP 2D Art), Eason (AP CSA)` *(full names TBD)*
- **Art-Side Final Decision Maker**: `<TBD>`
- **Curatorial Theme** *(direction agreed 2026-12-02, details may shift)*: a semi-open **meadow gallery** with no surrounding walls. Story arc: human overdevelopment takes over nature -> over time plants swallow what humans built -> a mysterious process -> symbiosis and balance.
- **Scene Style**: stylized grass like the art team's reference picture (dark green roots, yellow-green / dry tips, soft blue-gray sky, rolling hills); artworks on freestanding V-shaped folding screens and statues on cube plinths (Lacey's sketch). Screenshots: `docs/screenshots/20261202_*.jpg`.
- **Lighting Mood / Preset**: sunny daylight (11-arg `GalleryLight`, ambient `166,168,160`, sun `196,186,156`, light at `y = -1500`, intensity `0.95f`); blue sky with white cumulus clouds, a sun in the South-West, green mountains around the horizon (revised 2026-12-02 per Eason); `[L]` cycles day -> golden hour -> sunset -> dusk

## 2. Room Coordinate Map (`X ∈ [-500, +500]`, `Z ∈ [-600, +600]`)
> Layout from the art team's top-view sketch (2026-12-03): **cy** and **qxy** share this room. Visitors enter at the South gate, follow a stone ring path around the two sculptures, and leave through the North gate. North (`Z=-600, X∈[-90,+90]`) & South (`Z=+600, X∈[-90,+90]`) doorways stay open; statues keep `X∈[-100,+100]` clear.

| Owner | Slot (Room field) | Type | Title (≤30 chars) | Asset Path (`data/new_gallery/...`) | Pixel Size / Aspect | 3D Position `(x, y, z)` / Wall | Frame `(w × h)` / Pedestal & Speed |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| cy | North-West (`northLeftPainting`) | Painting | `cy 2D #1 (North-West)` *(TBD)* | `placeholder_cy_1.jpg` | `800×1000` (4:5) | `(-295, -20, -592)` `NORTH` | `160 × 200` |
| cy | West, north (`westPainting`) | Painting | `cy 2D #2 (West, north)` *(TBD)* | `placeholder_cy_2.jpg` | `1200×800` (3:2) | `(-492, -15, -210)` `WEST` | `270 × 180` |
| cy | West, south (`westSouthPainting`, returned by `getNorthRightPainting()`) | Painting | `cy 2D #3 (West, south)` *(TBD)* | `placeholder_cy_3.jpg` | `1200×800` (3:2) | `(-492, -15, +290)` `WEST` | `270 × 180` |
| qxy | East (`eastPainting`) | Painting | `qxy 2D #1 (East)` *(TBD)* | `placeholder_qxy_1.jpg` | `1200×800` (3:2) | `(+492, -15, 0)` `EAST` | `270 × 180` |
| cy | West statue (`westFloorStatue`) | Statue | `cy 3D Work` *(TBD, Meshy scan)* | `MEDICI_BUST` *(placeholder)* | Built-in | `(-200, floor, 0)` | `BLOCK`, `+20 deg/s` |
| qxy | East statue (`eastFloorStatue`) | Statue | `qxy 3D Work` *(TBD, Meshy scan)* | `PORPHYRY_URN` *(placeholder)* | Built-in | `(+200, floor, 0)` | `BLOCK`, `+30 deg/s` *(overloaded ctor)* |

- **Stone ring path**: oval, radius 320 (E-W) × 360 (N-S), centred on the room, 28 stones; 4 stones link it to each gate. Grass grows on the path too, ~35% shorter.
- **Viewing zones**: the two West screens are 500 apart (no card overlap). Statues are 400 apart (no overlap). Each statue card (radius 195) can take over a small part of the nearest painting's zone (radius 250) when a visitor steps toward the statue — expected with sculptures in the middle.
- **Minimap note**: the engine's minimap draws fixed gold marks at the 4 canonical slots (W centre, E centre, NW, NE); our NE slot is empty and the West wall holds two works. Cosmetic only (teacher engine, not changed).

## 3. Customization Requests & Tier Decisions (L1 / L2 / L3)
| Date | Requested By | Request Description | Tier (`L1`/`L2`/`L3`) | Decision & Compromise | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 2026-12-02 | Art Team (incl. Lacey) | Semi-open world on a meadow, no surrounding walls; artworks shown on boards/trees in the grass | L1 code (only `Room2_StudentTemplate.pde`, zero teacher-file edits) with merge risk: sky dome + hills extend outside our footprint | Eason chose the true open sky over an in-footprint sky backdrop. Risk control: hills flat in the N/S neighbour corridor, far ground at `y=130.5` under neighbour floors, one-line fallback `showDistantLandscape = false`. Walkable bounds unchanged (invisible edge marked by tall grass + ruined stumps). | Built v1 (procedural sky/grass); awaiting art team review |
| 2026-12-02 | Art Team | Grass texture like reference picture 2 | L1 | ~5.5k tufts of 3 bent blades built once as a `PShape` (~55 fps measured), unlit vertex colors, gentle wind sway. Art team may later paint a sky panorama / ground texture to replace procedural colors. | Built v1 |
| 2026-12-02 | Eason | Grass finer, softer and denser, long strips not triangles; sunny blue sky with white clouds; green mountains in the background | L1 (same file) | Blades are now thin 4-segment curved strips with soft rounded tips on a 10-unit grid (~33k blades, ~55 fps); new sky gradient, 18 puffy clouds, sun, ring of green mountains. Fixed a merge gap found while doing it: in a 4+ room chain the full sky dome would cut through the room two doors away, so a neighbour-drawn copy now only draws its far half. | Built v2 |
| 2026-12-02 | Eason | Match the feel of a reference video (Ghibli-like anime landscape: lush bright meadow, wildflowers, big cel-shaded cumulus, layered forested mountains with snowy peaks, valley with fields, round trees, an orange-roofed village and a windmill) | L1 (same file) | Rebuilt the scenery in a cel-shaded style: 3-step flat shading toward the sun for trees/rocks/houses/clouds, patchwork-field valley, forest patches, 4 snowy peaks kept clear of big clouds, low cloud bank, 3 villages + pond + turning windmill, 4 big framing trees, tiny wildflowers, grass in 4 wind bands so gusts roll across the field. Character from the video NOT copied (style only). Not done yet: the video's sunset (lavender/golden) phase. | Built v3 |
| 2026-12-02 | Eason | Sunset switch like the video; clouds and trees look too crude, want the video's comic/anime feel | L1 code + 2 shader files in `data/new_gallery/` (no teacher-file edits) | Added a toon shader (`toon_vert.glsl`/`toon_frag.glsl`): per-pixel hard light/shadow edge, small highlight, soft ink outline. Trees = crown of 5-24 leaf clumps with bent normals so the crown shades as one mass; clouds = puffs with cauliflower bumps, white tops/lavender bellies. `[L]` now also sets time of day: day (`NATURAL_DAYLIGHT`/start) -> golden hour (`WARM_MUSEUM`) -> sunset (`DRAMATIC_CHIAROSCURO`) -> dusk (`SOFT_CONSERVATION`), fading over ~2 s. If the shader files are missing in the merge, the room falls back to plain lighting (tested). | Built v4 |
| 2026-12-02 | Eason | Clouds still look like separate balls: make them one piece, softer transitions, hand-painted edge texture | L1 code + `cloud_*.glsl` | Clouds are now painted textures (generated at start-up: soft puffs merged into one shape, brushed/streaked edges, soft lavender-to-white lighting) on flat cards facing the gallery; shader recolors them for sunset. Accepted by Eason. | Built v5 |
| 2026-12-02 | Eason | The mountains look ugly (blurry green texture) | L1 code + shader renamed to `paint_*.glsl` | Mountains are now two painted panorama rings like layered anime background boards: far range (r 2150, 3 ridge layers, snowy peaks with rock streaks, blue haze) and near forest range (r 1900, 2 layers, tree-line silhouettes). Light/shadow follows small ridges near the top and whole mountain masses lower down. 3D land keeps only the valley and foothills. Both rings stay beyond r 1900 (past any neighbour's far wall). More decoration to come after the art team delivers. | Built v6 |
| 2026-12-02 | Art Team (via Eason) | Blunt-tipped grass: pointed blades look too fragmented | L1 | Blades stay almost equally wide to the top and end in a small rounded cap; blades widened (1.8-2.8 instead of 1.1-1.9). Same density, colors and wind. | Built |
| 2026-12-02 | Art Team (via Eason) | Grass and ground have an obvious color difference; growth and ground too even; wants Ghibli-like grass (2 reference images) | L1 | One shared meadow color field now colors ground, grass and nearby land (grass roots = ground tone, sunlit tips). Ground is a painted texture with brush strokes on a mesh with gentle mounds (flat on path, doorways, pedestals, screens, edges). Tufts grow in clumps from a growth field (lush tall clumps vs short thin patches showing ground), 2-5 blades fanning out and combed by a local wind direction, ~15% darker clumps. | Built |
| 2026-12-03 | Art Team (cy & qxy, via Eason) | New layout from a top-view sketch: cy (3 × 2D + 1 × 3D) and qxy (1 × 2D + 1 × 3D) share the room; sculptures in the middle, stone path circling them from the South gate to the North gate; grass between the stones, a bit shorter | L1 (painting/statue placement + decor) | Done as sketched. Kept 4 paintings + 2 statues (rubric). NE slot left empty and a second West screen added; the 4th Painting field keeps the teacher getter name `getNorthRightPainting()`. New labeled placeholders per artist. | Built |
| 2026-12-02 | Art Team | Sculpture idea: birds/fish hung from above by threads hitting a man-made object | Pending | Engine scales every `.obj` to 115 units on a floor pedestal, so a hanging piece must be scanned/modelled as ONE object including its frame. To discuss before Dec 5. | Open |

## 4. Key Milestones (Agreed)
- **2026-12-05**: Final artwork images, 3D `.obj` models (or built-in selections), and English FFCC copy delivered.
- **2026-12-08**: L2 engine customization approval cutoff.
- **2026-12-12**: Feature freeze & rehearsal.
- **2026-12-16**: Gym exhibition & live presentation.
- **2026-12-23**: Final turn-in deadline.
