# Room Design Contract — AP CSA × AP 2D Art

> Written single source of truth agreed between AP CSA (Eason) and AP 2D Art teammates before implementation, preventing miscommunication ("避免口说无凭") and documenting scope trade-offs (Part B: 10 pts).

## 1. Team & Exhibition Metadata
- **Team Number / Room Slot**: `<TBD — confirm with teacher>`
- **Room Class Name**: `Room2_StudentTemplate` *(update only if teacher assigns a custom name)*
- **Room Title**: `<TBD — from Art Team>`
- **Curator Names**: `<TBD — Eason + Art Teammates>`
- **Art-Side Final Decision Maker**: `<TBD>`
- **Curatorial Theme**: `<TBD — 1-2 sentence summary>`
- **Lighting Mood / Preset**: `<WARM_MUSEUM | NATURAL_DAYLIGHT | DRAMATIC_CHIAROSCURO | SOFT_CONSERVATION | CUSTOM>` (Intensity: `0.85f`–`0.90f`)

## 2. Room Coordinate Map (`X ∈ [-500, +500]`, `Z ∈ [-600, +600]`)
> Keep North (`Z=-600, X∈[-90,+90]`) & South (`Z=+600, X∈[-90,+90]`) doorway openings and center aisle (`X∈[-100,+100]`) completely unobstructed.

| Slot | Type | Title (≤30 chars) | Asset Filename (`tX_...`) | Pixel Size / Aspect | 3D Position `(x, y, z)` / Wall | Frame `(w × h)` / Pedestal & Speed | Copyright / Source |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| West Wall | Painting | `<TBD>` | `<TBD>` | `<TBD>` | `(-492, -15, 0)` `WEST` | `<TBD>` | `<TBD>` |
| East Wall | Painting | `<TBD>` | `<TBD>` | `<TBD>` | `(+492, -15, 0)` `EAST` | `<TBD>` | `<TBD>` |
| North-West | Painting | `<TBD>` | `<TBD>` | `<TBD>` | `(-295, -10, -592)` `NORTH` | `<TBD>` | `<TBD>` |
| North-East | Painting | `<TBD>` | `<TBD>` | `<TBD>` | `(+295, -10, -592)` `NORTH` | `<TBD>` | `<TBD>` |
| West Floor | Statue | `<TBD>` | `<TBD>` | `<faces / style>` | `(-210, floor, -140)` | `<BLOCK/ROTATING/COLUMN, deg/s>` | `<TBD>` |
| East Floor | Statue | `<TBD>` | `<TBD>` | `<faces / style>` | `(+210, floor, -140)` | `<BLOCK/ROTATING/COLUMN, deg/s>` | `<TBD>` |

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
