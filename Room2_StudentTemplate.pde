// ============================================================================
// Room2_StudentTemplate.pde — Team new Gallery() Curated Room (AP CSA Units 1-3)
// Theme: an open meadow gallery. Artworks stand on folding screens in the grass
// (Lacey's sketch); story arc = human overdevelopment -> nature reclaims what we
// built -> a balance where both live together.
// ============================================================================
// AP CSA UNITS 1-3 COMPLIANCE (NO UNIT 4 ARRAYS / ARRAYLISTS):
// - Unit 1: Primitives, Math (sin/cos/sqrt/floor), String, calling object methods
// - Unit 2: for-loops (stepping-stone path, ruined pillar stumps, nested loops that
//           build the sky / hills / grass), if/else-if/else proximity selection,
//           compound booleans (&&, ||, !) for collision and grass placement
// - Unit 3: Private encapsulation, composition (4 Paintings, 2 Statues,
//           1 GalleryLight), overloaded constructors chained with this(...)
// ============================================================================
// MERGE NOTE: the sky dome, clouds and mountains reach outside this room's
// X [-500, 500] / Z [-600, 600] footprint. To stay out of other rooms:
// - land is flat (y = 130.5, just under a neighbour's floor at y = 130) inside
//   the North/South corridor until |z| > 1830, past the neighbours' far walls;
// - when this room is only drawn as a NEIGHBOUR of the visitor's room, it draws
//   just the half of the sky/land that faces away from the visitor's room, so
//   it never cuts through the room on the visitor's other side;
// - showDistantLandscape = false turns all of it off (footprint-only fallback).
// ============================================================================

class Room2_StudentTemplate {
  // === STUDENT TODO 1 (AP CSA Unit 3: Class Creation & Encapsulation) ===
  private String roomTitle;
  private String curatorNames;

  // 4 Individual Wall Paintings (no Unit 4 arrays)
  private Painting westPainting;
  private Painting eastPainting;
  private Painting northLeftPainting;
  private Painting northRightPainting;

  // 2 Individual Floor Statues placed at (x, z) coordinates
  private Statue westFloorStatue;
  private Statue eastFloorStatue;

  // 1 GalleryLight Object Reference encapsulating the room's lighting condition
  private GalleryLight roomLight;

  // L1 custom decor: open-air meadow scenery, built ONCE in the constructor
  // and only re-drawn each frame (fast enough for the 10-room merge).
  private PShape skyNorth;
  private PShape skySouth;
  private PShape landNorth;
  private PShape landSouth;
  private PShape cloudsNorth;
  private PShape cloudsSouth;
  private PShape meadowGround;
  private PShape grassFieldA;
  private PShape grassFieldB;
  private boolean showDistantLandscape = true;

  // === STUDENT TODO 2 (AP CSA Unit 3: Constructor & Overloading) ===
  // Overloaded 1-parameter constructor (required by teacher integration) chains via this(...)
  public Room2_StudentTemplate(GalleryEngine engine) {
    this(engine, 0.95f);
  }

