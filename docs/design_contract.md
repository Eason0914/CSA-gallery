# Room Design Contract — Team `new Gallery()` (AP CSA × AP 2D Art)

> Written single source of truth agreed between AP CSA (Eason) and AP 2D Art teammates before final asset integration, preventing miscommunication ("避免口说无凭") and documenting scope trade-offs (Part B: 10 pts).

## 1. Team & Exhibition Metadata
- **Team Name**: `new Gallery()`
- **Git Branch**: `team-new-gallery`
- **Asset Subfolder**: `data/new_gallery/`
- **Room Class Name**: `Room2_StudentTemplate` *(keep starter contract name unless teacher requests rename)*
- **Room Title**: `Sala II: Team new Gallery() - Curatorial Preview` *(awaiting Art Team final theme title; ASCII only)*
- **Curator Names**: `Curated by: Team new Gallery() (Eason & AP 2D Art)` *(awaiting Art Team member names)*
- **Art-Side Final Decision Maker**: `<TBD>`
- **Curatorial Theme**: `<TBD — awaiting Art Team delivery>`
- **Lighting Mood / Preset**: `NATURAL_DAYLIGHT` (Intensity: `0.88f`, placeholder; ready to adjust once Art Team selects mood)

## 2. Room Coordinate Map (`X ∈ [-500, +500]`, `Z ∈ [-600, +600]`)
> Keep North (`Z=-600, X∈[-90,+90]`) & South (`Z=+600, X∈[-90,+90]`) doorway openings and center aisle (`X∈[-100,+100]`) completely unobstructed.

| Slot | Type | Title (≤30 chars) | Asset Path (`data/new_gallery/...`) | Pixel Size / Aspect | 3D Position `(x, y, z)` / Wall | Frame `(w × h)` / Pedestal & Speed | Copyright / Source |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| West Wall | Painting | `West Wall Preview (Slot 1)` *(TBD)* | `new_gallery/placeholder_west.jpg` | `1200×800` (3:2) | `(-492, -15, 0)` `WEST` | `270 × 180` | Placeholder |
| East Wall | Painting | `East Wall Preview (Slot 2)` *(TBD)* | `new_gallery/placeholder_east.jpg` | `1200×800` (3:2) | `(+492, -15, 0)` `EAST` | `270 × 180` | Placeholder |
| North-West | Painting | `North-West Preview (Slot 3)` *(TBD)* | `new_gallery/placeholder_north_left.jpg` | `800×1000` (4:5) | `(-295, -20, -592)` `NORTH` | `160 × 200` | Placeholder |
| North-East | Painting | `North-East Preview (Slot 4)` *(TBD)* | `new_gallery/placeholder_north_right.jpg` | `1200×800` (3:2) | `(+295, -10, -592)` `NORTH` | `225 × 150` | Placeholder |
| West Floor | Statue | `West Sculpture Preview` *(TBD)* | `MEDICI_BUST` *(placeholder)* | Built-in marble | `(-200, floor, +340)` | `COLUMN`, `+20 deg/s` | Built-in |
| East Floor | Statue | `East Sculpture Preview` *(TBD)* | `PORPHYRY_URN` *(placeholder)* | Built-in porphyry | `(+200, floor, +340)` | `BLOCK`, `+30 deg/s` *(overloaded ctor)* | Built-in |

## 3. Customization Requests & Tier Decisions (L1 / L2 / L3)
| Date | Requested By | Request Description | Tier (`L1`/`L2`/`L3`) | Decision & Compromise | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| — | — | *(Log every visual/decor request from group chat here)* | — | — | — |

## 4. Key Milestones (Agreed)
- **2026-12-05**: Final artwork images, 3D `.obj` models (or built-in selections), and English FFCC copy delivered.
- **2026-12-08**: L2 engine customization approval cutoff.
- **2026-12-12**: Feature freeze & rehearsal.
- **2026-12-16**: Gym exhibition & live presentation.
- **2026-12-23**: Final turn-in deadline.
