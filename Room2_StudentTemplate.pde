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
// MERGE NOTE: the sky dome, clouds, valley and mountains reach outside this room's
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
  private PShape treesNorth;
  private PShape treesSouth;
  private PShape buildingsNorth;
  private PShape buildingsSouth;
  private PShape meadowGround;
  private PShape meadowProps;
  private PShape grassBand0;
  private PShape grassBand1;
  private PShape grassBand2;
  private PShape grassBand3;
  private boolean showDistantLandscape = true;
  private PShader toonShader;
  private boolean shaderReady;
  private float sunsetAmount;   // 0 = midday, 1 = full sunset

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
    this.treesNorth = buildTrees(-1);
    this.treesSouth = buildTrees(1);
    this.buildingsNorth = buildBuildings(-1);
    this.buildingsSouth = buildBuildings(1);

    // Comic shader: only used if both files are really there (otherwise the
    // room falls back to plain lighting instead of crashing the merged museum)
    File toonFrag = new File(engine.app.dataPath("new_gallery/toon_frag.glsl"));
    File toonVert = new File(engine.app.dataPath("new_gallery/toon_vert.glsl"));
    this.shaderReady = toonFrag.exists() && toonVert.exists();
    if (this.shaderReady) {
      this.toonShader = loadShader("new_gallery/toon_frag.glsl", "new_gallery/toon_vert.glsl");
    }
    this.sunsetAmount = 0.0f;
    this.meadowGround = buildMeadowGround();
    this.meadowProps = buildMeadowProps();
    this.grassBand0 = buildGrassField(0);
    this.grassBand1 = buildGrassField(1);
    this.grassBand2 = buildGrassField(2);
    this.grassBand3 = buildGrassField(3);
  }

  // === STUDENT TODO 3 (AP CSA Unit 2: Loops & Unit 3: Method Calls) ===
  public void display(GalleryEngine engine) {
    // 1. Daylight on, then the landscape (sky, mountains, valley, meadow, grass)
    if (this.roomLight != null) {
      this.roomLight.display(engine);
    }
    updateTimeOfDay();
    if (this.shaderReady) {
      drawSceneryComic(engine);
    } else {
      drawSceneryPlain(engine);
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

  // ==========================================================================
  // ANIME-STYLE LANDSCAPE (reference video): bright meadow -> valley with
  // patchwork fields, trees, a village and a windmill -> forested green
  // mountains -> snowy peaks, under a saturated blue sky with big cumulus clouds.
  // Clouds, trees, rocks and houses are drawn through a small toon shader
  // (data/new_gallery/toon_*.glsl): hard light/shadow edges + ink outlines.
  // ==========================================================================

  private boolean inHalf(float z, int half) {
    if (half > 0) {
      return z >= 0.0f;
    } else {
      return z < 0.0f;
    }
  }

  // Bright spring meadow color at (x, z): blotchy greens, a worn dirt path along
  // the centre line (fading out past the room), and darker speckles.
  private int groundColor(float x, float z) {
    float blotch = (float) (0.5 + 0.5 * Math.sin(x * 0.011 + 0.7) * Math.cos(z * 0.009 + 1.9));
    float streak = (float) (0.5 + 0.5 * Math.sin((x - z) * 0.023 + 2.3));
    int c = lerpColor(color(78, 140, 48), color(104, 170, 60), blotch);
    c = lerpColor(c, color(160, 204, 86), streak * 0.35f);

    float path = (1.0f - smooth01(18.0f, 58.0f, Math.abs(x))) * (1.0f - smooth01(600.0f, 900.0f, Math.abs(z)));
    c = lerpColor(c, color(176, 160, 116), path * 0.8f);

    float speck = hash01((int) Math.floor(x / 9.0f), (int) Math.floor(z / 9.0f));
    if (speck > 0.88f) {
      c = lerpColor(c, color(62, 118, 42), 0.3f);
    }
    return c;
  }

  // True when a compass angle points at one of the snowy peaks, so big clouds
  // can stay out of the way and the peaks rise clear into the blue sky.
  private boolean nearSnowPeak(float angle) {
    return snowPeak(angle, -1.85f) > 0.0f || snowPeak(angle, -1.2f) > 0.0f
        || snowPeak(angle, 0.35f) > 0.0f || snowPeak(angle, 2.6f) > 0.0f;
  }

  // One pointed snowy peak centred on a compass angle (radians).
  private float snowPeak(float angle, float centre) {
    float diff = (float) Math.atan2(Math.sin(angle - centre), Math.cos(angle - centre));
    float t = Math.max(0.0f, 1.0f - Math.abs(diff) / 0.15f);
    return 430.0f * (float) Math.pow(t, 1.5);
  }

  // Height of the land around the room (positive = up, negative = valley).
  // Neighbour rooms sit in the North/South corridor (|x| < 510) up to |z| = 1812,
  // so inside the corridor the land stays flat until r > 1900 (|z| > 1830).
  private float landHeight(float x, float z) {
    float r = (float) Math.sqrt(x * x + z * z);
    float corridorSafe = Math.max(smooth01(560.0f, 1200.0f, Math.abs(x)), smooth01(1900.0f, 2000.0f, r));

    float nearZone = smooth01(650.0f, 1100.0f, r);
    float mountainZone = smooth01(1350.0f, 1800.0f, r) * (1.0f - 0.3f * smooth01(1950.0f, 2050.0f, r));
    float rolling = (float) (0.55 + 0.22 * Math.sin(x * 0.0024 + 1.3)
                                  + 0.18 * Math.sin(z * 0.0019 + 0.4)
                                  + 0.12 * Math.sin((x + z) * 0.0041 + 2.1));
    float valleyDrop = 170.0f * nearZone * (1.0f - mountainZone);
    float undulation = 45.0f * rolling * nearZone;

    float angle = (float) Math.atan2(z, x);
    float peaks = (float) (0.55 + 0.25 * Math.sin(angle * 3.0 + 1.0)
                                + 0.20 * Math.sin(angle * 7.0 + 2.0)
                                + 0.12 * Math.sin(angle * 13.0 + 0.5));
    float mountains = (280.0f + 380.0f * peaks) * mountainZone;
    float snow = (snowPeak(angle, -1.85f) + snowPeak(angle, -1.2f) + snowPeak(angle, 0.35f) + snowPeak(angle, 2.6f))
               * smooth01(1750.0f, 1950.0f, r);

    return (undulation - valleyDrop + mountains + snow) * corridorSafe;
  }

  // Land color: meadow near the room, patchwork fields in the valley, dark forest
  // on the mountain sides, grassy shoulders, gray rock, white snow, then a blue
  // haze that grows with distance (aerial perspective).
  private int landColor(float x, float z, float h, float r) {
    int c = groundColor(x, z);

    float valley = smooth01(650.0f, 900.0f, r) * (1.0f - smooth01(1350.0f, 1600.0f, r));
    float pick = hash01((int) Math.floor((x + z * 0.35f) / 130.0f), (int) Math.floor((z - x * 0.35f) / 110.0f));
    int field;
    if (pick < 0.3f) {
      field = color(150, 204, 84);
    } else if (pick < 0.55f) {
      field = color(112, 178, 62);
    } else if (pick < 0.75f) {
      field = color(206, 202, 112);
    } else if (pick < 0.9f) {
      field = color(88, 152, 56);
    } else {
      field = color(58, 114, 46);
    }
    c = lerpColor(c, field, valley * 0.85f);

    // Dark forest: patches on the far valley slopes plus a band on the mountain sides
    float slopes = smooth01(1000.0f, 1250.0f, r) * (1.0f - smooth01(1850.0f, 2000.0f, r));
    boolean forestPatch = hash01((int) Math.floor(x / 160.0f) + 500, (int) Math.floor(z / 160.0f) + 500) > 0.45f;
    float forest = smooth01(60.0f, 200.0f, h) * (1.0f - smooth01(450.0f, 600.0f, h));
    if (forestPatch) {
      forest = Math.max(forest, slopes * 0.85f * (1.0f - smooth01(450.0f, 600.0f, h)));
    }
    int forestC = (hash01((int) (x / 23.0f), (int) (z / 23.0f)) > 0.7f) ? color(58, 116, 58) : color(34, 82, 44);
    c = lerpColor(c, forestC, forest);
    c = lerpColor(c, color(122, 170, 98), smooth01(450.0f, 600.0f, h) * (1.0f - smooth01(620.0f, 720.0f, h)));
    c = lerpColor(c, color(136, 134, 156), smooth01(620.0f, 700.0f, h));
    c = lerpColor(c, color(248, 250, 255), smooth01(720.0f, 770.0f, h));

    float lit = constrain(1.0f + (landHeight(x - 20.0f, z + 20.0f) - landHeight(x + 20.0f, z - 20.0f)) * 0.003f, 0.88f, 1.08f);
    c = color(red(c) * lit, green(c) * lit, blue(c) * lit);

    float haze = (float) Math.pow(smooth01(700.0f, 2050.0f, r), 1.3) * 0.4f;
    return lerpColor(c, color(176, 204, 224), haze);
  }

  // Half of a saturated blue sky dome (radius 2200): half = +1 is the South half
  // (z >= 0), half = -1 the North half.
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
    int haze = color(178, 206, 226);
    int horizon = color(196, 226, 244);
    int middle = color(104, 172, 236);
    int zenith = color(44, 118, 212);
    if (elevation <= 0.0f) {
      return haze;
    } else if (elevation < 0.1f) {
      return lerpColor(haze, horizon, elevation / 0.1f);
    } else if (elevation < 0.55f) {
      return lerpColor(horizon, middle, (elevation - 0.1f) / 0.45f);
    } else {
      return lerpColor(middle, zenith, (elevation - 0.55f) / (HALF_PI - 0.55f));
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

  // Half of the land disc (radius 2050): meadow, valley, mountains, snow.
  // Flat parts sit at y = 130.5 so they hide under a neighbour room's floor.
  private PShape buildDistantLand(int half) {
    int rings = 48;
    int slices = 72;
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
    s.fill(landColor(x, z, h, r));
    s.vertex(x, 130.5f - h, z);
  }

  // ---- Comic-style objects (clouds, trees, rocks, houses) --------------------
  // These shapes store a plain base color plus a NORMAL (the direction each
  // point of the surface faces). The toon shader turns that into a hard
  // light/shadow edge with an ink outline. Without the shader file, Processing's
  // normal lighting still shades them smoothly (graceful fallback).

  // A squashed sphere. Its normals are "bent" toward (bendX, bendY, bendZ) by
  // `bend` (0..1), so many small lumps light up like ONE big round mass, which
  // is how painted anime trees and clouds read.
  private void addToonBlob(PShape s, float cx, float cy, float cz, float rx, float ry, float rz, int baseC,
                           float bendX, float bendY, float bendZ, float bend, boolean flatBottom, int rings, int slices) {
    s.fill(baseC);
    for (int i = 0; i < rings; i++) {
      float u0 = -HALF_PI + PI * i / rings;
      float u1 = -HALF_PI + PI * (i + 1) / rings;
      for (int j = 0; j < slices; j++) {
        float v0 = TWO_PI * j / slices;
        float v1 = TWO_PI * (j + 1) / slices;
        addToonBlobVertex(s, cx, cy, cz, rx, ry, rz, u0, v0, bendX, bendY, bendZ, bend, flatBottom);
        addToonBlobVertex(s, cx, cy, cz, rx, ry, rz, u0, v1, bendX, bendY, bendZ, bend, flatBottom);
        addToonBlobVertex(s, cx, cy, cz, rx, ry, rz, u1, v1, bendX, bendY, bendZ, bend, flatBottom);
        addToonBlobVertex(s, cx, cy, cz, rx, ry, rz, u1, v0, bendX, bendY, bendZ, bend, flatBottom);
      }
    }
  }

  private void addToonBlobVertex(PShape s, float cx, float cy, float cz, float rx, float ry, float rz,
                                 float u, float v, float bendX, float bendY, float bendZ, float bend,
                                 boolean flatBottom) {
    float up = (float) Math.sin(u);
    float ring = (float) Math.cos(u);
    float nx = ring * (float) Math.cos(v);
    float ny = -up;
    float nz = ring * (float) Math.sin(v);
    if (flatBottom && up < -0.3f) {
      up = -0.3f;
      nx = nx * 0.3f;
      ny = 1.0f;
      nz = nz * 0.3f;
    }
    float px = cx + ring * (float) Math.cos(v) * rx;
    float py = cy - up * ry;
    float pz = cz + ring * (float) Math.sin(v) * rz;

    // Bend the normal toward "away from the bend centre"
    float ox = px - bendX;
    float oy = py - bendY;
    float oz = pz - bendZ;
    float oLen = Math.max(0.001f, (float) Math.sqrt(ox * ox + oy * oy + oz * oz));
    nx = nx * (1.0f - bend) + (ox / oLen) * bend;
    ny = ny * (1.0f - bend) + (oy / oLen) * bend;
    nz = nz * (1.0f - bend) + (oz / oLen) * bend;
    float nLen = Math.max(0.001f, (float) Math.sqrt(nx * nx + ny * ny + nz * nz));

    s.normal(nx / nLen, ny / nLen, nz / nLen);
    s.vertex(px, py, pz);
  }

  // Big anime cumulus clouds in one half of the sky. Each cloud = a wide base row,
  // a second tier and a towering top, every puff covered in small "cauliflower"
  // bumps on the side facing the gallery. All puffs stay above y = -258 (higher
  // than any room) and inside the sky dome.
  private PShape buildClouds(int half) {
    PShape s = createShape();
    s.beginShape(QUADS);
    s.noStroke();
    int white = color(250, 250, 255);

    int bigCount = 12;
    for (int c = 0; c < bigCount; c++) {
      float a = TWO_PI * (c + 0.6f * hash01(c, 3)) / bigCount;
      if (inHalf((float) Math.sin(a), half) && !nearSnowPeak(a)) {
        float e = radians(14.5f + 7.0f * hash01(c, 7));
        float d = 1860.0f + 60.0f * hash01(c, 11);
        float size = 120.0f + 60.0f * hash01(c, 13);
        addCumulus(s, a, e, d, size, c, white);
      }
    }

    // Low flat cloud bank resting on the mountains
    for (int k = 0; k < 36; k++) {
      float a = TWO_PI * k / 36 + 0.05f;
      boolean gap = hash01(k, 51) < 0.35f;
      if (!gap && inHalf((float) Math.sin(a), half)) {
        float e = radians(14.0f + 1.5f * hash01(k, 53));
        float d = 1920.0f;
        float r = 95.0f + 40.0f * hash01(k, 57);
        float cx = d * (float) (Math.cos(e) * Math.cos(a));
        float cy = 130.0f - d * (float) Math.sin(e);
        float cz = d * (float) (Math.cos(e) * Math.sin(a));
        addToonBlob(s, cx, cy, cz, r * 1.4f, r * 0.42f, r * 1.4f, white, cx, cy + r, cz, 0.3f, true, 10, 16);
      }
    }

    // Small high clouds
    int smallCount = 10;
    for (int c = 0; c < smallCount; c++) {
      float a = TWO_PI * (c + 0.5f) / smallCount + 0.3f;
      if (inHalf((float) Math.sin(a), half)) {
        float e = radians(32.0f + 14.0f * hash01(c, 41));
        float d = 1700.0f;
        float cx = d * (float) (Math.cos(e) * Math.cos(a));
        float cy = 130.0f - d * (float) Math.sin(e);
        float cz = d * (float) (Math.cos(e) * Math.sin(a));
        for (int p = 0; p < 3; p++) {
          float along = (p - 1) * 55.0f;
          float py = cy - ((p == 1) ? 14.0f : 0.0f);
          addToonBlob(s, cx - (float) Math.sin(a) * along, py, cz + (float) Math.cos(a) * along,
                      60.0f, 28.0f, 45.0f, white, cx, cy + 20.0f, cz, 0.35f, true, 8, 12);
        }
      }
    }
    s.endShape();
    return s;
  }

  private void addCumulus(PShape s, float a, float e, float d, float size, int seed, int white) {
    float cx = d * (float) (Math.cos(e) * Math.cos(a));
    float cy = 130.0f - d * (float) Math.sin(e);
    float cz = d * (float) (Math.cos(e) * Math.sin(a));
    float tx = -(float) Math.sin(a);
    float tz = (float) Math.cos(a);
    float bendY = cy - size * 0.4f;

    int basePuffs = 5 + (int) (3.0f * hash01(seed, 17));
    for (int p = 0; p < basePuffs; p++) {
      float fromMiddle = Math.abs(p - (basePuffs - 1) * 0.5f) / basePuffs;
      float along = (p - (basePuffs - 1) * 0.5f) * size * 0.8f;
      float r = size * (0.75f + 0.3f * hash01(seed * 5 + p, 19)) * (1.0f - 0.35f * fromMiddle);
      addCloudPuff(s, cx + tx * along, cy, cz + tz * along, r, a, seed * 13 + p, cx, bendY, cz, white);
    }
    for (int p = 0; p < 3; p++) {
      float along = (p - 1) * size * 0.75f + (hash01(seed * 7 + p, 23) - 0.5f) * size * 0.4f;
      float r = size * (0.7f + 0.25f * hash01(seed * 11 + p, 29));
      addCloudPuff(s, cx + tx * along, cy - size * 0.75f, cz + tz * along, r, a, seed * 17 + p, cx, bendY, cz, white);
    }
    if (hash01(seed, 31) > 0.35f) {
      float r = size * 0.7f;
      addCloudPuff(s, cx + tx * size * 0.2f, cy - size * 1.45f, cz + tz * size * 0.2f, r, a, seed * 19, cx, bendY, cz, white);
    }
  }

  // One puff plus 4 smaller bumps on its upper side that faces the gallery.
  private void addCloudPuff(PShape s, float px, float py, float pz, float r, float a, int seed,
                            float bendX, float bendY, float bendZ, int white) {
    addToonBlob(s, px, py, pz, r * 1.2f, r * 0.72f, r, white, bendX, bendY, bendZ, 0.35f, true, 12, 16);
    float inX = -(float) Math.cos(a);
    float inZ = -(float) Math.sin(a);
    for (int b = 0; b < 4; b++) {
      float side = (b - 1.5f) * 0.55f + (hash01(seed, b) - 0.5f) * 0.3f;
      float lift = 0.35f + 0.45f * hash01(seed + 3, b);
      float bx = px + (inX * 0.55f - inZ * side) * r;
      float bz = pz + (inZ * 0.55f + inX * side) * r;
      float by = py - lift * r * 0.6f;
      float br = r * (0.38f + 0.14f * hash01(seed + 7, b));
      addToonBlob(s, bx, by, bz, br * 1.1f, br * 0.8f, br, white, bendX, bendY, bendZ, 0.35f, false, 8, 12);
    }
  }

  // Sun: moves from high in the South-West (day) down toward the horizon and
  // turns orange as the sunset amount rises.
  private void drawSun() {
    float a = PI * (0.68f + 0.07f * this.sunsetAmount);
    float e = radians(32.0f - 24.0f * this.sunsetAmount);
    float d = 2050.0f;
    noStroke();
    pushMatrix();
    translate(d * (float) (Math.cos(e) * Math.cos(a)), 130.0f - d * (float) Math.sin(e), d * (float) (Math.cos(e) * Math.sin(a)));
    fill(lerpColor(color(255, 250, 226), color(255, 172, 96), this.sunsetAmount));
    sphere(60);
    fill(lerpColor(color(255, 246, 210), color(255, 150, 90), this.sunsetAmount), 70);
    sphere(105 + 40 * this.sunsetAmount);
    popMatrix();
  }

  private float groundY(float x, float z) {
    return 130.5f - landHeight(x, z);
  }

  // Valley trees in one half: ~200 small round trees plus 2 big framing trees.
  // Everything stands at |x| > 560, outside the corridor where rooms sit.
  private PShape buildTrees(int half) {
    PShape s = createShape();
    s.beginShape(QUADS);
    s.noStroke();
    for (int i = 0; i < 220; i++) {
      float r = 760.0f + 700.0f * hash01(i, 101);
      float a = TWO_PI * hash01(i, 103);
      float x = r * (float) Math.cos(a);
      float z = r * (float) Math.sin(a);
      boolean clearOfCorridor = Math.abs(x) > 640.0f;
      boolean clearOfVillages = dist(x, z, -1080.0f, -1080.0f) > 170.0f && dist(x, z, 1150.0f, -760.0f) > 150.0f
                             && dist(x, z, -1150.0f, 700.0f) > 150.0f && dist(x, z, -900.0f, -760.0f) > 90.0f;
      if (clearOfCorridor && clearOfVillages && inHalf(z, half)) {
        addCartoonTree(s, x, z, 14.0f + 14.0f * hash01(i, 107), i, false);
      }
    }
    if (half > 0) {
      addCartoonTree(s, -660.0f, 430.0f, 62.0f, 501, true);
      addCartoonTree(s, 680.0f, 540.0f, 50.0f, 502, true);
    } else {
      addCartoonTree(s, 700.0f, -260.0f, 58.0f, 503, true);
      addCartoonTree(s, -720.0f, -420.0f, 48.0f, 504, true);
    }
    s.endShape();
    return s;
  }

  // Cartoon tree: tapered trunk + a crown made of a core and many leaf clumps.
  // Clump normals bend toward the crown centre, so the crown gets one big lit
  // side and one big shadow side with bumpy edges, like a painted anime tree.
  private void addCartoonTree(PShape s, float x, float z, float size, int seed, boolean big) {
    float baseY = groundY(x, z) + 4.0f;
    float trunkH = size * 2.0f;
    addToonPrism(s, x, baseY, z, size * 0.2f, size * 0.12f, trunkH, color(104, 88, 72), 6);

    float crownX = x;
    float crownY = baseY - trunkH - size * 0.55f;
    float crownZ = z;
    float spreadXZ = size * 1.15f;
    float spreadY = size * 0.9f;
    int leafA = color(74, 148, 58);
    int leafB = color(104, 172, 66);
    int rings = big ? 9 : 5;
    int slices = big ? 12 : 8;

    addToonBlob(s, crownX, crownY, crownZ, spreadXZ * 0.85f, spreadY * 0.8f, spreadXZ * 0.85f, leafA,
                crownX, crownY, crownZ, 0.7f, false, rings, slices);
    int clumps = big ? 24 : 5;
    for (int k = 0; k < clumps; k++) {
      float u = -0.35f + 1.6f * hash01(seed * 3 + k, 61);
      float v = TWO_PI * hash01(seed * 5 + k, 67);
      float px = crownX + (float) (Math.cos(u) * Math.cos(v)) * spreadXZ * 0.8f;
      float py = crownY - (float) Math.sin(u) * spreadY * 0.8f;
      float pz = crownZ + (float) (Math.cos(u) * Math.sin(v)) * spreadXZ * 0.8f;
      float cr = size * (big ? (0.36f + 0.2f * hash01(seed + k, 71)) : (0.5f + 0.15f * hash01(seed + k, 71)));
      int leaf = lerpColor(leafA, leafB, 0.7f * hash01(seed + k, 73));
      addToonBlob(s, px, py, pz, cr, cr * 0.85f, cr, leaf, crownX, crownY, crownZ, 0.6f, false, rings, slices);
    }
  }

  // Upright prism (trunk / windmill tower) with outward side normals.
  private void addToonPrism(PShape s, float x, float baseY, float z, float bottomR, float topR, float height,
                            int baseC, int sides) {
    float topY = baseY - height;
    s.fill(baseC);
    for (int side = 0; side < sides; side++) {
      float a0 = TWO_PI * side / sides;
      float a1 = TWO_PI * (side + 1) / sides;
      s.normal((float) Math.cos(a0), 0, (float) Math.sin(a0));
      s.vertex(x + (float) Math.cos(a0) * bottomR, baseY, z + (float) Math.sin(a0) * bottomR);
      s.normal((float) Math.cos(a1), 0, (float) Math.sin(a1));
      s.vertex(x + (float) Math.cos(a1) * bottomR, baseY, z + (float) Math.sin(a1) * bottomR);
      s.vertex(x + (float) Math.cos(a1) * topR, topY, z + (float) Math.sin(a1) * topR);
      s.normal((float) Math.cos(a0), 0, (float) Math.sin(a0));
      s.vertex(x + (float) Math.cos(a0) * topR, topY, z + (float) Math.sin(a0) * topR);
    }
  }

  // Villages, a pond and the windmill tower in one half.
  private PShape buildBuildings(int half) {
    PShape s = createShape();
    s.beginShape(QUADS);
    s.noStroke();
    if (half > 0) {
      addVillage(s, -1150.0f, 700.0f, 6, 61);
    } else {
      addVillage(s, -1080.0f, -1080.0f, 8, 71);
      addVillage(s, 1150.0f, -760.0f, 5, 81);
      addPond(s, -900.0f, -760.0f, 70.0f, 45.0f);
      addWindmillTower(s, -860.0f, -1330.0f);
    }
    s.endShape();
    return s;
  }

  private void addVillage(PShape s, float vx, float vz, int houses, int seed) {
    for (int i = 0; i < houses; i++) {
      float ang = TWO_PI * hash01(seed, i);
      float dd = 30.0f + 120.0f * hash01(seed + i, 3);
      float hx = vx + (float) Math.cos(ang) * dd;
      float hz = vz + (float) Math.sin(ang) * dd;
      float w = 34.0f + 18.0f * hash01(seed + i, 5);
      float depth = 26.0f + 12.0f * hash01(seed + i, 7);
      float wallH = 22.0f + 12.0f * hash01(seed + i, 9);
      float rot = HALF_PI * Math.round(2.0f * hash01(seed + i, 11)) + 0.2f * hash01(seed + i, 13);
      addHouse(s, hx, hz, w, depth, wallH, rot);
    }
  }

  // House: cream walls + orange-red gable roof. Corners are rotated by hand
  // with cos/sin (local x along the ridge, local z across it).
  private void addHouse(PShape s, float x, float z, float w, float depth, float wallH, float rot) {
    float baseY = groundY(x, z) + 8.0f;
    float eaveY = baseY - 8.0f - wallH;
    float ridgeY = eaveY - depth * 0.6f;
    float c = (float) Math.cos(rot);
    float sn = (float) Math.sin(rot);
    float hw = w * 0.5f;
    float hd = depth * 0.5f;

    int wall = color(238, 226, 200);
    addWall(s, x, z, c, sn, hw, -hd, hw, hd, baseY, eaveY, 1.0f, 0.0f, wall);
    addWall(s, x, z, c, sn, -hw, hd, -hw, -hd, baseY, eaveY, -1.0f, 0.0f, wall);
    addWall(s, x, z, c, sn, hw, hd, -hw, hd, baseY, eaveY, 0.0f, 1.0f, wall);
    addWall(s, x, z, c, sn, -hw, -hd, hw, -hd, baseY, eaveY, 0.0f, -1.0f, wall);
    addGable(s, x, z, c, sn, hw, hd, eaveY, ridgeY, wall);
    addGable(s, x, z, c, sn, -hw, hd, eaveY, ridgeY, wall);

    // Two roof slopes, overhanging a little
    s.fill(color(214, 96, 60));
    float ox = hw + 4.0f;
    for (int side = -1; side <= 1; side += 2) {
      float slopeZ = side * (hd + 4.0f);
      float nLocalZ = side * 0.6f;
      s.normal(-sn * nLocalZ, -0.8f, c * nLocalZ);
      s.vertex(x + c * -ox - sn * slopeZ, eaveY + 2.0f, z + sn * -ox + c * slopeZ);
      s.vertex(x + c * ox - sn * slopeZ, eaveY + 2.0f, z + sn * ox + c * slopeZ);
      s.vertex(x + c * ox, ridgeY, z + sn * ox);
      s.vertex(x + c * -ox, ridgeY, z + sn * -ox);
    }
  }

  private void addWall(PShape s, float x, float z, float c, float sn,
                       float lx0, float lz0, float lx1, float lz1, float baseY, float topY,
                       float nxLocal, float nzLocal, int wall) {
    s.fill(wall);
    s.normal(c * nxLocal - sn * nzLocal, 0, sn * nxLocal + c * nzLocal);
    s.vertex(x + c * lx0 - sn * lz0, baseY, z + sn * lx0 + c * lz0);
    s.vertex(x + c * lx1 - sn * lz1, baseY, z + sn * lx1 + c * lz1);
    s.vertex(x + c * lx1 - sn * lz1, topY, z + sn * lx1 + c * lz1);
    s.vertex(x + c * lx0 - sn * lz0, topY, z + sn * lx0 + c * lz0);
  }

  // Triangular gable at one end of the ridge (local x = gx), drawn as a quad
  // whose last two corners meet at the ridge point.
  private void addGable(PShape s, float x, float z, float c, float sn, float gx, float hd,
                        float eaveY, float ridgeY, int wall) {
    float sideSign = (gx > 0) ? 1.0f : -1.0f;
    s.fill(wall);
    s.normal(c * sideSign, 0, sn * sideSign);
    s.vertex(x + c * gx - sn * -hd, eaveY, z + sn * gx + c * -hd);
    s.vertex(x + c * gx - sn * hd, eaveY, z + sn * gx + c * hd);
    s.vertex(x + c * gx, ridgeY, z + sn * gx);
    s.vertex(x + c * gx, ridgeY, z + sn * gx);
  }

  private void addPond(PShape s, float px, float pz, float rx, float rz) {
    float y = groundY(px, pz) - 1.0f;
    int steps = 24;
    s.fill(color(112, 168, 214));
    for (int i = 0; i < steps; i++) {
      float a0 = TWO_PI * i / steps;
      float a1 = TWO_PI * (i + 1) / steps;
      s.normal(0, -1, 0);
      s.vertex(px, y, pz);
      s.vertex(px, y, pz);
      s.vertex(px + rx * (float) Math.cos(a1), y, pz + rz * (float) Math.sin(a1));
      s.vertex(px + rx * (float) Math.cos(a0), y, pz + rz * (float) Math.sin(a0));
    }
  }

  private void addWindmillTower(PShape s, float x, float z) {
    float baseY = groundY(x, z) + 6.0f;
    addToonPrism(s, x, baseY, z, 16.0f, 9.0f, 92.0f, color(240, 236, 226), 8);
    float capY = baseY - 96.0f;
    addToonBlob(s, x, capY, z, 13.0f, 10.0f, 13.0f, color(130, 86, 62), x, capY, z, 0.0f, false, 6, 10);
  }

  // Windmill sails: 4 slowly turning blades facing the room, redrawn each frame.
  private void drawWindmillSails() {
    float x = -860.0f;
    float z = -1330.0f;
    float hubY = groundY(x, z) + 6.0f - 92.0f;
    noStroke();
    pushMatrix();
    translate(x, hubY, z);
    rotateY((float) Math.atan2(-x, -z));
    translate(0, 0, 16.0f);
    rotateZ(frameCount * 0.01f);
    for (int b = 0; b < 4; b++) {
      rotateZ(HALF_PI);
      fill(120, 90, 66);
      pushMatrix();
      translate(0, -32.0f, 0);
      box(3, 64, 2);
      popMatrix();
      fill(246, 242, 232);
      pushMatrix();
      translate(6.0f, -38.0f, 0);
      box(10, 46, 1);
      popMatrix();
    }
    popMatrix();
  }

  // Rounded gray boulders in the meadow (edge band and beside the path).
  private PShape buildMeadowProps() {
    PShape s = createShape();
    s.beginShape(QUADS);
    s.noStroke();
    addRock(s, -472.0f, 126.0f, -270.0f, 26.0f, 18.0f, 22.0f);
    addRock(s, 476.0f, 126.0f, 270.0f, 22.0f, 15.0f, 26.0f);
    addRock(s, -458.0f, 127.0f, 470.0f, 18.0f, 12.0f, 16.0f);
    addRock(s, 150.0f, 127.0f, -566.0f, 20.0f, 13.0f, 16.0f);
    addRock(s, 60.0f, 128.5f, -180.0f, 12.0f, 7.0f, 10.0f);
    addRock(s, -64.0f, 128.5f, 200.0f, 10.0f, 6.0f, 12.0f);
    s.endShape();
    return s;
  }

  private void addRock(PShape s, float x, float y, float z, float rx, float ry, float rz) {
    addToonBlob(s, x, y, z, rx, ry, rz, color(158, 158, 166), x, y + ry, z, 0.3f, true, 8, 12);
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

  // Which wind band a tuft belongs to: diagonal stripes 160 units wide, numbered
  // 0, 1, 2, 3, 0, 1, ... Each band sways a quarter-swing later than the one
  // before it, so gusts look like waves rolling across the meadow.
  private int windBand(float x, float z) {
    int stripe = (int) Math.floor((x + z + 1200.0f) / 160.0f);
    return stripe % 4;
  }

  // Soft, dense grass: tufts of 3 long thin blades on a jittered 10-unit grid,
  // with small wildflowers scattered through it. Only tufts in the given wind
  // band are added to this shape.
  private PShape buildGrassField(int band) {
    PShape s = createShape();
    s.beginShape(QUADS);
    s.noStroke();

    int cols = 100;
    int rows = 120;
    for (int gx = 0; gx < cols; gx++) {
      for (int gz = 0; gz < rows; gz++) {
        float x = constrain(-495.0f + gx * 10.0f + (hash01(gx, gz) - 0.5f) * 9.0f, -498.0f, 498.0f);
        float z = constrain(-595.0f + gz * 10.0f + (hash01(gz + 71, gx + 13) - 0.5f) * 9.0f, -598.0f, 598.0f);

        boolean onPath = Math.abs(x) < 38.0f;
        boolean onPedestal = dist(x, z, -200.0f, 340.0f) < 46.0f || dist(x, z, 200.0f, 340.0f) < 46.0f;
        boolean onDoorSill = Math.abs(x) < 100.0f && Math.abs(z) > 560.0f;

        if (windBand(x, z) == band && !onPath && !onPedestal && !onDoorSill) {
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

    float dryPatch = 0.6f * smooth01(0.65f, 0.95f, (float) (0.5 + 0.5 * Math.sin(x * 0.013 + z * 0.007 + 1.1)));
    if (tall) {
      dryPatch = Math.max(dryPatch, 0.4f);
    }

    float tallest = 0.0f;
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
      tallest = Math.max(tallest, height);
      float width = 1.1f + 0.8f * h2;
      float faceAngle = TWO_PI * h3;
      float leanAngle = TWO_PI * h2 + 0.8f;
      float lean = height * (0.2f + 0.3f * h1);

      int baseC = color(62, 122, 40);
      int midC = lerpColor(color(118, 186, 62), color(170, 176, 86), dryPatch * h3);
      int tipC = lerpColor(color(190, 226, 110), color(228, 222, 150), dryPatch * (0.4f + 0.6f * h2));

      float bx = x + (h1 - 0.5f) * 5.0f;
      float bz = z + (h3 - 0.5f) * 5.0f;
      addBlade(s, bx, bz, height, width, faceAngle,
               lean * (float) Math.cos(leanAngle), lean * (float) Math.sin(leanAngle),
               baseC, midC, tipC);
    }

    // About 1 tuft in 20 carries a tiny white, yellow or pink wildflower.
    float flowerPick = hash01(gx * 37 + 3, gz * 41 + 5);
    if (flowerPick < 0.05f && !tall) {
      int petal;
      float kind = hash01(gx * 43, gz * 47);
      if (kind < 0.65f) {
        petal = color(252, 252, 246);
      } else if (kind < 0.95f) {
        petal = color(250, 226, 110);
      } else {
        petal = color(240, 190, 210);
      }
      addFlower(s, x, 129.5f - tallest * 0.8f, z, 1.5f, petal);
    }
  }

  // Wildflower: two small crossed diamonds (visible from every direction).
  private void addFlower(PShape s, float x, float y, float z, float r, int petal) {
    s.fill(petal);
    s.vertex(x, y - r, z);
    s.vertex(x + r, y, z);
    s.vertex(x, y + r, z);
    s.vertex(x - r, y, z);
    s.vertex(x, y - r, z);
    s.vertex(x, y, z + r);
    s.vertex(x, y + r, z);
    s.vertex(x, y, z - r);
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

  // Wind: lean one band of grass sideways a little, more at the tips than at
  // the roots (a shear anchored at the ground). Band k swings a quarter-cycle
  // after band k - 1, so the gust travels across the field.
  private void drawGrassInWind(PShape grass, int band) {
    float sway = 0.08f * (float) Math.sin(frameCount * 0.04 - band * HALF_PI);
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

  // ---- Time of day ----------------------------------------------------------
  // Pressing [L] cycles the GalleryLight presets (teacher code). We read the
  // current preset and slide the whole landscape toward its time of day:
  // CUSTOM / NATURAL_DAYLIGHT = day, WARM_MUSEUM = golden hour,
  // DRAMATIC_CHIAROSCURO = sunset, SOFT_CONSERVATION = late dusk.
  private void updateTimeOfDay() {
    String preset = (this.roomLight != null) ? this.roomLight.getPresetStyle() : "CUSTOM";
    float target;
    if ("DRAMATIC_CHIAROSCURO".equals(preset)) {
      target = 1.0f;
    } else if ("SOFT_CONSERVATION".equals(preset)) {
      target = 0.8f;
    } else if ("WARM_MUSEUM".equals(preset)) {
      target = 0.45f;
    } else {
      target = 0.0f;
    }
    // Ease toward the target a little every frame (a ~2 second fade)
    this.sunsetAmount = this.sunsetAmount + (target - this.sunsetAmount) * 0.03f;
  }

  // Is our room the visitor's room, or a neighbour drawn beyond a doorway?
  // modelX/modelZ give (0, 0) for the visitor's room, z = -1208 for the
  // neighbour beyond its North doorway, z = +1208 beyond its South doorway.
  private boolean wantNorthHalf() {
    float offsetX = modelX(0, 0, 0);
    float offsetZ = modelZ(0, 0, 0);
    return Math.abs(offsetX) < 1.0f && offsetZ < 1.0f;
  }

  private boolean wantSouthHalf() {
    float offsetX = modelX(0, 0, 0);
    float offsetZ = modelZ(0, 0, 0);
    return Math.abs(offsetX) < 1.0f && offsetZ > -1.0f;
  }

  // Comic-style scenery through the toon shader (lights must be on so Processing
  // hands the shader the surface normals).
  private void drawSceneryComic(GalleryEngine engine) {
    boolean north = this.showDistantLandscape && wantNorthHalf();
    boolean south = this.showDistantLandscape && wantSouthHalf();
    float t = this.sunsetAmount;

    shader(this.toonShader);
    float sx = lerp(-0.46f, -0.70f, t);
    float sy = lerp(-0.53f, -0.14f, t);
    float sz = lerp(0.71f, 0.70f, t);
    float sLen = (float) Math.sqrt(sx * sx + sy * sy + sz * sz);
    this.toonShader.set("uSun", sx / sLen, sy / sLen, sz / sLen);
    this.toonShader.set("uSunset", t);
    this.toonShader.set("uLightTint", lerp(1.12f, 1.25f, t), lerp(1.10f, 0.92f, t), lerp(1.0f, 0.66f, t));
    this.toonShader.set("uShadowTint", lerp(0.66f, 0.66f, t), lerp(0.70f, 0.54f, t), lerp(0.88f, 0.80f, t));

    // Sky: day colors from the shape, sunset gradient from the shader
    this.toonShader.set("uMode", 2);
    if (north) {
      shape(this.skyNorth);
    }
    if (south) {
      shape(this.skySouth);
    }

    // Painted surfaces: keep their vertex colors (only the sunset tint applies)
    this.toonShader.set("uMode", 0);
    if (north) {
      shape(this.landNorth);
    }
    if (south) {
      shape(this.landSouth);
    }
    shape(this.meadowGround);
    drawGrassInWind(this.grassBand0, 0);
    drawGrassInWind(this.grassBand1, 1);
    drawGrassInWind(this.grassBand2, 2);
    drawGrassInWind(this.grassBand3, 3);

    // Comic objects: hard light/shadow edge + ink outline
    this.toonShader.set("uMode", 1);
    // Clouds: lit mostly from above (white tops, lavender bellies), faint outline
    this.toonShader.set("uUpWeight", 0.8f);
    this.toonShader.set("uLitBias", -0.3f);
    this.toonShader.set("uInk", 0.8f, 0.8f, 0.95f);
    this.toonShader.set("uInkWidth", 0.08f);
    if (north) {
      shape(this.cloudsNorth);
    }
    if (south) {
      shape(this.cloudsSouth);
    }

    // Trees: lit by the sun's direction, darker green outline
    this.toonShader.set("uUpWeight", 0.25f);
    this.toonShader.set("uLitBias", 0.0f);
    this.toonShader.set("uInk", 0.35f, 0.42f, 0.38f);
    this.toonShader.set("uInkWidth", 0.2f);
    if (north) {
      shape(this.treesNorth);
    }
    if (south) {
      shape(this.treesSouth);
    }

    this.toonShader.set("uUpWeight", 0.1f);
    this.toonShader.set("uInkWidth", 0.0f);
    if (north) {
      shape(this.buildingsNorth);
    }
    if (south) {
      shape(this.buildingsSouth);
    }
    shape(this.meadowProps);
    resetShader();

    // Sun (unlit, drawn after the sky so its glow blends with the sky)
    noLights();
    if (south) {
      drawSun();
    }
    this.roomLight.display(engine);
    if (north) {
      drawWindmillSails();
    }
  }

  // Fallback without the shader file: painted parts and clouds unlit (plain
  // white), trees/houses/rocks shaded by Processing's normal lights.
  // No sunset colors, but nothing breaks.
  private void drawSceneryPlain(GalleryEngine engine) {
    boolean north = this.showDistantLandscape && wantNorthHalf();
    boolean south = this.showDistantLandscape && wantSouthHalf();
    noLights();
    if (north) {
      shape(this.skyNorth);
      shape(this.landNorth);
      shape(this.cloudsNorth);
    }
    if (south) {
      shape(this.skySouth);
      shape(this.landSouth);
      shape(this.cloudsSouth);
      drawSun();
    }
    shape(this.meadowGround);
    drawGrassInWind(this.grassBand0, 0);
    drawGrassInWind(this.grassBand1, 1);
    drawGrassInWind(this.grassBand2, 2);
    drawGrassInWind(this.grassBand3, 3);

    this.roomLight.display(engine);
    if (north) {
      shape(this.treesNorth);
      shape(this.buildingsNorth);
      drawWindmillSails();
    }
    if (south) {
      shape(this.treesSouth);
      shape(this.buildingsSouth);
    }
    shape(this.meadowProps);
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