  // Full 2-parameter constructor: custom sunlight intensity (0.20f to 1.40f)
  public Room2_StudentTemplate(GalleryEngine engine, float sunIntensity) {
    this.roomTitle = "Sala II: Team new Gallery() - Curatorial Preview";
    this.curatorNames = "Curated by: Team new Gallery() (Eason & AP 2D Art)";

    // Overloaded 11-argument custom RGB GalleryLight: warm sunny daylight.
    // The "sun" sits high at y = -1500 so the engine's light-fixture box is
    // hidden far above the meadow (visitors can only look up about 56 degrees).
    this.roomLight = new GalleryLight(
      "Sunny Meadow Daylight",
      166, 168, 160,
      196, 186, 156,
      0.0f, -1500.0f, 0.0f,
      sunIntensity
    );

    // TODO 2A: 4 Painting objects in the canonical slots matching the room minimap.
    // Aspect ratios match the placeholder textures in data/new_gallery/ (3:2 and 4:5).
    this.westPainting = new Painting(
      engine,
      "West Wall Preview (Slot 1)",
      "Team new Gallery()",
      "2026, Digital Placeholder (3:2)",
      "new_gallery/placeholder_west.jpg",
      "WEST",
      -492.0f, -15.0f, 0.0f,
      270.0f, 180.0f,
      false,
      "FORM & CONTENT: Placeholder 3:2 canvas on a freestanding folding screen at (-492, -15, 0), standing in open meadow grass instead of on a museum wall.",
      "CONTEXT: Follows Lacey's sketch of V-shaped screens in a field. Story arc: human overdevelopment, nature reclaiming what we built, then balance."
    );

    this.eastPainting = new Painting(
      engine,
      "East Wall Preview (Slot 2)",
      "Team new Gallery()",
      "2026, Digital Placeholder (3:2)",
      "new_gallery/placeholder_east.jpg",
      "EAST",
      492.0f, -15.0f, 0.0f,
      270.0f, 180.0f,
      false,
      "FORM & CONTENT: Placeholder 3:2 canvas on the East folding screen at (+492, -15, 0), balancing the West screen across the meadow path.",
      "CONTEXT: Frame width and height (270 x 180) lock to the 1200 x 800 pixel aspect ratio so artwork textures display with zero distortion."
    );

    this.northLeftPainting = new Painting(
      engine,
      "North-West Preview (Slot 3)",
      "Team new Gallery()",
      "2026, Digital Placeholder (4:5)",
      "new_gallery/placeholder_north_left.jpg",
      "NORTH",
      -295.0f, -20.0f, -592.0f,
      160.0f, 200.0f,
      false,
      "FORM & CONTENT: Placeholder 4:5 portrait canvas on the North-West screen at (-295, -20, -592), leaving the North stone gate completely clear.",
      "CONTEXT: Positioned at y = -20 with height 200 so the lower brass plaque stays cleanly above the meadow ground at y = +130."
    );

    this.northRightPainting = new Painting(
      engine,
      "North-East Preview (Slot 4)",
      "Team new Gallery()",
      "2026, Digital Placeholder (3:2)",
      "new_gallery/placeholder_north_right.jpg",
      "NORTH",
      295.0f, -10.0f, -592.0f,
      225.0f, 150.0f,
      false,
      "FORM & CONTENT: Placeholder 3:2 canvas on the North-East screen at (+295, -10, -592), framed between the North stone gate and the hills.",
      "CONTEXT: All team assets live under data/new_gallery/ to prevent filename collisions when all class rooms are merged for exhibition day."
    );

    // TODO 2B: 2 Floor Statue objects placed symmetrically at x = +/-200, z = +340.
    // Verified 0.00% HUD overlap across the entire walkable floor (d_WE = 448.2 > 250+195,
    // d_statues = 400 > 195+195) while leaving center aisle X in [-100, +100] unobstructed.
    // Uses Full 11-parameter Statue constructor (cube BLOCK pedestal like Lacey's sketch & 20 deg/s):
    this.westFloorStatue = new Statue(
      engine,
      "West Sculpture Preview",
      "Team new Gallery()",
      "2026, Built-in Marble Placeholder",
      "MEDICI_BUST",
      -200.0f, 340.0f,
      "BLOCK",
      20.0f,
      "FORM & CONTENT: Built-in portrait bust on a cube BLOCK pedestal at (-200, +340), rotating at 20 deg/s in the meadow near the South gate.",
      "CONTEXT: Placeholder until the art team's handmade sculpture is scanned in Meshy. Placed for 0% HUD conflict with all 4 paintings."
    );

    // Uses Overloaded 9-parameter Statue constructor (chains via this(...) -> BLOCK & 30 deg/s):
    this.eastFloorStatue = new Statue(
      engine,
      "East Sculpture Preview",
      "Team new Gallery()",
      "2026, Built-in Porphyry Placeholder",
      "PORPHYRY_URN",
      200.0f, 340.0f,
      "FORM & CONTENT: Built-in ceremonial porphyry urn on a default BLOCK pedestal at (+200, +340), rotating at 30 deg/s across the meadow path.",
      "CONTEXT: Demonstrates AP CSA Unit 3 constructor overloading by invoking the 9-argument Statue constructor with default pedestal and rotation values."
    );

    // TODO 2C (L1 decor): build the open-air scenery once.
    this.skyNorth = buildSkyDome(-1);
    this.skySouth = buildSkyDome(1);
    this.landNorth = buildDistantLand(-1);
    this.landSouth = buildDistantLand(1);
    this.cloudsNorth = buildClouds(-1);
    this.cloudsSouth = buildClouds(1);
    this.meadowGround = buildMeadowGround();
    this.grassFieldA = buildGrassField(true);
    this.grassFieldB = buildGrassField(false);
  }

