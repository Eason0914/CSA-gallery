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
  // cy:  northLeftPainting (North-West), westPainting (West, north), westSouthPainting (West, south)
  // qxy: eastPainting (East)
  private Painting westPainting;
  private Painting eastPainting;
  private Painting northLeftPainting;
  private Painting westSouthPainting;

  // 2 Individual Floor Statues placed at (x, z) coordinates
  private Statue westFloorStatue;   // cy's 3D work
  private Statue eastFloorStatue;   // qxy's 3D work

  // 1 GalleryLight Object Reference encapsulating the room's lighting condition
  private GalleryLight roomLight;

  // L1 custom decor: open-air meadow scenery, built ONCE in the constructor
  // and only re-drawn each frame (fast enough for the 10-room merge).
  private PShape skyNorth;
  private PShape skySouth;
  private PShape landNorth;
  private PShape landSouth;
  private PShape farRangeNorth;
  private PShape farRangeSouth;
  private PShape midRangeNorth;
  private PShape midRangeSouth;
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
  private PShader paintShader;
  private PShader clumpShader;
  private boolean shaderReady;
  private PImage clumpTexture;   // painted grass-clump picture (comic mode only)
  private float sunsetAmount;   // 0 = midday, 1 = full sunset

  // === STUDENT TODO 2 (AP CSA Unit 3: Constructor & Overloading) ===
  // Overloaded 1-parameter constructor (required by teacher integration) chains via this(...)
  public Room2_StudentTemplate(GalleryEngine engine) {
    this(engine, 0.95f);
  }

  // Full 2-parameter constructor: custom sunlight intensity (0.20f to 1.40f)
  public Room2_StudentTemplate(GalleryEngine engine, float sunIntensity) {
    this.roomTitle = "Sala II: Team new Gallery() - Curatorial Preview";
    this.curatorNames = "Curated by: cy & qxy (AP 2D Art), Eason (AP CSA)";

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

    // TODO 2A: 4 Painting objects, laid out from the art team's top-view sketch
    // (2026-12-03). cy: North-West screen + two West screens; qxy: East screen.
    // Frames match the placeholder pixel ratios in data/new_gallery/ (4:5 and 3:2).
    this.northLeftPainting = new Painting(
      engine,
      "cy 2D #1 (North-West)",
      "cy (AP 2D Art)",
      "2026, Placeholder (4:5)",
      "new_gallery/placeholder_cy_1.jpg",
      "NORTH",
      -295.0f, -20.0f, -592.0f,
      160.0f, 200.0f,
      false,
      "FORM & CONTENT: Placeholder 4:5 portrait for cy's first 2D work, on the North-West folding screen at (-295, -20, -592), beside the North stone gate.",
      "CONTEXT: The path loops around the two sculptures and leaves through the North gate, so this is the last 2D work visitors pass before exiting."
    );

    this.westPainting = new Painting(
      engine,
      "cy 2D #2 (West, north)",
      "cy (AP 2D Art)",
      "2026, Placeholder (3:2)",
      "new_gallery/placeholder_cy_2.jpg",
      "WEST",
      -492.0f, -15.0f, -210.0f,
      270.0f, 180.0f,
      false,
      "FORM & CONTENT: Placeholder 3:2 canvas for cy's second 2D work on the northern West screen at (-492, -15, -210), facing the stone ring path.",
      "CONTEXT: The two West screens stand 500 units apart so their viewing zones never overlap; each card appears only in front of its own work."
    );

    this.westSouthPainting = new Painting(
      engine,
      "cy 2D #3 (West, south)",
      "cy (AP 2D Art)",
      "2026, Placeholder (3:2)",
      "new_gallery/placeholder_cy_3.jpg",
      "WEST",
      -492.0f, -15.0f, 290.0f,
      270.0f, 180.0f,
      false,
      "FORM & CONTENT: Placeholder 3:2 canvas for cy's third 2D work on the southern West screen at (-492, -15, +290), the first work seen after entering.",
      "CONTEXT: cy's three 2D works line the North-West corner and the West side; cy's sculpture stands just inside the ring path nearby."
    );

    this.eastPainting = new Painting(
      engine,
      "qxy 2D #1 (East)",
      "qxy (AP 2D Art)",
      "2026, Placeholder (3:2)",
      "new_gallery/placeholder_qxy_1.jpg",
      "EAST",
      492.0f, -15.0f, 0.0f,
      270.0f, 180.0f,
      false,
      "FORM & CONTENT: Placeholder 3:2 canvas for qxy's 2D work on the East folding screen at (+492, -15, 0), across the ring from qxy's sculpture.",
      "CONTEXT: cy and qxy share this room: cy takes the West side, qxy the East side, and their two sculptures meet in the middle of the stone ring."
    );

    // TODO 2B: 2 Floor Statues side by side inside the stone ring path, at
    // x = -200 (cy) and x = +200 (qxy), z = 0. They are 400 apart (> 195 + 195,
    // so their cards never overlap) and leave the centre X in [-100, +100] free.
    // Uses Full 11-parameter Statue constructor (cube BLOCK pedestal like Lacey's sketch & 20 deg/s):
    this.westFloorStatue = new Statue(
      engine,
      "cy 3D Work",
      "cy (AP 2D Art)",
      "2026, Built-in Marble Placeholder",
      "MEDICI_BUST",
      -200.0f, 0.0f,
      "BLOCK",
      20.0f,
      "FORM & CONTENT: Placeholder for cy's sculpture on a cube BLOCK pedestal at (-200, 0), the West half of the pair in the centre of the stone ring.",
      "CONTEXT: Placeholder until cy's handmade sculpture is scanned in Meshy. Visitors circle it on the ring path that links the South and North gates."
    );

    // Uses Overloaded 9-parameter Statue constructor (chains via this(...) -> BLOCK & 30 deg/s):
    this.eastFloorStatue = new Statue(
      engine,
      "qxy 3D Work",
      "qxy (AP 2D Art)",
      "2026, Built-in Porphyry Placeholder",
      "PORPHYRY_URN",
      200.0f, 0.0f,
      "FORM & CONTENT: Placeholder for qxy's sculpture on a default BLOCK pedestal at (+200, 0), the East half of the pair in the centre of the stone ring.",
      "CONTEXT: Built with the overloaded 9-argument Statue constructor (default pedestal and rotation), shown next to cy's work for a shared dialogue."
    );

    // TODO 2C (L1 decor): build the open-air scenery once.
    this.skyNorth = buildSkyDome(-1);
    this.skySouth = buildSkyDome(1);
    this.landNorth = buildDistantLand(-1);
    this.landSouth = buildDistantLand(1);
    PImage farRange = paintMountainRange(true);
    PImage midRange = paintMountainRange(false);
    this.farRangeNorth = buildRangeBand(-1, farRange, 2150.0f, -1350.0f, 400.0f);
    this.farRangeSouth = buildRangeBand(1, farRange, 2150.0f, -1350.0f, 400.0f);
    this.midRangeNorth = buildRangeBand(-1, midRange, 1900.0f, -430.0f, 400.0f);
    this.midRangeSouth = buildRangeBand(1, midRange, 1900.0f, -430.0f, 400.0f);
    PImage cloudAtlas = buildCloudAtlas();
    this.cloudsNorth = buildCloudCards(-1, cloudAtlas);
    this.cloudsSouth = buildCloudCards(1, cloudAtlas);
    this.treesNorth = buildTrees(-1);
    this.treesSouth = buildTrees(1);
    this.buildingsNorth = buildBuildings(-1);
    this.buildingsSouth = buildBuildings(1);

    // Comic shader: only used if both files are really there (otherwise the
    // room falls back to plain lighting instead of crashing the merged museum)
    File toonFrag = new File(engine.app.dataPath("new_gallery/toon_frag.glsl"));
    File toonVert = new File(engine.app.dataPath("new_gallery/toon_vert.glsl"));
    File paintFrag = new File(engine.app.dataPath("new_gallery/paint_frag.glsl"));
    File paintVert = new File(engine.app.dataPath("new_gallery/paint_vert.glsl"));
    File clumpVert = new File(engine.app.dataPath("new_gallery/clump_vert.glsl"));
    this.shaderReady = toonFrag.exists() && toonVert.exists() && paintFrag.exists() && paintVert.exists()
                    && clumpVert.exists();
    if (this.shaderReady) {
      this.toonShader = loadShader("new_gallery/toon_frag.glsl", "new_gallery/toon_vert.glsl");
      this.paintShader = loadShader("new_gallery/paint_frag.glsl", "new_gallery/paint_vert.glsl");
      this.clumpShader = loadShader("new_gallery/paint_frag.glsl", "new_gallery/clump_vert.glsl");
    }
    this.sunsetAmount = 0.0f;
    this.meadowGround = buildMeadowGround(paintMeadowGround());
    this.meadowProps = buildMeadowProps();
    if (this.shaderReady) {
      // Short, soft, painted grass clumps (art team reference picture)
      this.clumpTexture = paintGrassClumps();
      this.grassBand0 = buildClumpField(0);
      this.grassBand1 = buildClumpField(1);
      this.grassBand2 = buildClumpField(2);
      this.grassBand3 = buildClumpField(3);
    } else {
      // Fallback without shader files: separate grass blades (no cut-out needed)
      this.grassBand0 = buildGrassField(0);
      this.grassBand1 = buildGrassField(1);
      this.grassBand2 = buildGrassField(2);
      this.grassBand3 = buildGrassField(3);
    }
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

    // TODO 3A (AP CSA Unit 2: for-loop): 28 stepping stones around the oval
    // ring path that circles the two sculptures (one stone every 360/28 degrees)
    for (int i = 0; i < 28; i++) {
      float angle = TWO_PI * i / 28;
      drawSteppingStone(ringStoneX(i), ringStoneZ(i), angle + HALF_PI, i);
    }

    // TODO 3B (AP CSA Unit 2: for-loop): 4 stones from the South gate up to the
    // ring, and 4 from the ring up to the North gate (entry and exit of the path)
    for (int k = 0; k < 4; k++) {
      drawSteppingStone(0.0f, 405.0f + 45.0f * k, 0.0f, 40 + k);
      drawSteppingStone(0.0f, -405.0f - 45.0f * k, 0.0f, 50 + k);
    }

    // TODO 3C (AP CSA Unit 2: for-loop): a row of ruined pillar stumps in the
    // empty North-East corner ("nature swallowing what humans built")
    for (int xPos = 180; xPos <= 420; xPos += 80) {
      drawRuinedStump(xPos, -572.0f, xPos);
    }

    // Folding screens behind the 4 paintings (V-shaped, from Lacey's sketch)
    // (y, frame width, frame height must match each Painting's constructor values)
    drawFoldingScreen(this.northLeftPainting, -20.0f, 160.0f, 200.0f, 0.0f, -1);
    drawFoldingScreen(this.westPainting, -15.0f, 270.0f, 180.0f, HALF_PI, 1);
    drawFoldingScreen(this.westSouthPainting, -15.0f, 270.0f, 180.0f, HALF_PI, -1);
    drawFoldingScreen(this.eastPainting, -15.0f, 270.0f, 180.0f, -HALF_PI, -1);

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
    if (this.westSouthPainting != null) {
      this.westSouthPainting.display(engine);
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
    } else if (this.westSouthPainting != null && this.westSouthPainting.isVisitorNear(visitorX, visitorZ)) {
      return this.westSouthPainting;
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
  // Trees, rocks and houses are drawn through a small toon shader
  // (data/new_gallery/toon_*.glsl): hard light/shadow edges + ink outlines.
  // Clouds and the two mountain ranges are painted textures generated at start-up
  // (data/new_gallery/paint_*.glsl recolors them for sunset).
  // ==========================================================================

  private boolean inHalf(float z, int half) {
    if (half > 0) {
      return z >= 0.0f;
    } else {
      return z < 0.0f;
    }
  }

  // ---- Stone ring path (from the art team's top-view sketch) -----------------
  // An oval ring (radius 320 east-west, 360 north-south) around the two
  // sculptures, joined to the South gate (entrance) and the North gate (exit).
  // Grass grows on the path too, just shorter, with stones laid along it.

  private float ringStoneX(int i) {
    return 320.0f * (float) Math.cos(TWO_PI * i / 28);
  }

  private float ringStoneZ(int i) {
    return 360.0f * (float) Math.sin(TWO_PI * i / 28);
  }

  // Distance (roughly, in units) from (x, z) to the middle of the path.
  private float pathDistance(float x, float z) {
    float oval = (float) Math.sqrt((x / 320.0f) * (x / 320.0f) + (z / 360.0f) * (z / 360.0f));
    float toRing = Math.abs(oval - 1.0f) * 340.0f;
    float toGateLink = (Math.abs(z) > 300.0f) ? Math.abs(x) : 9999.0f;
    return Math.min(toRing, toGateLink);
  }

  // Is (x, z) under one of the stepping stones? (no grass grows there)
  private boolean onSteppingStone(float x, float z) {
    float angle = (float) Math.atan2(z / 360.0f, x / 320.0f);
    int i = Math.round(angle / (TWO_PI / 28));
    boolean onRingStone = dist(x, z, ringStoneX(i), ringStoneZ(i)) < 21.0f;
    float side = (z > 0) ? 1.0f : -1.0f;
    int k = constrain(Math.round((Math.abs(z) - 405.0f) / 45.0f), 0, 3);
    boolean onGateStone = dist(x, z, 0.0f, side * (405.0f + 45.0f * k)) < 21.0f;
    return onRingStone || onGateStone;
  }

  // Is (x, z) in front of one of the 4 painting screens? (short grass, flat ground)
  private boolean nearScreenSlot(float x, float z) {
    boolean westScreens = x < -380.0f && (Math.abs(z + 210.0f) < 200.0f || Math.abs(z - 290.0f) < 200.0f);
    boolean eastScreen = x > 380.0f && Math.abs(z) < 200.0f;
    boolean northWestScreen = z < -470.0f && Math.abs(x + 295.0f) < 200.0f;
    return westScreens || eastScreen || northWestScreen;
  }

  // ---- One shared meadow color field -----------------------------------------
  // Ground, grass and the nearby land all take their color from here, so every
  // grass tuft grows out of ground of the same hue (no visible two-layer look).
  // Big soft patches of muted, painted greens (art team reference photos):
  // deep olive, olive green, sunny yellow-olive, dry straw. Kept low in
  // saturation so the meadow reads as painted grass, not bright lawn green.
  private int meadowColor(float x, float z) {
    float big = brushNoise(x / 160.0f + 3.0f, z / 160.0f + 3.0f, 91);
    float sunny = valueNoise(x / 60.0f + 5.0f, z / 60.0f + 5.0f, 92);
    int c = lerpColor(color(76, 102, 40), color(110, 134, 52), big);
    c = lerpColor(c, color(150, 152, 74), smooth01(0.55f, 0.85f, sunny) * 0.6f);
    return lerpColor(c, color(164, 150, 92), meadowDry(x, z) * 0.6f);
  }

  // 0..1: how dry / straw-colored the meadow is around (x, z).
  private float meadowDry(float x, float z) {
    return smooth01(0.62f, 0.85f, valueNoise(x / 110.0f + 7.0f, z / 110.0f + 7.0f, 93));
  }

  private int scaleColor(int c, float f) {
    return color(red(c) * f, green(c) * f, blue(c) * f);
  }

  // Ground = meadow color a bit darker (it sits in the grass's shade).
  private int groundColor(float x, float z) {
    return scaleColor(meadowColor(x, z), 0.82f);
  }

  // Gentle mounds in the meadow (units UP from the floor). Flat on the path,
  // at the doorways, under pedestals and screens, and toward the room edge,
  // so nothing sinks or floats and the far land meets the meadow cleanly.
  private float meadowBump(float x, float z) {
    float mound = valueNoise(x / 70.0f + 11.0f, z / 70.0f + 11.0f, 94) * 0.7f
                + valueNoise(x / 28.0f + 13.0f, z / 28.0f + 13.0f, 95) * 0.3f;
    float edgeFade = (1.0f - smooth01(430.0f, 490.0f, Math.abs(x))) * (1.0f - smooth01(530.0f, 590.0f, Math.abs(z)));
    float pathFlat = smooth01(25.0f, 60.0f, pathDistance(x, z));
    float pedestalFlat = smooth01(55.0f, 90.0f, Math.min(dist(x, z, -200.0f, 0.0f), dist(x, z, 200.0f, 0.0f)));
    float screenFlat = nearScreenSlot(x, z) ? 0.0f : 1.0f;
    return 9.0f * mound * edgeFade * pathFlat * pedestalFlat * screenFlat;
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
  // The real mountains are the painted ranges further out; this is the valley
  // and its foothills.
  // Neighbour rooms sit in the North/South corridor (|x| < 510) up to |z| = 1812,
  // so inside the corridor the land stays flat until r > 1900 (|z| > 1830).
  private float landHeight(float x, float z) {
    float r = (float) Math.sqrt(x * x + z * z);
    float corridorSafe = Math.max(smooth01(560.0f, 1200.0f, Math.abs(x)), smooth01(1900.0f, 2000.0f, r));

    float nearZone = smooth01(650.0f, 1100.0f, r);
    float footZone = smooth01(1250.0f, 1750.0f, r);
    float rolling = (float) (0.55 + 0.22 * Math.sin(x * 0.0024 + 1.3)
                                  + 0.18 * Math.sin(z * 0.0019 + 0.4)
                                  + 0.12 * Math.sin((x + z) * 0.0041 + 2.1));
    float valleyDrop = 170.0f * nearZone * (1.0f - footZone);
    float undulation = 45.0f * rolling * nearZone;

    // Gentle foothills that lead up to the painted mountain ranges
    float angle = (float) Math.atan2(z, x);
    float foothills = (90.0f + 70.0f * (float) Math.sin(angle * 5.0 + 0.7)) * footZone;

    return (undulation - valleyDrop + foothills) * corridorSafe;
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
      field = color(140, 178, 80);
    } else if (pick < 0.55f) {
      field = color(108, 150, 60);
    } else if (pick < 0.75f) {
      field = color(192, 184, 108);
    } else if (pick < 0.9f) {
      field = color(86, 130, 54);
    } else {
      field = color(60, 104, 46);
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
    float radius = 2300.0f;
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

  // ---- Painted mountain ranges ----------------------------------------------
  // Like the layered background boards of an anime film, two painted panoramas
  // circle the gallery: a far range of sharp snowy peaks (r = 2150, 3 ridge
  // layers) and a near range of forested green mountains (r = 1900, 2 layers).
  // Both are painted pixel by pixel at start-up into a 4096-pixel-wide texture
  // covering 360 degrees; nearer layers are clearer, farther ones hazier.
  // Both stay beyond r = 1900, past the far wall of any neighbour room.

  // Seamless noise around the circle: sample 2D noise on a circle of radius k,
  // so angle 0 and angle 2*PI give the same value (no seam in the panorama).
  private float ringNoise(float angle, float k, int seed) {
    return valueNoise((float) Math.cos(angle) * k + 50.0f, (float) Math.sin(angle) * k + 50.0f, seed);
  }

  // Ridge altitude (units above the meadow floor) of one layer of a range.
  // Far range: layer 0 = tallest back ridge with the snowy peaks, 1 and 2 = lower
  // ridges in front. Near (forest) range: layer 0 = back hills, 1 = front hills.
  private float rangeHeight(float angle, boolean far, int layer) {
    if (far) {
      if (layer == 0) {
        float ridge = 400.0f + 220.0f * ringNoise(angle, 1.0f, 51) + 110.0f * ringNoise(angle, 2.6f, 52)
                    + 45.0f * ringNoise(angle, 7.0f, 53);
        float peaks = snowPeak(angle, -1.85f) + snowPeak(angle, -1.2f) + snowPeak(angle, 0.35f) + snowPeak(angle, 2.6f);
        return ridge + peaks * (1.05f + 0.2f * ringNoise(angle, 16.0f, 54));
      } else if (layer == 1) {
        return 300.0f + 180.0f * ringNoise(angle, 1.3f, 55) + 90.0f * ringNoise(angle, 3.1f, 56)
             + 35.0f * ringNoise(angle, 8.0f, 57);
      } else {
        return 170.0f + 150.0f * ringNoise(angle, 1.6f, 58) + 70.0f * ringNoise(angle, 3.7f, 59)
             + 30.0f * ringNoise(angle, 9.0f, 60);
      }
    } else {
      if (layer == 0) {
        return 260.0f + 150.0f * ringNoise(angle, 1.2f, 61) + 70.0f * ringNoise(angle, 3.0f, 62)
             + 25.0f * ringNoise(angle, 8.0f, 63);
      } else {
        return 150.0f + 120.0f * ringNoise(angle, 1.5f, 64) + 60.0f * ringNoise(angle, 3.5f, 65)
             + 20.0f * ringNoise(angle, 9.0f, 66);
      }
    }
  }

  // Ridge slope (height change per unit of distance along the ring), measured
  // over a window of +/- delta radians: a wide window follows the big mountain
  // mass, a narrow one follows small ridges near the top.
  private float rangeSlope(float angle, boolean far, int layer, float delta, float radius) {
    return (rangeHeight(angle + delta, far, layer) - rangeHeight(angle - delta, far, layer)) / (2.0f * delta * radius);
  }

  // Paint a whole range, back layer first; each nearer layer paints over it.
  private PImage paintMountainRange(boolean far) {
    int w = 4096;
    int h = far ? 416 : 256;
    float topY = far ? -1350.0f : -430.0f;
    float bottomY = 400.0f;
    float radius = far ? 2150.0f : 1900.0f;
    float unitsPerPx = (bottomY - topY) / h;
    float sunAx = (float) Math.cos(PI * 0.68f);
    float sunAz = (float) Math.sin(PI * 0.68f);
    int haze = far ? color(176, 204, 226) : color(162, 198, 210);
    int layers = far ? 3 : 2;

    PImage img = createImage(w, h, ARGB);
    for (int y = 0; y < h; y++) {
      for (int x = 0; x < w; x++) {
        img.set(x, y, color(red(haze), green(haze), blue(haze), 0));
      }
    }

    for (int layer = 0; layer < layers; layer++) {
      float layerHaze;
      if (far) {
        layerHaze = 0.46f - 0.1f * layer;
      } else {
        layerHaze = 0.2f - 0.1f * layer;
      }
      for (int x = 0; x < w; x++) {
        float a = TWO_PI * x / w;
        float ridge = rangeHeight(a, far, layer);
        float slopeTop = rangeSlope(a, far, layer, 0.004f, radius);
        float slopeMid = rangeSlope(a, far, layer, 0.02f, radius);
        float slopeLow = rangeSlope(a, far, layer, 0.06f, radius);
        float radialDotSun = (float) Math.cos(a) * sunAx + (float) Math.sin(a) * sunAz;
        float tangentDotSun = -(float) Math.sin(a) * sunAx + (float) Math.cos(a) * sunAz;

        for (int y = 0; y < h; y++) {
          float alt = 130.0f - (topY + (y + 0.5f) * unitsPerPx);
          float treeBumps = far ? 0.0f : (valueNoise(x / 1.6f, layer * 7.0f, 70 + layer) - 0.5f) * 9.0f;
          float edgeWobble = (valueNoise(x / 3.0f, y / 3.0f, 11 + layer) - 0.5f) * 4.0f;
          float below = ridge + treeBumps - alt;
          float cover = smooth01(-unitsPerPx * 0.7f, unitsPerPx * 0.7f, below + edgeWobble);
          if (cover > 0.0f) {
            // Ridges near the top, whole mountain masses lower down
            float slope;
            if (below < 60.0f) {
              slope = lerp(slopeTop, slopeMid, below / 60.0f);
            } else {
              slope = lerp(slopeMid, slopeLow, constrain((below - 60.0f) / 300.0f, 0.0f, 1.0f));
            }
            float facing = -0.5f * radialDotSun - 1.6f * slope * tangentDotSun;
            float brush = (valueNoise(x / 10.0f, below / 26.0f, 21 + layer) * 0.65f
                         + valueNoise(x / 4.0f, below / 9.0f, 31 + layer) * 0.35f) - 0.5f;
            float v = facing + brush * 0.3f + ((below < 10.0f) ? 0.08f : 0.0f);
            float lit = 0.7f * smooth01(-0.05f, 0.05f, v) + 0.3f * smooth01(-0.45f, 0.45f, v);

            int c;
            if (far) {
              float snowLine = 640.0f + (ringNoise(a, 9.0f, 41) - 0.5f) * 160.0f;
              float rockLine = 450.0f + (ringNoise(a, 5.0f, 42) - 0.5f) * 120.0f;
              if (alt > snowLine) {
                c = lerpColor(color(170, 182, 224), color(252, 252, 255), lit);
                float crack = valueNoise(x / 2.2f, below / 40.0f, 43);
                if (crack > 0.78f) {
                  c = lerpColor(c, color(120, 120, 156), 0.6f);
                }
              } else if (alt > rockLine) {
                c = lerpColor(color(102, 104, 142), color(176, 170, 184), lit);
              } else {
                c = lerpColor(color(54, 92, 94), color(104, 150, 100), lit);
              }
            } else {
              c = lerpColor(color(50, 98, 82), color(112, 166, 84), lit);
              if (valueNoise(x / 2.2f, y / 2.2f, 44 + layer) > 0.72f) {
                c = lerpColor(c, color(34, 74, 62), 0.25f);
              }
            }
            float fog = layerHaze + (far ? 0.32f : 0.3f) * (1.0f - smooth01(0.0f, far ? 500.0f : 300.0f, alt));
            c = lerpColor(c, haze, constrain(fog, 0.0f, 0.85f));

            // Blend over whatever farther layer is already painted here
            int under = img.get(x, y);
            float underAlpha = alpha(under) / 255.0f;
            int mixed = (underAlpha > 0.0f) ? lerpColor(under, c, cover) : c;
            float outAlpha = Math.max(underAlpha, cover);
            img.set(x, y, color(red(mixed), green(mixed), blue(mixed), outAlpha * 255.0f));
          }
        }
      }
    }
    return img;
  }

  // Half of a painted range as a ring of flat panels (u = angle / 2*PI).
  private PShape buildRangeBand(int half, PImage tex, float radius, float topY, float bottomY) {
    PShape s = createShape();
    s.beginShape(QUADS);
    s.texture(tex);
    s.noStroke();
    int segments = 96;
    float start = (half > 0) ? 0.0f : PI;
    for (int j = 0; j < segments; j++) {
      float a0 = start + PI * j / segments;
      float a1 = start + PI * (j + 1) / segments;
      float u0 = a0 / TWO_PI;
      float u1 = a1 / TWO_PI;
      float x0 = radius * (float) Math.cos(a0);
      float z0 = radius * (float) Math.sin(a0);
      float x1 = radius * (float) Math.cos(a1);
      float z1 = radius * (float) Math.sin(a1);
      s.vertex(x0, topY, z0, u0, 0.0f);
      s.vertex(x1, topY, z1, u1, 0.0f);
      s.vertex(x1, bottomY, z1, u1, 1.0f);
      s.vertex(x0, bottomY, z0, u0, 1.0f);
    }
    s.endShape();
    return s;
  }

  // Draw far range then near range, unlit, through the paint shader.
  private void drawMountainRanges(boolean north, boolean south, boolean useShader) {
    noLights();
    if (useShader) {
      shader(this.paintShader);
      this.paintShader.set("uMode", 0);
      this.paintShader.set("uSunset", this.sunsetAmount);
    }
    if (north) {
      shape(this.farRangeNorth);
      shape(this.midRangeNorth);
    }
    if (south) {
      shape(this.farRangeSouth);
      shape(this.midRangeSouth);
    }
    if (useShader) {
      resetShader();
    }
  }

  // ---- Painted clouds --------------------------------------------------------
  // Anime background clouds are PAINTINGS, not 3D balls. So at start-up we paint
  // 8 cloud pictures into one 1024 x 1024 texture ("atlas", 2 columns x 4 rows
  // of 512 x 256 cells) and show them on big flat cards that face the gallery.
  // Clouds are ~1900 units away, so walking around never reveals that they are
  // flat. Steps for each cloud picture:
  //   1. stamp soft round "puffs" into a density image (they melt into one shape)
  //   2. alpha = density above a threshold, with noise so the edge looks brushed
  //   3. light = brighter where there is empty sky above, darker toward the flat
  //      bottom, softly blended from lavender shadow to white.
  // Cells: 0-3 towering cumulus, 4-5 wide cumulus, 6 low cloud bank, 7 small cloud.

  // Smooth value noise in [0, 1] (bilinear blend of hashed grid corners).
  private float valueNoise(float x, float y, int seed) {
    int xi = (int) Math.floor(x);
    int yi = (int) Math.floor(y);
    float fx = x - xi;
    float fy = y - yi;
    float ux = fx * fx * (3.0f - 2.0f * fx);
    float uy = fy * fy * (3.0f - 2.0f * fy);
    float a = hash01(xi + seed * 131, yi + seed * 17);
    float b = hash01(xi + 1 + seed * 131, yi + seed * 17);
    float c = hash01(xi + seed * 131, yi + 1 + seed * 17);
    float d = hash01(xi + 1 + seed * 131, yi + 1 + seed * 17);
    return lerp(lerp(a, b, ux), lerp(c, d, ux), uy);
  }

  // Layered noise (4 octaves): big wobbles plus fine brush grain.
  private float brushNoise(float x, float y, int seed) {
    float sum = 0.0f;
    float amp = 0.5f;
    float freq = 1.0f;
    for (int o = 0; o < 4; o++) {
      sum += amp * valueNoise(x * freq, y * freq, seed + o * 7);
      amp *= 0.5f;
      freq *= 2.0f;
    }
    return sum / 0.9375f;
  }

  // Add one soft puff into the density image (gray value 0..255 in red).
  private void stampPuff(PImage dens, float cx, float cy, float r, float strength) {
    int x0 = Math.max(0, (int) Math.floor(cx - r * 1.6f));
    int x1 = Math.min(dens.width - 1, (int) Math.ceil(cx + r * 1.6f));
    int y0 = Math.max(0, (int) Math.floor(cy - r * 1.6f));
    int y1 = Math.min(dens.height - 1, (int) Math.ceil(cy + r * 1.6f));
    for (int y = y0; y <= y1; y++) {
      for (int x = x0; x <= x1; x++) {
        float dx = (x - cx) / r;
        float dy = (y - cy) / (r * 0.9f);
        float d2 = dx * dx + dy * dy;
        if (d2 < 2.56f) {
          float add = strength * (float) Math.exp(-d2 * 0.6f);
          float now = Math.min(255.0f, red(dens.get(x, y)) + add);
          dens.set(x, y, color(now));
        }
      }
    }
  }

  // A puff plus 2 small bumps on its upper rim ("cauliflower" outline).
  private void stampPuffWithBumps(PImage dens, float cx, float cy, float r, int seed) {
    stampPuff(dens, cx, cy, r, 110.0f);
    for (int b = 0; b < 2; b++) {
      float ang = radians(35.0f + 110.0f * hash01(seed, b));
      float br = r * (0.32f + 0.13f * hash01(seed + 5, b));
      stampPuff(dens, cx + r * 0.85f * (float) Math.cos(ang), cy - r * 0.85f * (float) Math.sin(ang), br, 95.0f);
    }
  }

  // Lay out the puffs of cloud picture k inside its atlas cell.
  private void stampCloudShape(PImage dens, int k) {
    float ox = (k % 2) * 512.0f;
    float oy = (k / 2) * 256.0f;
    if (k < 4) {
      int base = 5 + (int) (2.0f * hash01(k, 201));
      for (int i = 0; i < base; i++) {
        float fromMiddle = Math.abs(i - (base - 1) * 0.5f) / base;
        float x = 95.0f + i * 322.0f / (base - 1) + (hash01(k, i + 210) - 0.5f) * 20.0f;
        float r = (38.0f + 14.0f * hash01(k, i + 220)) * (1.0f - 0.3f * fromMiddle);
        stampPuffWithBumps(dens, ox + x, oy + 172.0f, r, k * 50 + i);
      }
      for (int i = 0; i < 3; i++) {
        float x = 170.0f + i * 85.0f + (hash01(k, i + 230) - 0.5f) * 24.0f;
        float r = 40.0f + 12.0f * hash01(k, i + 240);
        stampPuffWithBumps(dens, ox + x, oy + 128.0f, r, k * 50 + 20 + i);
      }
      if (k % 2 == 0) {
        stampPuffWithBumps(dens, ox + 230.0f, oy + 90.0f, 44.0f, k * 50 + 30);
        stampPuffWithBumps(dens, ox + 292.0f, oy + 94.0f, 40.0f, k * 50 + 31);
      } else {
        stampPuffWithBumps(dens, ox + 262.0f, oy + 92.0f, 46.0f, k * 50 + 32);
      }
    } else if (k < 6) {
      for (int i = 0; i < 7; i++) {
        float x = 70.0f + i * 62.0f + (hash01(k, i + 250) - 0.5f) * 16.0f;
        float r = 32.0f + 10.0f * hash01(k, i + 260);
        stampPuffWithBumps(dens, ox + x, oy + 175.0f, r, k * 50 + i);
      }
      for (int i = 0; i < 4; i++) {
        float x = 130.0f + i * 84.0f + (hash01(k, i + 270) - 0.5f) * 20.0f;
        float r = 34.0f + 10.0f * hash01(k, i + 280);
        stampPuffWithBumps(dens, ox + x, oy + 140.0f, r, k * 50 + 20 + i);
      }
    } else if (k == 6) {
      for (int i = 0; i < 10; i++) {
        float x = 45.0f + i * 47.0f + (hash01(k, i + 290) - 0.5f) * 12.0f;
        float r = 22.0f + 8.0f * hash01(k, i + 300);
        stampPuff(dens, ox + x, oy + 172.0f, r, 120.0f);
        stampPuff(dens, ox + x + 18.0f, oy + 160.0f - 10.0f * hash01(k, i + 310), r * 0.6f, 95.0f);
      }
    } else {
      for (int i = 0; i < 4; i++) {
        float x = 175.0f + i * 54.0f;
        stampPuffWithBumps(dens, ox + x, oy + 160.0f, 28.0f + 6.0f * hash01(k, i + 320), k * 50 + i);
      }
      stampPuffWithBumps(dens, ox + 255.0f, oy + 134.0f, 30.0f, k * 50 + 10);
    }
  }

  // Bottom line and vertical middle of each picture (used for flat bottoms
  // and the top-lit / bottom-shaded gradient).
  private float cloudBottom(int k) {
    if (k < 4) {
      return 205.0f;
    } else if (k < 6) {
      return 200.0f;
    } else if (k == 6) {
      return 190.0f;
    } else {
      return 185.0f;
    }
  }

  private float cloudMiddle(int k) {
    if (k < 4) {
      return 140.0f;
    } else if (k < 6) {
      return 160.0f;
    } else if (k == 6) {
      return 172.0f;
    } else {
      return 155.0f;
    }
  }

  private PImage buildCloudAtlas() {
    int size = 1024;
    PImage dens = createImage(size, size, RGB);
    for (int k = 0; k < 8; k++) {
      stampCloudShape(dens, k);
    }

    PImage atlas = createImage(size, size, ARGB);
    int shadow = color(176, 180, 222);
    int lit = color(255, 255, 253);
    float threshold = 0.235f;
    for (int y = 0; y < size; y++) {
      int k0 = (y / 256) * 2;
      float ly = y % 256;
      for (int x = 0; x < size; x++) {
        int k = k0 + x / 512;
        float density = red(dens.get(x, y)) / 255.0f;
        float bottom = cloudBottom(k);
        density = density * (1.0f - smooth01(bottom - 14.0f, bottom + 2.0f, ly));

        if (density < threshold - 0.12f) {
          atlas.set(x, y, color(176, 180, 222, 0));
        } else {
          // Brushed edge: wobbly outline + horizontal dry-brush streaks + grain
          float wobble = brushNoise(x / 14.0f, y / 14.0f, 1) - 0.5f;
          float streak = valueNoise(x / 38.0f, y / 5.0f, 2) - 0.5f;
          float grain = valueNoise(x / 3.5f, y / 3.5f, 3) - 0.5f;
          float alpha = smooth01(threshold - 0.035f, threshold + 0.035f,
                                 density + wobble * 0.12f + streak * 0.06f + grain * 0.03f);

          // Soft lighting: empty sky above -> lit, density below -> shaded
          float above = red(dens.get(x, Math.max(0, y - 10))) / 255.0f;
          float below = red(dens.get(x, Math.min(size - 1, y + 10))) / 255.0f;
          float light = 0.5f + (below - above) * 1.15f
                      + (cloudMiddle(k) - ly) / 256.0f * 0.9f
                      - smooth01(bottom - 40.0f, bottom, ly) * 0.35f
                      + (brushNoise(x / 22.0f, y / 22.0f, 4) - 0.5f) * 0.35f;
          int c = lerpColor(shadow, lit, smooth01(0.3f, 0.7f, light));
          atlas.set(x, y, color(red(c), green(c), blue(c), alpha * 255.0f));
        }
      }
    }
    return atlas;
  }

  // Cloud cards in one half of the sky, drawn far-to-near: low bank, big
  // cumulus (kept off the snowy peaks), small high clouds. Every card stays
  // above y = -258 (higher than any room) and inside the sky dome.
  private PShape buildCloudCards(int half, PImage atlas) {
    PShape s = createShape();
    s.beginShape(QUADS);
    s.texture(atlas);
    s.noStroke();

    for (int i = 0; i < 10; i++) {
      float a = TWO_PI * i / 10 + 0.2f;
      boolean gap = hash01(i, 401) < 0.3f;
      if (!gap && inHalf((float) Math.sin(a), half)) {
        addCloudCard(s, a, radians(13.6f), 2040.0f, 800.0f, 6, i);
      }
    }
    for (int i = 0; i < 12; i++) {
      float a = TWO_PI * (i + 0.6f * hash01(i, 403)) / 12;
      if (inHalf((float) Math.sin(a), half) && !nearSnowPeak(a)) {
        int k = (int) (6.0f * hash01(i, 405));
        float w = 760.0f + 240.0f * hash01(i, 407);
        addCloudCard(s, a, radians(13.5f + 3.5f * hash01(i, 409)), 1800.0f, w, k, i + 20);
      }
    }
    for (int i = 0; i < 8; i++) {
      float a = TWO_PI * (i + 0.5f) / 8 + 0.35f;
      if (inHalf((float) Math.sin(a), half)) {
        float w = 300.0f + 80.0f * hash01(i, 411);
        addCloudCard(s, a, radians(26.0f + 14.0f * hash01(i, 413)), 1650.0f, w, 7, i + 40);
      }
    }
    s.endShape();
    return s;
  }

  // One card: bottom edge at elevation e, distance d, width w (height w / 2),
  // facing the gallery centre. Some cards are mirrored for variety.
  private void addCloudCard(PShape s, float a, float e, float d, float w, int k, int seed) {
    float horizontal = d * (float) Math.cos(e);
    float cx = horizontal * (float) Math.cos(a);
    float cz = horizontal * (float) Math.sin(a);
    float bottomY = 130.0f - d * (float) Math.sin(e);
    float topY = bottomY - w * 0.5f;
    float tx = -(float) Math.sin(a) * w * 0.5f;
    float tz = (float) Math.cos(a) * w * 0.5f;

    float u0 = (k % 2) * 0.5f + 0.002f;
    float u1 = u0 + 0.496f;
    float v0 = (k / 2) * 0.25f + 0.002f;
    float v1 = v0 + 0.246f;
    if (hash01(seed, 415) < 0.5f) {
      float swap = u0;
      u0 = u1;
      u1 = swap;
    }
    s.vertex(cx - tx, topY, cz - tz, u0, v0);
    s.vertex(cx + tx, topY, cz + tz, u1, v0);
    s.vertex(cx + tx, bottomY, cz + tz, u1, v1);
    s.vertex(cx - tx, bottomY, cz - tz, u0, v1);
  }

  // Draw the cloud cards unlit. Depth writing is paused so the soft transparent
  // edges blend over each other instead of cutting holes; depth TESTING stays
  // on, so mountains and trees in front still hide them.
  private void drawCloudCards(boolean north, boolean south, boolean useShader) {
    noLights();
    if (useShader) {
      shader(this.paintShader);
      this.paintShader.set("uMode", 1);
      this.paintShader.set("uSunset", this.sunsetAmount);
    }
    hint(DISABLE_DEPTH_MASK);
    if (north) {
      shape(this.cloudsNorth);
    }
    if (south) {
      shape(this.cloudsSouth);
    }
    hint(ENABLE_DEPTH_MASK);
    if (useShader) {
      resetShader();
    }
  }

  // Sun: moves from high in the South-West (day) down toward the horizon and
  // turns orange as the sunset amount rises.
  private void drawSun() {
    float a = PI * (0.68f + 0.07f * this.sunsetAmount);
    float e = radians(32.0f - 24.0f * this.sunsetAmount);
    float d = 2050.0f;
    noStroke();
    // Drawn right after the sky with depth testing off: it never writes depth,
    // so the mountains and clouds drawn later always cover it.
    hint(DISABLE_DEPTH_TEST);
    pushMatrix();
    translate(d * (float) (Math.cos(e) * Math.cos(a)), 130.0f - d * (float) Math.sin(e), d * (float) (Math.cos(e) * Math.sin(a)));
    fill(lerpColor(color(255, 250, 226), color(255, 172, 96), this.sunsetAmount));
    sphere(60);
    fill(lerpColor(color(255, 246, 210), color(255, 150, 90), this.sunsetAmount), 70);
    sphere(105 + 40 * this.sunsetAmount);
    popMatrix();
    hint(ENABLE_DEPTH_TEST);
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
    addRock(s, -466.0f, 126.0f, 40.0f, 24.0f, 16.0f, 22.0f);
    addRock(s, 476.0f, 126.0f, 270.0f, 22.0f, 15.0f, 26.0f);
    addRock(s, 470.0f, 126.0f, -420.0f, 26.0f, 18.0f, 22.0f);
    addRock(s, 120.0f, 127.0f, -566.0f, 18.0f, 12.0f, 16.0f);
    addRock(s, -256.0f, 128.0f, -288.0f, 12.0f, 7.0f, 10.0f);
    addRock(s, 314.0f, 128.0f, 204.0f, 10.0f, 6.0f, 12.0f);
    s.endShape();
    return s;
  }

  private void addRock(PShape s, float x, float y, float z, float rx, float ry, float rz) {
    addToonBlob(s, x, y, z, rx, ry, rz, color(158, 158, 166), x, y + ry, z, 0.3f, true, 8, 12);
  }

  // Meadow ground inside our footprint: a mesh that follows the gentle mounds,
  // covered with a painted ground texture (meadow color + diagonal brush
  // strokes + dark grass-shadow dabs). Flat parts sit at y = 129.5, 0.5 above
  // the standard floor plane.
  private PShape buildMeadowGround(PImage tex) {
    float step = 10.0f;
    PShape s = createShape();
    s.beginShape(QUADS);
    s.texture(tex);
    s.noStroke();
    for (float x = -500.0f; x < 500.0f; x += step) {
      for (float z = -600.0f; z < 600.0f; z += step) {
        addGroundVertex(s, x, z);
        addGroundVertex(s, x + step, z);
        addGroundVertex(s, x + step, z + step);
        addGroundVertex(s, x, z + step);
      }
    }
    s.endShape();
    return s;
  }

  private void addGroundVertex(PShape s, float x, float z) {
    s.vertex(x, 129.5f - meadowBump(x, z), z, (x + 500.0f) / 1000.0f, (z + 600.0f) / 1200.0f);
  }

  // 800 x 960 pixels for the 1000 x 1200 floor (about 1.25 units per pixel).
  private PImage paintMeadowGround() {
    int w = 800;
    int h = 960;
    PImage img = createImage(w, h, RGB);
    for (int py = 0; py < h; py++) {
      for (int px = 0; px < w; px++) {
        float x = -500.0f + (px + 0.5f) * 1000.0f / w;
        float z = -600.0f + (py + 0.5f) * 1200.0f / h;
        int c = groundColor(x, z);
        // Long diagonal brush strokes
        float along = (x * 0.8f + z * 0.6f) / 14.0f;
        float across = (-x * 0.6f + z * 0.8f) / 3.5f;
        float stroke = valueNoise(along, across, 96);
        float f = 0.92f + 0.16f * stroke;
        // Small dark dabs, like the shadows of grass tufts
        if (valueNoise(x / 7.0f, z / 7.0f, 97) > 0.7f) {
          f = f * 0.9f;
        }
        img.set(px, py, scaleColor(c, f));
      }
    }
    return img;
  }

  // Draw the painted ground unlit (paint shader warms it at sunset).
  private void drawMeadowGround(boolean useShader) {
    noLights();
    if (useShader) {
      shader(this.paintShader);
      this.paintShader.set("uMode", 0);
      this.paintShader.set("uSunset", this.sunsetAmount);
    }
    shape(this.meadowGround);
    if (useShader) {
      resetShader();
    }
  }

  // ---- Painted grass clumps (comic mode) -------------------------------------
  // Art team reference: short, low-saturation grass growing in soft clumps
  // that press together, painted with blunt brush strokes. Each clump is a
  // small picture (a solid body with a fringe of broad strokes on top) on one
  // card that always faces the visitor (see data/new_gallery/clump_vert.glsl).

  // Paint the clump picture once: 512 x 128, two different clumps side by side.
  // Gray values only (dark at the root, light at the top); each card tints it
  // with the meadow color of the spot where it grows.
  private PImage paintGrassClumps() {
    PImage img = createImage(512, 128, ARGB);
    for (int c = 0; c < 2; c++) {
      float cx = 128.0f + 256.0f * c;
      // Solid lower body: a low dome so no ground shows through the middle
      for (int px = (int) cx - 118; px <= (int) cx + 118; px++) {
        float d = (px - cx) / 118.0f;
        float body = 58.0f * (float) Math.sqrt(Math.max(0.0f, 1.0f - d * d));
        for (int py = 127; py > 127 - body; py--) {
          float t = (127 - py) / 128.0f;
          float grain = 0.04f * (valueNoise(px / 5.0f, py / 2.0f, 140 + c) - 0.5f);
          img.set(px, py, grayPixel(0.64f + 0.3f * t + grain));
        }
      }
      // Broad brush strokes, each a blunt round-ended band leaning outward a little
      for (int k = 0; k < 46; k++) {
        float h1 = hash01(k * 3 + c * 500, 11);
        float h2 = hash01(k * 5 + c * 500, 23);
        float h3 = hash01(k * 7 + c * 500, 37);
        float d = (h1 - 0.5f) * 1.9f;
        float dome = (float) Math.pow(Math.max(0.0f, 1.0f - d * d), 0.6);
        float baseX = cx + d * 112.0f;
        float tall = dome * (44.0f + 80.0f * h2 * h2);
        float tipX = baseX + d * 42.0f + (h3 - 0.5f) * 24.0f;
        float tipY = 126.0f - tall;
        float radius = 8.0f + 7.0f * h3;
        float tone = 0.9f + 0.16f * hash01(k * 13 + c * 500, 41);
        paintStroke(img, baseX, 126.0f, tipX, tipY, radius, tone);
      }
    }
    return img;
  }

  private int grayPixel(float v) {
    float g = constrain(v, 0.0f, 1.0f) * 255.0f;
    return color(g, g, g, 255);
  }

  // One blunt stroke from (x0, y0) up to (x1, y1): every pixel closer than
  // the radius to the line is painted (that also rounds the tip). The stroke
  // narrows a little toward the top and gets lighter, like sunlit grass tips.
  private void paintStroke(PImage img, float x0, float y0, float x1, float y1, float radius, float tone) {
    int left = (int) Math.floor(Math.min(x0, x1) - radius - 1.0f);
    int right = (int) Math.ceil(Math.max(x0, x1) + radius + 1.0f);
    int top = (int) Math.floor(y1 - radius - 1.0f);
    int bottom = (int) Math.ceil(y0);
    float dx = x1 - x0;
    float dy = y1 - y0;
    float len2 = Math.max(0.001f, dx * dx + dy * dy);
    for (int py = Math.max(0, top); py <= Math.min(127, bottom); py++) {
      for (int px = Math.max(0, left); px <= Math.min(511, right); px++) {
        float t = constrain(((px - x0) * dx + (py - y0) * dy) / len2, 0.0f, 1.0f);
        float ex = px - (x0 + dx * t);
        float ey = py - (y0 + dy * t);
        float r = radius * (1.0f - 0.3f * t);
        if (ex * ex + ey * ey < r * r) {
          img.set(px, py, grayPixel(tone * (0.68f + 0.32f * t)));
        }
      }
    }
  }

  // Lay clumps on a jittered 12-unit grid. Only clumps in the given wind band
  // go into this shape (the 4 bands sway one after another, as before).
  private PShape buildClumpField(int band) {
    PShape s = createShape();
    s.beginShape(QUADS);
    s.texture(this.clumpTexture);
    s.noStroke();
    for (int gx = 0; gx < 84; gx++) {
      for (int gz = 0; gz < 100; gz++) {
        float x = constrain(-495.0f + gx * 12.0f + (hash01(gx + 301, gz + 7) - 0.5f) * 11.0f, -498.0f, 498.0f);
        float z = constrain(-595.0f + gz * 12.0f + (hash01(gz + 409, gx + 3) - 0.5f) * 11.0f, -598.0f, 598.0f);
        boolean onPedestal = dist(x, z, -200.0f, 0.0f) < 56.0f || dist(x, z, 200.0f, 0.0f) < 56.0f;
        boolean onDoorSill = Math.abs(x) < 100.0f && Math.abs(z) > 560.0f;
        if (windBand(x, z) == band && !onPedestal && !onDoorSill && !nearStone(x, z)) {
          addClump(s, x, z, gx, gz);
        }
      }
    }
    s.endShape();
    return s;
  }

  // Keep clumps off the stepping stones (checks the centre and 4 points around it).
  private boolean nearStone(float x, float z) {
    return onSteppingStone(x, z) || onSteppingStone(x + 7.0f, z) || onSteppingStone(x - 7.0f, z)
        || onSteppingStone(x, z + 7.0f) || onSteppingStone(x, z - 7.0f);
  }

  private void addClump(PShape s, float x, float z, int gx, int gz) {
    boolean nearScreen = nearScreenSlot(x, z);
    boolean edgeBand = Math.abs(x) > 445.0f || Math.abs(z) > 545.0f;
    boolean tall = edgeBand && !nearScreen && Math.abs(x) >= 140.0f;
    float onPath = 1.0f - smooth01(18.0f, 40.0f, pathDistance(x, z));
    float growth = valueNoise(x / 45.0f + 17.0f, z / 45.0f + 17.0f, 98);
    float h1 = hash01(gx * 13 + 5, gz * 17 + 3);
    float h2 = hash01(gz * 11 + 9, gx * 19 + 7);

    float height;
    float width;
    if (tall) {
      height = 22.0f + 12.0f * h1;
      width = 30.0f + 10.0f * h2;
    } else if (nearScreen) {
      height = 5.0f + 2.0f * h1;
      width = 16.0f + 6.0f * h2;
    } else {
      // Low clumps; a bit shorter and narrower on the stone path
      // Sizes vary a lot (h1 * h1: mostly small, some big soft clumps)
      float size = 0.75f + 0.7f * h1 * h1;
      height = 9.0f * size * (0.75f + 0.5f * growth) * (1.0f - 0.35f * onPath);
      width = (24.0f + 8.0f * h2) * size * (1.0f - 0.45f * onPath);
    }

    // Colors: meadow color of this spot, shaded in soft ~25-unit patches
    int ground = meadowColor(x, z);
    float dry = meadowDry(x, z);
    float patch = valueNoise(x / 24.0f + 23.0f, z / 24.0f + 23.0f, 100);
    float shade = 0.86f + 0.24f * patch + 0.08f * (h1 - 0.5f);
    int rootC = scaleColor(ground, 0.8f * shade);
    int topC = lerpColor(scaleColor(ground, 1.12f * shade), color(204, 190, 116), 0.12f + 0.3f * dry);

    float baseY = 131.0f - meadowBump(x, z);
    boolean second = hash01(gx * 31 + 2, gz * 37 + 4) > 0.5f;
    boolean flip = hash01(gx + 101, gz + 53) > 0.5f;
    addClumpCard(s, x, baseY, z, width, height, second, flip, rootC, topC);
  }

  // One clump card. All 4 corners sit at the root point (x, baseY, z); the
  // normal slot holds each corner's offset (sideways, up), which the clump
  // shader uses to turn the card toward the visitor. u picks the left or right
  // clump of the picture (flipped half of the time); v = 1 at the root, 0 at the top.
  private void addClumpCard(PShape s, float x, float baseY, float z, float width, float height,
                            boolean second, boolean flip, int rootC, int topC) {
    float half = width * 0.5f;
    float up = height * 128.0f / 124.0f;
    float uLeft = second ? 0.5f : 0.0f;
    float uRight = uLeft + 0.5f;
    if (flip) {
      float tmp = uLeft;
      uLeft = uRight;
      uRight = tmp;
    }
    s.tint(rootC);
    s.normal(-half, 0.0f, 0.0f);
    s.vertex(x, baseY, z, uLeft, 1.0f);
    s.normal(half, 0.0f, 0.0f);
    s.vertex(x, baseY, z, uRight, 1.0f);
    s.tint(topC);
    s.normal(half, up, 0.0f);
    s.vertex(x, baseY, z, uRight, 0.0f);
    s.normal(-half, up, 0.0f);
    s.vertex(x, baseY, z, uLeft, 0.0f);
  }

  // Draw the clumps through the clump shader: cards turn to face the visitor,
  // clear pixels of the picture are thrown away (cut-out), the rest is
  // gray x card color. (Processing wants lights on for a shader that reads
  // normals, so this runs after the room light; the colors ignore lighting.)
  private void drawClumpGrass() {
    shader(this.clumpShader);
    this.clumpShader.set("uMode", 2);
    this.clumpShader.set("uSunset", this.sunsetAmount);
    drawGrassInWind(this.grassBand0, 0);
    drawGrassInWind(this.grassBand1, 1);
    drawGrassInWind(this.grassBand2, 2);
    drawGrassInWind(this.grassBand3, 3);
    resetShader();
  }

  // Which wind band a tuft belongs to: diagonal stripes 160 units wide, numbered
  // 0, 1, 2, 3, 0, 1, ... Each band sways a quarter-swing later than the one
  // before it, so gusts look like waves rolling across the meadow.
  private int windBand(float x, float z) {
    int stripe = (int) Math.floor((x + z + 1200.0f) / 160.0f);
    return stripe % 4;
  }

  // Soft, dense grass: tufts of 2-5 blunt blades on a jittered 10-unit grid,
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

        boolean onStone = onSteppingStone(x, z);
        boolean onPedestal = dist(x, z, -200.0f, 0.0f) < 46.0f || dist(x, z, 200.0f, 0.0f) < 46.0f;
        boolean onDoorSill = Math.abs(x) < 100.0f && Math.abs(z) > 560.0f;

        if (windBand(x, z) == band && !onStone && !onPedestal && !onDoorSill) {
          addTuft(s, x, z, gx, gz);
        }
      }
    }
    s.endShape();
    return s;
  }

  // One grass tuft, Ghibli style: 2-5 blades fanning out from a centre like a
  // small fountain, the whole tuft combed a little in the local wind direction.
  // A low-frequency "growth" field makes lush tall clumps in some places and
  // short, thin grass (showing the ground) in others. Colors come from the
  // shared meadow color field: dark root = ground tone, lighter middle, sunlit tip.
  private void addTuft(PShape s, float x, float z, int gx, int gz) {
    // Short grass in front of the screens so it never hides a painting's plaque;
    // tall wild grass in the edge band visitors cannot walk into.
    boolean nearScreen = nearScreenSlot(x, z);
    boolean edgeBand = Math.abs(x) > 445.0f || Math.abs(z) > 545.0f;
    boolean nearGate = Math.abs(x) < 140.0f;
    boolean tall = edgeBand && !nearScreen && !nearGate;
    float onPath = 1.0f - smooth01(20.0f, 40.0f, pathDistance(x, z));

    float growth = valueNoise(x / 45.0f + 17.0f, z / 45.0f + 17.0f, 98);
    boolean bare = growth < 0.38f && hash01(gx * 5 + 1, gz * 3 + 2) < 0.65f;
    if (bare && !tall && onPath < 0.5f) {
      return;
    }
    float heightScale = 0.55f + 0.75f * growth;

    int ground = meadowColor(x, z);
    float dry = meadowDry(x, z);
    // Light and shade come in soft patches about 25 units wide (neighbouring
    // tufts share them), like big brush strokes, instead of every tuft being
    // randomly lighter or darker (that looked speckled and "broken up").
    float patch = valueNoise(x / 24.0f + 23.0f, z / 24.0f + 23.0f, 100);
    float tuftShade = 0.82f + 0.3f * patch + 0.06f * (hash01(gx * 7 + 3, gz * 11 + 5) - 0.5f);
    // Small root-to-tip change: the reference grass is nearly one tone per clump
    int baseC = scaleColor(ground, 0.8f * tuftShade);
    int midC = scaleColor(ground, 1.0f * tuftShade);
    int tipC = lerpColor(scaleColor(ground, 1.08f * tuftShade), color(186, 176, 112), 0.08f + 0.25f * dry);

    float combAngle = 0.8f + 1.2f * valueNoise(x / 200.0f + 19.0f, z / 200.0f + 19.0f, 99);
    float baseY = 129.5f - meadowBump(x, z);
    int blades = 2 + (int) (2.0f * hash01(gx * 3 + 11, gz * 5 + 13)) + ((growth > 0.65f) ? 1 : 0);
    float startAngle = TWO_PI * hash01(gx * 17 + 1, gz * 19 + 3);

    float tallest = 0.0f;
    for (int b = 0; b < blades; b++) {
      float h1 = hash01(gx * 13 + b, gz * 17 + 3);
      float h2 = hash01(gz * 11 + b * 5, gx * 19 + 7);

      float height;
      if (tall) {
        height = 40.0f + 36.0f * h1;
      } else if (nearScreen) {
        height = 6.0f + 8.0f * h1;
      } else {
        // On the stone path the grass is a little shorter than on either side
        height = (13.0f + 12.0f * h1) * heightScale * (1.0f - 0.35f * onPath);
      }
      tallest = Math.max(tallest, height);

      // Fan out around the tuft centre, then comb toward the local wind
      float out = startAngle + TWO_PI * b / blades + (h2 - 0.5f) * 0.8f;
      float lean = height * (0.25f + 0.25f * h1);
      float leanX = (float) Math.cos(out) * lean * 0.65f + (float) Math.cos(combAngle) * lean * 0.45f;
      float leanZ = (float) Math.sin(out) * lean * 0.65f + (float) Math.sin(combAngle) * lean * 0.45f;
      float leanDir = (float) Math.atan2(leanZ, leanX);
      float width = 2.6f + 1.4f * h2;   // wider ribbons read as soft masses

      float bx = x + (float) Math.cos(out) * 1.5f;
      float bz = z + (float) Math.sin(out) * 1.5f;
      int bladeMid = scaleColor(midC, 0.94f + 0.12f * h2);
      addBlade(s, bx, bz, baseY, height, width, leanDir + HALF_PI, leanX, leanZ, baseC, bladeMid, tipC);
    }

    // About 1 tuft in 60 carries a tiny muted cream, yellow or pink wildflower
    // (pure white dots looked like confetti against the muted grass).
    float flowerPick = hash01(gx * 37 + 3, gz * 41 + 5);
    if (flowerPick < 0.017f && !tall) {
      int petal;
      float kind = hash01(gx * 43, gz * 47);
      if (kind < 0.5f) {
        petal = color(226, 220, 186);
      } else if (kind < 0.9f) {
        petal = color(218, 194, 104);
      } else {
        petal = color(210, 168, 178);
      }
      addFlower(s, x, baseY - tallest * 0.8f, z, 1.3f, petal);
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

  // One blade = a leaf strip of 4 segments that bends more toward the top
  // (lean grows with t * t). It stays almost equally wide all the way up and
  // ends in a small rounded cap: a blunt tip, as the art team asked, instead of
  // a sharp point.
  private void addBlade(PShape s, float bx, float bz, float baseY, float height, float width, float faceAngle,
                        float leanX, float leanZ, int baseC, int midC, int tipC) {
    float px = (float) Math.cos(faceAngle) * width * 0.5f;
    float pz = (float) Math.sin(faceAngle) * width * 0.5f;
    int segments = 4;
    for (int k = 0; k < segments; k++) {
      float t0 = (float) k / segments;
      float t1 = (float) (k + 1) / segments;
      float w0 = 1.0f - 0.15f * t0;
      float w1 = 1.0f - 0.15f * t1;
      float x0 = bx + leanX * t0 * t0;
      float z0 = bz + leanZ * t0 * t0;
      float x1 = bx + leanX * t1 * t1;
      float z1 = bz + leanZ * t1 * t1;
      float y0 = baseY - height * t0;
      float y1 = baseY - height * t1;

      s.fill(bladeColor(t0, baseC, midC, tipC));
      s.vertex(x0 - px * w0, y0, z0 - pz * w0);
      s.vertex(x0 + px * w0, y0, z0 + pz * w0);
      s.fill(bladeColor(t1, baseC, midC, tipC));
      s.vertex(x1 + px * w1, y1, z1 + pz * w1);
      s.vertex(x1 - px * w1, y1, z1 - pz * w1);
    }

    // Rounded cap: a half circle continuing in the direction the tip points
    float topX = bx + leanX;
    float topY = baseY - height;
    float topZ = bz + leanZ;
    float dx = 2.0f * leanX;
    float dy = -height;
    float dz = 2.0f * leanZ;
    float dLen = Math.max(0.001f, (float) Math.sqrt(dx * dx + dy * dy + dz * dz));
    float capR = width * 0.5f * 0.85f;
    float ux = dx / dLen * capR;
    float uy = dy / dLen * capR;
    float uz = dz / dLen * capR;
    float edge = 0.85f;
    s.fill(tipC);
    s.vertex(topX - px * edge, topY, topZ - pz * edge);
    s.vertex(topX + px * edge, topY, topZ + pz * edge);
    s.vertex(topX + px * edge * 0.7f + ux * 0.7f, topY + uy * 0.7f, topZ + pz * edge * 0.7f + uz * 0.7f);
    s.vertex(topX - px * edge * 0.7f + ux * 0.7f, topY + uy * 0.7f, topZ - pz * edge * 0.7f + uz * 0.7f);

    s.vertex(topX - px * edge * 0.7f + ux * 0.7f, topY + uy * 0.7f, topZ - pz * edge * 0.7f + uz * 0.7f);
    s.vertex(topX + px * edge * 0.7f + ux * 0.7f, topY + uy * 0.7f, topZ + pz * edge * 0.7f + uz * 0.7f);
    s.vertex(topX + ux, topY + uy, topZ + uz);
    s.vertex(topX + ux, topY + uy, topZ + uz);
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

  // Comic-style scenery. Order matters: sky, sun, land and objects first; the
  // soft cloud cards last (they do not write depth, see drawCloudCards).
  private void drawSceneryComic(GalleryEngine engine) {
    boolean north = this.showDistantLandscape && wantNorthHalf();
    boolean south = this.showDistantLandscape && wantSouthHalf();
    float t = this.sunsetAmount;

    float sx = lerp(-0.46f, -0.70f, t);
    float sy = lerp(-0.53f, -0.14f, t);
    float sz = lerp(0.71f, 0.70f, t);
    float sLen = (float) Math.sqrt(sx * sx + sy * sy + sz * sz);
    this.toonShader.set("uSun", sx / sLen, sy / sLen, sz / sLen);
    this.toonShader.set("uSunset", t);
    this.toonShader.set("uLightTint", lerp(1.12f, 1.25f, t), lerp(1.10f, 0.92f, t), lerp(1.0f, 0.66f, t));
    this.toonShader.set("uShadowTint", lerp(0.66f, 0.66f, t), lerp(0.70f, 0.54f, t), lerp(0.88f, 0.80f, t));

    // Sky: day colors from the shape, sunset gradient from the shader. It is
    // pure background, so it writes no depth: anything drawn later (even
    // mountain tips beyond the dome's radius) paints over it.
    shader(this.toonShader);
    this.toonShader.set("uMode", 2);
    hint(DISABLE_DEPTH_MASK);
    if (north) {
      shape(this.skyNorth);
    }
    if (south) {
      shape(this.skySouth);
    }
    hint(ENABLE_DEPTH_MASK);
    resetShader();

    // Sun right after the sky so its glow blends with the sky
    noLights();
    if (south) {
      drawSun();
    }
    drawMountainRanges(north, south, true);
    drawMeadowGround(true);
    this.roomLight.display(engine);
    drawClumpGrass();

    // Painted surfaces: keep their vertex colors (only the sunset tint applies)
    shader(this.toonShader);
    this.toonShader.set("uMode", 0);
    if (north) {
      shape(this.landNorth);
    }
    if (south) {
      shape(this.landSouth);
    }

    // Trees: comic light/shadow edge, darker green outline
    this.toonShader.set("uMode", 1);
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

    // Houses, windmill tower, pond, rocks: comic shading, no outline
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

    drawCloudCards(north, south, true);
    this.roomLight.display(engine);
    if (north) {
      drawWindmillSails();
    }
  }

  // Fallback without the shader files: painted parts and clouds unlit,
  // trees/houses/rocks shaded by Processing's normal lights. No sunset colors,
  // but nothing breaks.
  private void drawSceneryPlain(GalleryEngine engine) {
    boolean north = this.showDistantLandscape && wantNorthHalf();
    boolean south = this.showDistantLandscape && wantSouthHalf();
    noLights();
    hint(DISABLE_DEPTH_MASK);
    if (north) {
      shape(this.skyNorth);
    }
    if (south) {
      shape(this.skySouth);
    }
    hint(ENABLE_DEPTH_MASK);
    if (south) {
      drawSun();
    }
    drawMountainRanges(north, south, false);
    noLights();
    if (north) {
      shape(this.landNorth);
    }
    if (south) {
      shape(this.landSouth);
    }
    drawMeadowGround(false);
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

    drawCloudCards(north, south, false);
    this.roomLight.display(engine);
  }

  // Flat stepping stone at (x, z), turned to follow the path.
  private void drawSteppingStone(float x, float z, float turn, int seed) {
    noStroke();
    fill(152, 148, 138);
    pushMatrix();
    translate(x, 128.2f, z);
    rotateY(turn + 0.25f * (hash01(seed, 7) - 0.5f));
    box(42 + 8 * hash01(seed, 9), 3, 32);
    popMatrix();
  }

  // A broken concrete pillar being swallowed by the meadow (man-made ruin + moss).
  private void drawRuinedStump(float x, float z, int seed) {
    float height = 40.0f + 70.0f * hash01(seed, 3);
    noStroke();
    fill(176, 172, 160);
    pushMatrix();
    translate(x, 130.0f - height * 0.5f, z);
    rotateY(0.3f * hash01(seed, 5));
    box(30, height, 30);
    popMatrix();

    fill(78, 112, 52);
    pushMatrix();
    translate(x, 123.0f, z);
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
  // Teacher interface name kept; in our layout this 4th slot is cy's southern West screen.
  public Painting getNorthRightPainting() { return this.westSouthPainting; }
  public Statue getWestFloorStatue() { return this.westFloorStatue; }
  public Statue getEastFloorStatue() { return this.eastFloorStatue; }
  public GalleryLight getRoomLight() { return this.roomLight; }
}