  // === STUDENT TODO 3 (AP CSA Unit 2: Loops & Unit 3: Method Calls) ===
  public void display(GalleryEngine engine) {
    // 1. Unlit painterly scenery (sky, mountains, ground, grass keep their own colors)
    noLights();
    if (this.showDistantLandscape) {
      drawDistantLandscape();
    }
    shape(this.meadowGround);
    drawGrassInWind(this.grassFieldA, 0.0f);
    drawGrassInWind(this.grassFieldB, 1.9f);

    // 2. Turn the room's daylight back on for the solid 3D objects
    if (this.roomLight != null) {
      this.roomLight.display(engine);
    }

    // TODO 3A (AP CSA Unit 2: for-loop): stepping stones every 80 units along the meadow path
    for (int zPos = -480; zPos <= 480; zPos += 80) {
      drawSteppingStone(zPos);
    }

    // TODO 3B (AP CSA Unit 2: for-loop): ruined pillar stumps every 150 units along the
    // East & West edges, skipping the middle where the painting screens stand
    for (int zPos = -450; zPos <= 450; zPos += 150) {
      if (Math.abs(zPos) > 200) {
        drawRuinedStump(-470.0f, zPos);
        drawRuinedStump(470.0f, zPos);
      }
    }

    // Folding screens behind the 4 paintings (V-shaped, from Lacey's sketch)
    // (y, frame width, frame height must match each Painting's constructor values)
    drawFoldingScreen(this.westPainting, -15.0f, 270.0f, 180.0f, HALF_PI, 1);
    drawFoldingScreen(this.eastPainting, -15.0f, 270.0f, 180.0f, -HALF_PI, -1);
    drawFoldingScreen(this.northLeftPainting, -20.0f, 160.0f, 200.0f, 0.0f, -1);
    drawFoldingScreen(this.northRightPainting, -10.0f, 225.0f, 150.0f, 0.0f, 1);

    // Display all 4 Paintings
    if (this.westPainting != null) {
      this.westPainting.display(engine);
    }
    if (this.eastPainting != null) {
      this.eastPainting.display(engine);
    }
    if (this.northLeftPainting != null) {
      this.northLeftPainting.display(engine);
    }
    if (this.northRightPainting != null) {
      this.northRightPainting.display(engine);
    }

    // Display both 3D Floor Statues
    if (this.westFloorStatue != null) {
      this.westFloorStatue.display(engine);
    }
    if (this.eastFloorStatue != null) {
      this.eastFloorStatue.display(engine);
    }
  }

  public void drawNorthClosedWall(GalleryEngine engine) {
    engine.drawClosedDoorwayPanel("NORTH", "FUTURE ROOM 3 CONNECTION");
  }

  // === STUDENT TODO 4 (AP CSA Unit 2: Selection if / else if / else) ===
  public Painting getActivePainting(float visitorX, float visitorZ) {
    if (this.westPainting != null && this.westPainting.isVisitorNear(visitorX, visitorZ)) {
      return this.westPainting;
    } else if (this.eastPainting != null && this.eastPainting.isVisitorNear(visitorX, visitorZ)) {
      return this.eastPainting;
    } else if (this.northLeftPainting != null && this.northLeftPainting.isVisitorNear(visitorX, visitorZ)) {
      return this.northLeftPainting;
    } else if (this.northRightPainting != null && this.northRightPainting.isVisitorNear(visitorX, visitorZ)) {
      return this.northRightPainting;
    } else {
      return null;
    }
  }

  public Statue getActiveStatue(float visitorX, float visitorZ) {
    if (this.westFloorStatue != null && this.westFloorStatue.isVisitorNear(visitorX, visitorZ)) {
      return this.westFloorStatue;
    } else if (this.eastFloorStatue != null && this.eastFloorStatue.isVisitorNear(visitorX, visitorZ)) {
      return this.eastFloorStatue;
    } else {
      return null;
    }
  }

  // === STUDENT TODO 5 (AP CSA Unit 2: Compound Booleans + Collision) ===
  public boolean canMoveTo(float nextX, float nextZ) {
    boolean insideEastWestWalls = (nextX > -445.0f && nextX < 445.0f);
    boolean insideNorthSouthWalls = (nextZ > -545.0f && nextZ < 545.0f);
    boolean inSouthDoorwayRecess = (nextX > -80.0f && nextX < 80.0f && nextZ >= 545.0f && nextZ < 585.0f);

    boolean insideRoomOrDoor = (insideEastWestWalls && insideNorthSouthWalls) || inSouthDoorwayRecess;
    boolean hitsStatue = (this.westFloorStatue != null && this.westFloorStatue.collidesWithVisitor(nextX, nextZ))
                      || (this.eastFloorStatue != null && this.eastFloorStatue.collidesWithVisitor(nextX, nextZ));

    return insideRoomOrDoor && !hitsStatue;
  }

  // ==========================================================================
  // PRIVATE HELPERS (L1 decor) — all inside this class, no globals for the merge
  // ==========================================================================

  // Repeatable pseudo-random number in [0, 1) from two grid indices (Unit 1 Math).
  // Same inputs -> same output, so the meadow looks identical every run, and we
  // never touch the shared random()/noise() seeds that other rooms might use.
  private float hash01(int i, int j) {
    double v = Math.sin(i * 127.1 + j * 311.7) * 43758.5453;
    return (float) (v - Math.floor(v));
  }

  // 0 below edge0, 1 above edge1, smooth S-curve in between.
  private float smooth01(float edge0, float edge1, float v) {
    float t = constrain((v - edge0) / (edge1 - edge0), 0.0f, 1.0f);
    return t * t * (3.0f - 2.0f * t);
  }

  // Sunny meadow color at (x, z): blotchy greens, a worn dirt path along the
  // centre line (fading out past the room), and darker speckles.
  private int groundColor(float x, float z) {
    float blotch = (float) (0.5 + 0.5 * Math.sin(x * 0.011 + 0.7) * Math.cos(z * 0.009 + 1.9));
    float streak = (float) (0.5 + 0.5 * Math.sin((x - z) * 0.023 + 2.3));
    int c = lerpColor(color(58, 116, 44), color(86, 148, 56), blotch);
    c = lerpColor(c, color(150, 188, 78), streak * 0.35f);

    float path = (1.0f - smooth01(18.0f, 58.0f, Math.abs(x))) * (1.0f - smooth01(600.0f, 900.0f, Math.abs(z)));
    c = lerpColor(c, color(160, 146, 104), path * 0.75f);

    float speck = hash01((int) Math.floor(x / 9.0f), (int) Math.floor(z / 9.0f));
    if (speck > 0.88f) {
      c = lerpColor(c, color(46, 96, 38), 0.3f);
    }
    return c;
  }

  // Height of the land outside our room (0 = flat ground): rolling hills nearby
  // and a ring of taller green mountains far away.
  // Neighbour rooms sit in the North/South corridor (|x| < 510) up to |z| = 1812,
  // so inside the corridor the land stays flat until r > 1900 (|z| > 1830).
  private float landHeight(float x, float z) {
    float r = (float) Math.sqrt(x * x + z * z);
    float corridorSafe = Math.max(smooth01(560.0f, 1200.0f, Math.abs(x)), smooth01(1900.0f, 2000.0f, r));

    float hillsZone = smooth01(650.0f, 1150.0f, r);
    float rolling = (float) (0.55 + 0.22 * Math.sin(x * 0.0024 + 1.3)
                                  + 0.18 * Math.sin(z * 0.0019 + 0.4)
                                  + 0.12 * Math.sin((x + z) * 0.0041 + 2.1));
    float hills = 220.0f * rolling * hillsZone;

    float angle = (float) Math.atan2(z, x);
    float peaks = (float) (0.55 + 0.25 * Math.sin(angle * 3.0 + 1.0)
                                + 0.20 * Math.sin(angle * 7.0 + 2.0)
                                + 0.12 * Math.sin(angle * 13.0 + 0.5));
    float mountainZone = smooth01(1450.0f, 1850.0f, r) * (1.0f - 0.3f * smooth01(1950.0f, 2050.0f, r));
    float mountains = (320.0f + 420.0f * peaks) * mountainZone;

    return (hills + mountains) * corridorSafe;
  }

  // Half of a sunny sky dome (radius 2200): half = +1 is the South half (z >= 0),
  // half = -1 the North half. Greenish-blue haze below the horizon, pale blue at
  // the horizon, deep blue overhead.
  private PShape buildSkyDome(int half) {
    float radius = 2200.0f;
    int rings = 18;
    int slices = 24;
    float startAngle = (half > 0) ? 0.0f : PI;

    PShape s = createShape();
    s.beginShape(QUADS);
    s.noStroke();
    for (int k = 0; k < rings; k++) {
      float e0 = elevationAt(k, rings);
      float e1 = elevationAt(k + 1, rings);
      int c0 = skyColorAt(e0);
      int c1 = skyColorAt(e1);
      for (int j = 0; j < slices; j++) {
        float a0 = startAngle + PI * j / slices;
        float a1 = startAngle + PI * (j + 1) / slices;
        s.fill(c0);
        s.vertex(domeX(radius, e0, a0), domeY(radius, e0), domeZ(radius, e0, a0));
        s.vertex(domeX(radius, e0, a1), domeY(radius, e0), domeZ(radius, e0, a1));
        s.fill(c1);
        s.vertex(domeX(radius, e1, a1), domeY(radius, e1), domeZ(radius, e1, a1));
        s.vertex(domeX(radius, e1, a0), domeY(radius, e1), domeZ(radius, e1, a0));
      }
    }
    s.endShape();
    return s;
  }

  // Ring elevations from 0.3 rad below the horizon up to straight overhead,
  // packed more tightly near the horizon where the colors change fastest.
  private float elevationAt(int k, int rings) {
    float t = (float) k / rings;
    return -0.3f + (HALF_PI + 0.3f) * (float) Math.pow(t, 1.6);
  }

  private int skyColorAt(float elevation) {
    int haze = color(162, 196, 200);
    int horizon = color(198, 224, 240);
    int middle = color(122, 178, 232);
    int zenith = color(62, 128, 210);
    if (elevation <= 0.0f) {
      return haze;
    } else if (elevation < 0.1f) {
      return lerpColor(haze, horizon, elevation / 0.1f);
    } else if (elevation < 0.6f) {
      return lerpColor(horizon, middle, (elevation - 0.1f) / 0.5f);
    } else {
      return lerpColor(middle, zenith, (elevation - 0.6f) / (HALF_PI - 0.6f));
    }
  }

  private float domeX(float radius, float elevation, float angle) {
    return radius * (float) (Math.cos(elevation) * Math.cos(angle));
  }

  private float domeY(float radius, float elevation) {
    return 130.0f - radius * (float) Math.sin(elevation);
  }

  private float domeZ(float radius, float elevation, float angle) {
    return radius * (float) (Math.cos(elevation) * Math.sin(angle));
  }

  // Half of the ground disc + hills + mountains around the room (radius 2050).
  // Flat parts sit at y = 130.5 so they hide under a neighbour room's floor.
  private PShape buildDistantLand(int half) {
    int rings = 36;
    int slices = 60;
    float maxRadius = 2050.0f;
    float startAngle = (half > 0) ? 0.0f : PI;

    PShape s = createShape();
    s.beginShape(QUADS);
    s.noStroke();
    for (int i = 0; i < rings; i++) {
      float r0 = maxRadius * (float) Math.pow((float) i / rings, 1.4);
      float r1 = maxRadius * (float) Math.pow((float) (i + 1) / rings, 1.4);
      for (int j = 0; j < slices; j++) {
        float a0 = startAngle + PI * j / slices;
        float a1 = startAngle + PI * (j + 1) / slices;
        addLandVertex(s, r0, a0);
        addLandVertex(s, r0, a1);
        addLandVertex(s, r1, a1);
        addLandVertex(s, r1, a0);
      }
    }
    s.endShape();
    return s;
  }

  private void addLandVertex(PShape s, float r, float angle) {
    float x = r * (float) Math.cos(angle);
    float z = r * (float) Math.sin(angle);
    float h = landHeight(x, z);

    // Higher land turns into forest-green mountains with sunlit yellow-green crests.
    int c = lerpColor(groundColor(x, z), color(66, 128, 60), smooth01(120.0f, 480.0f, h));
    c = lerpColor(c, color(140, 184, 86), smooth01(450.0f, 750.0f, h) * 0.5f);

    // Slopes facing the sun (South-West, same side as the engine's light) are brighter.
    float lit = constrain(1.0f + (landHeight(x - 20.0f, z + 20.0f) - landHeight(x + 20.0f, z - 20.0f)) * 0.004f, 0.85f, 1.15f);
    c = color(red(c) * lit, green(c) * lit, blue(c) * lit);

    // Light atmospheric haze: far mountains turn slightly blue-green, still green.
    float fog = (float) Math.pow(smooth01(600.0f, 2050.0f, r), 1.3) * 0.45f;
    c = lerpColor(c, color(162, 196, 200), fog);

    s.fill(c);
    s.vertex(x, 130.5f - h, z);
  }

  // Fluffy white cumulus clouds in one half of the sky. Every cloud is a row of
  // 5-8 flattened puffs, high enough (y < -400) to never touch any room.
  private PShape buildClouds(int half) {
    PShape s = createShape();
    s.beginShape(QUADS);
    s.noStroke();

    int cloudCount = 18;
    for (int c = 0; c < cloudCount; c++) {
      float a = TWO_PI * (c + 0.6f * hash01(c, 3)) / cloudCount;
      boolean inThisHalf = (half > 0) == (Math.sin(a) >= 0.0);
      if (inThisHalf) {
        float e = radians(18.0f + 16.0f * hash01(c, 7));
        float d = 1650.0f + 250.0f * hash01(c, 11);
        float cx = d * (float) (Math.cos(e) * Math.cos(a));
        float cy = 130.0f - d * (float) Math.sin(e);
        float cz = d * (float) (Math.cos(e) * Math.sin(a));
        float size = 70.0f + 60.0f * hash01(c, 13);
        int puffs = 5 + (int) (4.0f * hash01(c, 17));

        for (int p = 0; p < puffs; p++) {
          float fromMiddle = Math.abs(p - (puffs - 1) * 0.5f) / puffs;
          float along = (p - (puffs - 1) * 0.5f) * size * 0.75f + (hash01(c * 5 + p, 19) - 0.5f) * size * 0.3f;
          float lift = hash01(c * 7 + p, 23) * size * 0.4f * (1.0f - fromMiddle);
          float puffR = size * (0.6f + 0.5f * hash01(c * 11 + p, 29)) * (1.0f - 0.4f * fromMiddle);
          // Spread puffs sideways (perpendicular to the view from the room centre)
          addPuff(s, cx - (float) Math.sin(a) * along, cy - lift, cz + (float) Math.cos(a) * along, puffR);
        }
      }
    }
    s.endShape();
    return s;
  }

  // One cloud puff: a squashed sphere with a flat bottom, white on top and
  // light blue-gray underneath.
  private void addPuff(PShape s, float px, float py, float pz, float r) {
    int rings = 8;
    int slices = 12;
    for (int i = 0; i < rings; i++) {
      float u0 = -HALF_PI + PI * i / rings;
      float u1 = -HALF_PI + PI * (i + 1) / rings;
      for (int j = 0; j < slices; j++) {
        float v0 = TWO_PI * j / slices;
        float v1 = TWO_PI * (j + 1) / slices;
        addPuffVertex(s, px, py, pz, r, u0, v0);
        addPuffVertex(s, px, py, pz, r, u0, v1);
        addPuffVertex(s, px, py, pz, r, u1, v1);
        addPuffVertex(s, px, py, pz, r, u1, v0);
      }
    }
  }

  private void addPuffVertex(PShape s, float px, float py, float pz, float r, float u, float v) {
    float up = Math.max((float) Math.sin(u), -0.3f);   // flat cloud bottom
    float ring = (float) Math.cos(u);
    float shade = (up + 0.3f) / 1.3f;
    s.fill(lerpColor(color(204, 216, 232), color(255, 255, 255), (float) Math.pow(shade, 0.7)));
    s.vertex(px + ring * (float) Math.cos(v) * r * 1.25f,
             py - up * r * 0.7f,
             pz + ring * (float) Math.sin(v) * r);
  }

  // Sun in the South-West sky (the same side the engine's light comes from).
  private void drawSun() {
    float a = PI * 0.68f;
    float e = radians(32);
    float d = 2050.0f;
    noStroke();
    pushMatrix();
    translate(d * (float) (Math.cos(e) * Math.cos(a)), 130.0f - d * (float) Math.sin(e), d * (float) (Math.cos(e) * Math.sin(a)));
    fill(255, 250, 226);
    sphere(60);
    fill(255, 246, 210, 70);
    sphere(105);
    popMatrix();
  }

  // Meadow ground inside our own footprint, 0.5 above the standard floor plane.
  private PShape buildMeadowGround() {
    float step = 20.0f;
    PShape s = createShape();
    s.beginShape(QUADS);
    s.noStroke();
    for (float x = -500.0f; x < 500.0f; x += step) {
      for (float z = -600.0f; z < 600.0f; z += step) {
        s.fill(groundColor(x, z));
        s.vertex(x, 129.5f, z);
        s.fill(groundColor(x + step, z));
        s.vertex(x + step, 129.5f, z);
        s.fill(groundColor(x + step, z + step));
        s.vertex(x + step, 129.5f, z + step);
        s.fill(groundColor(x, z + step));
        s.vertex(x, 129.5f, z + step);
      }
    }
    s.endShape();
    return s;
  }

  // Soft, dense grass: tufts of 3 long thin blades on a jittered 10-unit grid.
  // Half the tufts go in group A and half in group B so they sway out of step.
  private PShape buildGrassField(boolean wantGroupA) {
    PShape s = createShape();
    s.beginShape(QUADS);
    s.noStroke();

    int cols = 100;
    int rows = 120;
    for (int gx = 0; gx < cols; gx++) {
      for (int gz = 0; gz < rows; gz++) {
        boolean inGroupA = hash01(gx * 3 + 5, gz * 7 + 1) < 0.5f;
        float x = constrain(-495.0f + gx * 10.0f + (hash01(gx, gz) - 0.5f) * 9.0f, -498.0f, 498.0f);
        float z = constrain(-595.0f + gz * 10.0f + (hash01(gz + 71, gx + 13) - 0.5f) * 9.0f, -598.0f, 598.0f);

        boolean onPath = Math.abs(x) < 38.0f;
        boolean onPedestal = dist(x, z, -200.0f, 340.0f) < 46.0f || dist(x, z, 200.0f, 340.0f) < 46.0f;
        boolean onDoorSill = Math.abs(x) < 100.0f && Math.abs(z) > 560.0f;

        if (inGroupA == wantGroupA && !onPath && !onPedestal && !onDoorSill) {
          addTuft(s, x, z, gx, gz);
        }
      }
    }
    s.endShape();
    return s;
  }

  private void addTuft(PShape s, float x, float z, int gx, int gz) {
    // Short grass in front of the screens so it never hides a painting's plaque;
    // tall wild grass in the edge band visitors cannot walk into.
    boolean frontOfSideScreen = Math.abs(x) > 400.0f && Math.abs(z) < 230.0f;
    boolean frontOfNorthScreen = z < -480.0f && Math.abs(Math.abs(x) - 295.0f) < 210.0f;
    boolean nearScreen = frontOfSideScreen || frontOfNorthScreen;
    boolean edgeBand = Math.abs(x) > 445.0f || Math.abs(z) > 545.0f;
    boolean nearGate = Math.abs(x) < 140.0f;
    boolean tall = edgeBand && !nearScreen && !nearGate;
    boolean pathEdge = Math.abs(x) < 64.0f;

    float dryPatch = 0.7f * smooth01(0.65f, 0.95f, (float) (0.5 + 0.5 * Math.sin(x * 0.013 + z * 0.007 + 1.1)));
    if (tall) {
      dryPatch = Math.max(dryPatch, 0.45f);
    }

    for (int b = 0; b < 3; b++) {
      float h1 = hash01(gx * 13 + b, gz * 17 + 3);
      float h2 = hash01(gz * 11 + b * 5, gx * 19 + 7);
      float h3 = hash01(gx * 23 + b * 9, gz * 29 + 11);

      float height;
      if (tall) {
        height = 42.0f + 36.0f * h1;
      } else if (pathEdge || nearScreen) {
        height = 6.0f + 8.0f * h1;
      } else {
        height = 16.0f + 16.0f * h1;
      }
      float width = 1.1f + 0.8f * h2;
      float faceAngle = TWO_PI * h3;
      float leanAngle = TWO_PI * h2 + 0.8f;
      float lean = height * (0.2f + 0.3f * h1);

      int baseC = color(44, 92, 36);
      int midC = lerpColor(color(98, 160, 60), color(160, 160, 84), dryPatch * h3);
      int tipC = lerpColor(color(176, 212, 104), color(222, 216, 148), dryPatch * (0.4f + 0.6f * h2));

      float bx = x + (h1 - 0.5f) * 5.0f;
      float bz = z + (h3 - 0.5f) * 5.0f;
      addBlade(s, bx, bz, height, width, faceAngle,
               lean * (float) Math.cos(leanAngle), lean * (float) Math.sin(leanAngle),
               baseC, midC, tipC);
    }
  }

  // One blade = a long thin strip of 4 segments that bends more toward the top
  // (lean grows with t * t) and narrows to a soft rounded tip (not a sharp point).
  private void addBlade(PShape s, float bx, float bz, float height, float width, float faceAngle,
                        float leanX, float leanZ, int baseC, int midC, int tipC) {
    float px = (float) Math.cos(faceAngle) * width * 0.5f;
    float pz = (float) Math.sin(faceAngle) * width * 0.5f;
    int segments = 4;
    for (int k = 0; k < segments; k++) {
      float t0 = (float) k / segments;
      float t1 = (float) (k + 1) / segments;
      float w0 = 1.0f - 0.7f * (float) Math.pow(t0, 1.5);
      float w1 = 1.0f - 0.7f * (float) Math.pow(t1, 1.5);
      float x0 = bx + leanX * t0 * t0;
      float z0 = bz + leanZ * t0 * t0;
      float x1 = bx + leanX * t1 * t1;
      float z1 = bz + leanZ * t1 * t1;
      float y0 = 129.5f - height * t0;
      float y1 = 129.5f - height * t1;

      s.fill(bladeColor(t0, baseC, midC, tipC));
      s.vertex(x0 - px * w0, y0, z0 - pz * w0);
      s.vertex(x0 + px * w0, y0, z0 + pz * w0);
      s.fill(bladeColor(t1, baseC, midC, tipC));
      s.vertex(x1 + px * w1, y1, z1 + pz * w1);
      s.vertex(x1 - px * w1, y1, z1 - pz * w1);
    }
  }

  // Smooth color along a blade: dark root -> green middle -> light tip.
  private int bladeColor(float t, int baseC, int midC, int tipC) {
    if (t < 0.5f) {
      return lerpColor(baseC, midC, t / 0.5f);
    } else {
      return lerpColor(midC, tipC, (t - 0.5f) / 0.5f);
    }
  }

  // Wind: lean the whole grass group sideways a little, more at the tips than
  // at the roots (a shear anchored at the ground), swinging back and forth.
  private void drawGrassInWind(PShape grass, float phase) {
    float sway = 0.07f * (float) Math.sin(frameCount * 0.035 + phase);
    pushMatrix();
    translate(0, 129.5f, 0);
    applyMatrix(1, sway, 0, 0,
                0, 1, 0, 0,
                0, sway * 0.5f, 1, 0,
                0, 0, 0, 1);
    translate(0, -129.5f, 0);
    shape(grass);
    popMatrix();
  }

  // Where is our room's centre compared with the visitor's room centre?
  // modelX/modelZ give (0, 0) when we ARE the visitor's room, and e.g.
  // z = -1208 when we are drawn as the neighbour beyond its North doorway.
  private void drawDistantLandscape() {
    float offsetX = modelX(0, 0, 0);
    float offsetZ = modelZ(0, 0, 0);
    boolean sameX = Math.abs(offsetX) < 1.0f;
    boolean isVisitorRoom = sameX && Math.abs(offsetZ) < 1.0f;
    boolean drawNorth = isVisitorRoom || (sameX && offsetZ < 0.0f);
    boolean drawSouth = isVisitorRoom || (sameX && offsetZ > 0.0f);

    if (drawNorth) {
      shape(this.skyNorth);
      shape(this.landNorth);
      shape(this.cloudsNorth);
    }
    if (drawSouth) {
      shape(this.skySouth);
      shape(this.landSouth);
      shape(this.cloudsSouth);
      drawSun();
    }
  }

  private void drawSteppingStone(int zPos) {
    float wobble = (float) Math.sin(zPos * 0.05) * 8.0f;
    noStroke();
    fill(152, 148, 138);
    pushMatrix();
    translate(wobble, 128.2f, zPos);
    rotateY((float) Math.sin(zPos * 0.11) * 0.35f);
    box(34, 3, 26);
    popMatrix();
  }

  // A broken concrete pillar being swallowed by the meadow (man-made ruin + moss).
  private void drawRuinedStump(float x, int zPos) {
    float height = 40.0f + 70.0f * hash01((int) x, zPos);
    noStroke();
    fill(176, 172, 160);
    pushMatrix();
    translate(x, 130.0f - height * 0.5f, zPos);
    rotateY(0.3f * hash01(zPos, (int) x));
    box(30, height, 30);
    popMatrix();

    fill(78, 112, 52);
    pushMatrix();
    translate(x, 123.0f, zPos);
    box(36, 14, 36);
    popMatrix();
  }

  // V-shaped folding screen behind a painting (Lacey's sketch): a main panel
  // just behind the frame plus a wing panel hinged at one side, angled 20 degrees
  // toward the visitor. wingSide = +1 or -1 picks the hinge side.
  // Painting has no public getY()/size getters in the teacher's class, so the
  // painting's y and frame size are passed in.
  private void drawFoldingScreen(Painting p, float paintingY, float frameW, float frameH,
                                 float rotY, int wingSide) {
    if (p == null) {
      return;
    }
    float panelW = frameW + 70.0f;
    float topY = paintingY - frameH * 0.5f - 40.0f;
    float bottomY = 124.0f;
    float panelH = bottomY - topY;
    float centerY = (topY + bottomY) * 0.5f;
    float wingW = panelW * 0.4f;
    float wingAngle = radians(20);

    noStroke();
    pushMatrix();
    translate(p.getX(), 0, p.getZ());
    rotateY(rotY);

    // Main panel: front face 0.5 behind the frame back, back face 0.5 before
    // any neighbour wall at the room edge (no z-fighting).
    fill(226, 224, 238);
    pushMatrix();
    translate(0, centerY, -6.75f);
    box(panelW, panelH, 1.5f);
    popMatrix();

    // Darker lavender cap along the top edge (the sketch's pen line)
    fill(150, 148, 200);
    pushMatrix();
    translate(0, topY, -5.0f);
    box(panelW, 3, 4);
    popMatrix();

    // Small feet in front of the panel
    fill(120, 118, 150);
    pushMatrix();
    translate(-panelW * 0.4f, 127.0f, 2.0f);
    box(14, 6, 16);
    popMatrix();
    pushMatrix();
    translate(panelW * 0.4f, 127.0f, 2.0f);
    box(14, 6, 16);
    popMatrix();

    // Wing panel hinged at one vertical edge
    fill(214, 212, 232);
    pushMatrix();
    translate(wingSide * panelW * 0.5f, centerY, -6.75f);
    rotateY(-wingSide * wingAngle);
    translate(wingSide * wingW * 0.5f, 0, 0);
    box(wingW, panelH, 1.5f);
    popMatrix();

    popMatrix();
  }

  // ==========================================================================
  // DO NOT MODIFY BELOW: Required Doorway Interface for Teacher Integration
  // ==========================================================================
  public boolean isEnteringNorthDoor(float visitorX, float visitorZ) {
    return (visitorX > -80.0f && visitorX < 80.0f && visitorZ <= -562.0f);
  }

  public boolean isEnteringSouthDoor(float visitorX, float visitorZ) {
    return (visitorX > -80.0f && visitorX < 80.0f && visitorZ >= 562.0f);
  }

  public String getRoomTitle() { return this.roomTitle; }
  public String getCuratorNames() { return this.curatorNames; }
  public Painting getWestPainting() { return this.westPainting; }
  public Painting getEastPainting() { return this.eastPainting; }
  public Painting getNorthLeftPainting() { return this.northLeftPainting; }
  public Painting getNorthRightPainting() { return this.northRightPainting; }
  public Statue getWestFloorStatue() { return this.westFloorStatue; }
  public Statue getEastFloorStatue() { return this.eastFloorStatue; }
  public GalleryLight getRoomLight() { return this.roomLight; }
}
