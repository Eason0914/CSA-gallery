// ============================================================================
// Room2_StudentTemplate.pde — Team new Gallery() Curated Room (AP CSA Units 1-3)
// Theme: an open meadow gallery. The 2D works hang on two freestanding white
// walls in the grass (art team sketch 2026-12-09): works 1 + 2 share the West
// wall, work 3 has its own short wall beside a freestanding exit door. Each
// work has its own frame: lashed branches (1), museum metal + white mat (2),
// clear acrylic (3). Story arc = human overdevelopment -> nature reclaims what
// we built -> a balance where both live together.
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
  // westSouthPainting = work 1, westPainting = work 2 (both on the West wall),
  // northLeftPainting = work 3 (North-West wall, beside the exit door),
  // eastPainting = qxy placeholder (East wall)
  private Painting westPainting;
  private Painting eastPainting;
  private Painting northLeftPainting;
  private Painting westSouthPainting;

  // Wall labels under each work, made once by the engine (we draw our own
  // frames, so the engine's built-in gold frame + label are not used)
  private PImage westPlaque;
  private PImage eastPlaque;
  private PImage northLeftPlaque;
  private PImage westSouthPlaque;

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
  private PShape hillGrassNorth;
  private PShape hillGrassSouth;
  private PShape farRangeNorth;
  private PShape farRangeSouth;
  private PShape cloudsNorth;
  private PShape cloudsSouth;
  private PShape meadowGround;
  private PShape meadowProps;
  private PShape grassBand0;
  private PShape grassBand1;
  private PShape grassBand2;
  private PShape grassBand3;
  private boolean showDistantLandscape = true;
  private PShader toonShader;
  private PShader paintShader;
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

    // TODO 2A: 4 Painting objects, from the art team's sketch (2026-12-09).
    // x, z = the point on the wall surface where the work hangs; width/height
    // follow each image's pixel ratio (1639x2048, 2048x1253, 1678x2048) so
    // nothing is stretched. Titles and texts are drafts for the art team.
    this.westSouthPainting = new Painting(
      engine,
      "Work I - Overdevelopment",
      "cy (AP 2D Art)",
      "2026, Digital painting",
      "new_gallery/cy_work_1.jpg",
      "WEST",
      -466.0f, -60.0f, 220.0f,
      160.0f, 200.0f,
      false,
      "FORM & CONTENT: A bare tree on teal: a dark twisting trunk, a pale web of branches behind it, and red saws cutting into the limbs, each cut marked by a glowing white circle. Warm pink ground below.",
      "CONTEXT: Act I of the room's story, human overdevelopment. It hangs in a frame of lashed branches, so the cut wood returns as the frame. First work after entering."
    );

    this.westPainting = new Painting(
      engine,
      "Work II - Nature Reclaims",
      "cy (AP 2D Art)",
      "2026, Digital painting",
      "new_gallery/cy_work_2.jpg",
      "WEST",
      -466.0f, -60.0f, -130.0f,
      320.0f, 196.0f,
      false,
      "FORM & CONTENT: A flooded, overgrown city: vines cover empty towers, giant trees rise between them and white birds fly over green water where one small boat drifts. Soft light and misty depth.",
      "CONTEXT: Act II, nature reclaims what we built. The widest work, in a museum-style frame (metal edge, raised white mat), sharing the West wall with Work I."
    );

    this.northLeftPainting = new Painting(
      engine,
      "Work III - Symbiosis",
      "cy (AP 2D Art)",
      "2026, Digital painting",
      "new_gallery/cy_work_3.jpg",
      "NORTH",
      -265.0f, -50.0f, -566.0f,
      164.0f, 200.0f,
      false,
      "FORM & CONTENT: A close-up of a forest floor: moss, ferns, shelf fungi and stones in many greens around one glowing, white-spotted form at the centre. Loose, layered brush marks.",
      "CONTEXT: Act III, symbiosis: life growing on and through itself. Floated between clear acrylic plates on its own wall beside the exit door, the last work before leaving."
    );

    this.eastPainting = new Painting(
      engine,
      "qxy 2D #1 (East)",
      "qxy (AP 2D Art)",
      "2026, Placeholder (3:2)",
      "new_gallery/placeholder_qxy_1.jpg",
      "EAST",
      466.0f, -50.0f, 0.0f,
      270.0f, 180.0f,
      false,
      "FORM & CONTENT: Placeholder 3:2 canvas for qxy's 2D work on the East wall at (+466, -50, 0), across the ring from qxy's sculpture.",
      "CONTEXT: cy's three 2D works line the West side and the exit; qxy takes the East side, and the two sculptures meet in the middle of the stone ring."
    );

    this.westSouthPlaque = engine.createWallPlaqueTexture(this.westSouthPainting.getTitle(),
        this.westSouthPainting.getArtist(), this.westSouthPainting.getYearAndMedium());
    this.westPlaque = engine.createWallPlaqueTexture(this.westPainting.getTitle(),
        this.westPainting.getArtist(), this.westPainting.getYearAndMedium());
    this.northLeftPlaque = engine.createWallPlaqueTexture(this.northLeftPainting.getTitle(),
        this.northLeftPainting.getArtist(), this.northLeftPainting.getYearAndMedium());
    this.eastPlaque = engine.createWallPlaqueTexture(this.eastPainting.getTitle(),
        this.eastPainting.getArtist(), this.eastPainting.getYearAndMedium());

    // TODO 2B: 2 Floor Statues side by side inside the stone ring path, at
    // x = -180 (cy) and x = +180 (qxy), z = 0 (moved in from +-200 on 2026-12-09).
    // 180 is the closest allowed: pedestal collision radius 72 keeps the
    // centre walkway X in [-100, +100] free. Their card zones (195 each) now
    // overlap a little in the middle, so getActiveStatue picks the nearer one.
    // Uses Full 11-parameter Statue constructor (cube BLOCK pedestal like Lacey's sketch & 20 deg/s):
    this.westFloorStatue = new Statue(
      engine,
      "Abstract Glass Sculpture",
      "cy (AP 2D Art)",
      "2026, Handmade, Meshy scan",
      "new_gallery/cy_sculpture.obj",
      -180.0f, 0.0f,
      "BLOCK",
      20.0f,
      "FORM & CONTENT: A wide, thin wave of blue-green glass-like pieces that turns slowly on a cube BLOCK pedestal, so its flat face and its thin edge take turns facing the visitor.",
      "CONTEXT: Made by hand by cy, then scanned with Meshy and placed in the meadow at (-180, 0). The cool glass colours echo water and sky inside the grass field."
    );

    // Uses Overloaded 9-parameter Statue constructor (chains via this(...) -> BLOCK & 30 deg/s):
    this.eastFloorStatue = new Statue(
      engine,
      "qxy 3D Work",
      "qxy (AP 2D Art)",
      "2026, Built-in Porphyry Placeholder",
      "PORPHYRY_URN",
      180.0f, 0.0f,
      "FORM & CONTENT: Placeholder for qxy's sculpture on a default BLOCK pedestal at (+180, 0), the East half of the pair in the centre of the stone ring.",
      "CONTEXT: Built with the overloaded 9-argument Statue constructor (default pedestal and rotation), shown next to cy's work for a shared dialogue."
    );

    // TODO 2C (L1 decor): build the open-air scenery once.
    this.skyNorth = buildSkyDome(-1);
    this.skySouth = buildSkyDome(1);
    PImage landTexture = paintLandDetail();
    this.landNorth = buildDistantLand(-1, landTexture);
    this.landSouth = buildDistantLand(1, landTexture);
    this.hillGrassNorth = buildHillGrass(-1);
    this.hillGrassSouth = buildHillGrass(1);
    PImage farRange = paintMountainRange(true);
    this.farRangeNorth = buildRangeBand(-1, farRange, 2150.0f, -1350.0f, 400.0f);
    this.farRangeSouth = buildRangeBand(1, farRange, 2150.0f, -1350.0f, 400.0f);
    PImage cloudAtlas = buildCloudAtlas();
    this.cloudsNorth = buildCloudCards(-1, cloudAtlas);
    this.cloudsSouth = buildCloudCards(1, cloudAtlas);

    // Comic shader: only used if both files are really there (otherwise the
    // room falls back to plain lighting instead of crashing the merged museum)
    File toonFrag = new File(engine.app.dataPath("new_gallery/toon_frag.glsl"));
    File toonVert = new File(engine.app.dataPath("new_gallery/toon_vert.glsl"));
    File paintFrag = new File(engine.app.dataPath("new_gallery/paint_frag.glsl"));
    File paintVert = new File(engine.app.dataPath("new_gallery/paint_vert.glsl"));
    this.shaderReady = toonFrag.exists() && toonVert.exists() && paintFrag.exists() && paintVert.exists();
    if (this.shaderReady) {
      this.toonShader = loadShader("new_gallery/toon_frag.glsl", "new_gallery/toon_vert.glsl");
      this.paintShader = loadShader("new_gallery/paint_frag.glsl", "new_gallery/paint_vert.glsl");
    }
    this.sunsetAmount = 0.0f;
    this.meadowGround = buildMeadowGround(paintMeadowGround());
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

    // Two freestanding white gallery walls (art team sketch): the West wall
    // carries works 1 + 2, the short North-West wall carries work 3 beside
    // the exit door; a third wall on the East side holds qxy's placeholder.
    drawWhiteWall(-479.0f, 15.0f, 26.0f, 750.0f);
    drawWhiteWall(-265.0f, -579.0f, 220.0f, 26.0f);
    drawWhiteWall(479.0f, 0.0f, 26.0f, 400.0f);

    // Display all 4 Paintings, each in the frame the art team asked for
    // (the engine's standard gold frame is replaced by these)
    drawBranchFrame(engine, this.westSouthPainting, this.westSouthPlaque, -60.0f, 160.0f, 200.0f);
    drawMuseumFrame(engine, this.westPainting, this.westPlaque, -60.0f, 320.0f, 196.0f);
    drawAcrylicFrame(engine, this.northLeftPainting, this.northLeftPlaque, -50.0f, 164.0f, 200.0f);
    drawMuseumFrame(engine, this.eastPainting, this.eastPlaque, -50.0f, 270.0f, 180.0f);

    // Display both 3D Floor Statues
    // cy's scanned glass sculpture has a dark blue texture; a soft glow keeps
    // it readable under the high sun (same idea as the white walls).
    if (this.westFloorStatue != null) {
      emissive(42, 48, 56);
      this.westFloorStatue.display(engine);
      emissive(0, 0, 0);
    }
    if (this.eastFloorStatue != null) {
      this.eastFloorStatue.display(engine);
    }
  }

  // The exit (future Room 3 connection) is a freestanding door: just a frame
  // and the door itself standing in the meadow, with no wall around it
  // (art team request). It stays inside z >= -600, out of Room 3's space.
  public void drawNorthClosedWall(GalleryEngine engine) {
    float doorZ = -593.0f;
    noStroke();

    // Stone threshold
    fill(176, 172, 162);
    pushMatrix();
    translate(0, 128.0f, doorZ);
    box(150, 4, 22);
    popMatrix();

    // White frame: two posts and a top beam (self-glow like the walls)
    emissive(110, 108, 104);
    fill(240, 238, 232);
    pushMatrix();
    translate(-62.0f, 8.0f, doorZ);
    box(12, 244, 12);
    popMatrix();
    pushMatrix();
    translate(62.0f, 8.0f, doorZ);
    box(12, 244, 12);
    popMatrix();
    pushMatrix();
    translate(0, -110.0f, doorZ);
    box(136, 12, 12);
    popMatrix();
    emissive(0, 0, 0);

    // Wooden door leaf with two raised panels on each face
    fill(164, 118, 74);
    pushMatrix();
    translate(0, 14.0f, doorZ);
    box(112, 232, 4);
    popMatrix();
    fill(140, 98, 60);
    for (int face = -1; face <= 1; face += 2) {
      pushMatrix();
      translate(0, -44.0f, doorZ + face * 2.6f);
      box(84, 96, 1.2f);
      popMatrix();
      pushMatrix();
      translate(0, 76.0f, doorZ + face * 2.6f);
      box(84, 84, 1.2f);
      popMatrix();
    }

    // Brass knob on both sides
    fill(214, 178, 90);
    pushMatrix();
    translate(42.0f, 18.0f, doorZ);
    box(7, 7, 14);
    popMatrix();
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
    boolean nearWest = this.westFloorStatue != null && this.westFloorStatue.isVisitorNear(visitorX, visitorZ);
    boolean nearEast = this.eastFloorStatue != null && this.eastFloorStatue.isVisitorNear(visitorX, visitorZ);
    // Standing between both: show the card of the closer sculpture
    if (nearWest && (!nearEast || this.westFloorStatue.distanceToVisitor(visitorX, visitorZ)
                                  <= this.eastFloorStatue.distanceToVisitor(visitorX, visitorZ))) {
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
  // ANIME-STYLE LANDSCAPE (reference video): soft olive meadow -> valley with
  // patchwork fields -> grassy olive hills -> snowy
  // peaks, under a blue sky with big cumulus clouds. No trees (art team).
  // The meadow rocks are drawn through a small toon shader
  // (data/new_gallery/toon_*.glsl): hard light/shadow edges.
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

  // Distance from (x, z) to the strip in front of the nearest gallery wall
  // (West wall for works 1-2, North-West wall for work 3, East wall). Used for
  // smooth fades (short, flat grass under the works) instead of hard boxes.
  private float screenDistance(float x, float z) {
    float west = dist(0.0f, 0.0f, Math.max(0.0f, x + 466.0f), Math.max(0.0f, Math.abs(z - 15.0f) - 375.0f));
    float east = dist(0.0f, 0.0f, Math.max(0.0f, 466.0f - x), Math.max(0.0f, Math.abs(z) - 200.0f));
    float northWest = dist(0.0f, 0.0f, Math.max(0.0f, Math.abs(x + 265.0f) - 110.0f), Math.max(0.0f, z + 566.0f));
    return Math.min(west, Math.min(east, northWest));
  }

  // ---- One shared meadow color field -----------------------------------------
  // Ground, grass and the nearby land all take their color from here, so every
  // grass tuft grows out of ground of the same hue (no visible two-layer look).
  // Big soft patches of muted, painted greens (art team reference photos):
  // deep olive, olive green, sunny yellow-olive, dry straw. Kept low in
  // saturation so the meadow reads as painted grass, not bright lawn green.
  private int meadowColor(float x, float z) {
    // Wide, gentle blends (soft transitions between the color patches)
    float big = valueNoise(x / 220.0f + 3.0f, z / 220.0f + 3.0f, 91);
    float sunny = valueNoise(x / 120.0f + 5.0f, z / 120.0f + 5.0f, 92);
    int c = lerpColor(color(84, 108, 44), color(112, 134, 54), big);
    c = lerpColor(c, color(146, 150, 74), smooth01(0.3f, 1.0f, sunny) * 0.5f);
    return lerpColor(c, color(160, 150, 92), meadowDry(x, z) * 0.45f);
  }

  // 0..1: how dry / straw-colored the meadow is around (x, z).
  private float meadowDry(float x, float z) {
    return smooth01(0.45f, 1.0f, valueNoise(x / 160.0f + 7.0f, z / 160.0f + 7.0f, 93));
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
    float pedestalFlat = smooth01(55.0f, 90.0f, Math.min(dist(x, z, -180.0f, 0.0f), dist(x, z, 180.0f, 0.0f)));
    float screenFlat = smooth01(10.0f, 70.0f, screenDistance(x, z));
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
  // Real 3D hills (they replaced the painted near range): a shallow valley
  // around the meadow, a front row of low hills around r = 1450, then taller
  // grassy ridges rising toward the rim (r = 2050). Only the snowy peaks
  // behind them are still a painting (far enough that it never shows).
  // Neighbour rooms sit in the North/South corridor (|x| < 510) up to |z| = 1812,
  // so inside the corridor the land stays flat until r > 1900 (|z| > 1830).
  private float landHeight(float x, float z) {
    float r = (float) Math.sqrt(x * x + z * z);
    // At the far end of the corridor the hills only rise to about 60% and
    // over a longer run (1880 -> 2050), so that slope is not a steep wall.
    float corridorSafe = Math.max(smooth01(560.0f, 1200.0f, Math.abs(x)), 0.6f * smooth01(1880.0f, 2050.0f, r));
    float angle = (float) Math.atan2(z, x);

    float nearZone = smooth01(650.0f, 1100.0f, r);
    float footZone = smooth01(1250.0f, 1750.0f, r);
    float rolling = (float) (0.55 + 0.22 * Math.sin(x * 0.0024 + 1.3)
                                  + 0.18 * Math.sin(z * 0.0019 + 0.4)
                                  + 0.12 * Math.sin((x + z) * 0.0041 + 2.1));
    float valleyDrop = 170.0f * nearZone * (1.0f - footZone);
    float undulation = 45.0f * rolling * nearZone;

    // Front row of low, rounded hills (a dip behind them separates the rows)
    float rowShape = (float) Math.exp(-Math.pow((r - 1450.0f) / 170.0f, 2.0));
    float frontRow = 170.0f * rowShape * (0.35f + 0.65f * ringNoise(angle, 5.0f, 64));

    // Back ridges: tall and uneven along the circle, with bumps across it
    float ridges = 0.45f * ringNoise(angle, 3.0f, 61) + 0.25f * ringNoise(angle, 8.0f, 62)
                 + 0.3f * valueNoise(x / 300.0f + 40.0f, z / 300.0f + 40.0f, 63);
    float backHills = (60.0f + 420.0f * ridges) * smooth01(1550.0f, 2000.0f, r);

    return (undulation - valleyDrop + frontRow + backHills) * corridorSafe;
  }

  // Land color: meadow near the room, soft patchwork fields in the valley,
  // olive grassy hills (soft darker and lighter patches), lit by the sun
  // according to the slope, then a blue-gray haze that grows with distance
  // (aerial perspective: farther hills look paler, which reads as depth).
  private int landColor(float x, float z, float h, float r) {
    int c = groundColor(x, z);

    float valley = smooth01(650.0f, 900.0f, r) * (1.0f - smooth01(1350.0f, 1600.0f, r));
    float pick = hash01((int) Math.floor((x + z * 0.35f) / 130.0f), (int) Math.floor((z - x * 0.35f) / 110.0f));
    int field;
    if (pick < 0.3f) {
      field = color(146, 150, 74);
    } else if (pick < 0.55f) {
      field = color(110, 132, 54);
    } else if (pick < 0.75f) {
      field = color(166, 154, 94);
    } else if (pick < 0.9f) {
      field = color(94, 116, 50);
    } else {
      field = color(80, 102, 44);
    }
    c = lerpColor(c, field, valley * 0.55f);

    // Grassy hills: big soft patches between deep olive and sunny olive
    float hillAmount = smooth01(30.0f, 220.0f, h);
    float hillPatch = valueNoise(x / 260.0f + 31.0f, z / 260.0f + 31.0f, 65);
    int hillC = lerpColor(color(82, 102, 46), color(150, 150, 80), hillPatch);
    c = lerpColor(c, hillC, hillAmount * 0.85f);

    c = scaleColor(c, landLight(x, z));

    float haze = (float) Math.pow(smooth01(700.0f, 2050.0f, r), 1.2) * 0.5f;
    return lerpColor(c, color(176, 192, 200), haze);
  }

  // Sunlight on the land from its slope: 1 on flat ground, brighter on slopes
  // that face the sun (south-west), darker on slopes facing away. The sun
  // direction is the same one the toon shader uses for the daytime sky.
  private float landLight(float x, float z) {
    float slopeX = (landHeight(x + 25.0f, z) - landHeight(x - 25.0f, z)) / 50.0f;
    float slopeZ = (landHeight(x, z + 25.0f) - landHeight(x, z - 25.0f)) / 50.0f;
    // Surface normal with y pointing UP: (-slopeX, 1, -slopeZ), normalised
    float len = (float) Math.sqrt(slopeX * slopeX + 1.0f + slopeZ * slopeZ);
    float sunDot = (-slopeX * -0.46f + 1.0f * 0.53f + -slopeZ * 0.71f) / len;
    float lit = (0.5f + 0.9f * Math.max(sunDot, -0.2f)) / (0.5f + 0.9f * 0.53f);
    return constrain(lit, 0.55f, 1.3f);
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

  // Half of the land disc (radius 2050): meadow, valley, 3D grassy hills.
  // Flat parts sit at y = 130.5 so they hide under a neighbour room's floor.
  // The land carries a brush texture (paintLandDetail) on top of its vertex
  // colors, so the hills show small strokes and dabs instead of flat paint.
  private PShape buildDistantLand(int half, PImage detail) {
    int rings = 72;
    int slices = 160;
    float maxRadius = 2050.0f;
    float startAngle = (half > 0) ? 0.0f : PI;

    PShape s = createShape();
    s.beginShape(QUADS);
    s.texture(detail);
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
    // On a textured shape Processing colors each point with its TINT
    int c = landColor(x, z, h, r);
    s.fill(c);
    s.tint(c);
    // Texture position: the point is pushed outward by its height, which is
    // roughly how far you walk up the slope. Hills rise toward the rim, so a
    // steep slope gets more texture instead of one row of pixels stretched
    // into tall streaks (which a straight top-down projection gave).
    float unrolled = (r + 0.9f * Math.max(h, 0.0f)) / Math.max(r, 1.0f);
    float u = (x * unrolled + 2600.0f) / 5200.0f;
    float v = (z * unrolled + 2600.0f) / 5200.0f;
    s.vertex(x, 130.5f - h, z, u, v);
  }

  // Brush texture for the land (1792 x 1792 pixels for a 5200 x 5200 area:
  // the land disc plus room for the slopes, about 2.9 units per pixel). It is almost white:
  // it only darkens or lightens the land's own color a little (dark dabs like
  // shadowed grass clumps, light yellowish flecks like sunny blade tips).
  private PImage paintLandDetail() {
    int size = 1792;
    PImage img = createImage(size, size, RGB);
    for (int py = 0; py < size; py++) {
      for (int px = 0; px < size; px++) {
        float x = -2600.0f + (px + 0.5f) * 5200.0f / size;
        float z = -2600.0f + (py + 0.5f) * 5200.0f / size;
        float f = 0.86f + 0.08f * valueNoise(x / 11.0f, z / 11.0f, 120)
                        + 0.06f * valueNoise(x / 45.0f, z / 45.0f, 121);
        float r = f;
        float g = f;
        float b = f;
        if (valueNoise(x / 8.0f + 3.0f, z / 8.0f + 3.0f, 122) > 0.72f) {
          r = r * 0.84f;
          g = g * 0.87f;
          b = b * 0.86f;
        } else if (valueNoise(x / 7.0f + 9.0f, z / 7.0f + 9.0f, 123) > 0.78f) {
          r = Math.min(r * 1.12f, 1.0f);
          g = Math.min(g * 1.1f, 1.0f);
          b = b * 0.96f;
        }
        img.set(px, py, color(r * 255.0f, g * 255.0f, b * 255.0f));
      }
    }
    return img;
  }

  // Sparse grass on the hills (outside the room, never in the North/South
  // corridor where neighbour rooms stand). Tufts sit on rings around the room;
  // the farther out, the bigger and farther apart they are, so on screen they
  // look about as dense as the meadow grass, without costing millions of blades.
  private PShape buildHillGrass(int half) {
    float startAngle = (half > 0) ? 0.0f : PI;
    int slices = 160;
    PShape s = createShape();
    s.beginShape(QUADS);
    s.noStroke();
    float ringR = 650.0f;
    int ring = 0;
    while (ringR < 2020.0f) {
      for (int j = 0; j < slices; j++) {
        float angle = startAngle + PI * (j + hash01(ring * 7 + half * 500, j + 40)) / slices;
        float r = ringR * (1.0f + 0.02f * hash01(j + 900, ring * 5 + half * 300));
        float x = r * (float) Math.cos(angle);
        float z = r * (float) Math.sin(angle);
        // (beyond r = 1880 the corridor is past the neighbour rooms: hills again)
        boolean inCorridor = Math.abs(x) < 580.0f && r < 1880.0f;
        // Near the room the meadow's own fading grass is already there
        boolean kept = hash01(j * 3 + 77, ring * 11 + half * 900) > outerGrassFade(x, z);
        if (!inCorridor && kept) {
          addHillTuft(s, x, z, r, ring * 1000 + j + half * 70000);
        }
      }
      ringR = ringR * 1.02f;
      ring++;
    }
    s.endShape();
    return s;
  }

  // One hill tuft: 2 thin, short blades sized to the distance, colored from the land under
  // them (so the haze and the slope light match), lighter and warmer at the tips.
  private void addHillTuft(PShape s, float x, float z, float r, int id) {
    float h = landHeight(x, z);
    int landC = landColor(x, z, h, r);
    float haze = (float) Math.pow(smooth01(700.0f, 2050.0f, r), 1.2);
    int rootC = scaleColor(landC, 0.86f);
    int tipC = lerpColor(scaleColor(landC, 1.12f), color(196, 186, 118), 0.16f * (1.0f - haze));
    int midC = lerpColor(rootC, tipC, 0.45f);
    float baseY = 130.5f - h + 0.5f;
    float growth = valueNoise(x / 140.0f + 5.0f, z / 140.0f + 5.0f, 124);
    float startAngle = TWO_PI * hash01(id, 17);
    for (int b = 0; b < 2; b++) {
      float h1 = hash01(id + b * 31, 23);
      float h2 = hash01(id + b * 47, 29);
      float height = r * 0.012f * (0.6f + 0.5f * h1) * (0.6f + 0.7f * growth);
      float width = r * 0.004f * (0.8f + 0.4f * h2);
      float out = startAngle + PI * b + (h2 - 0.5f) * 1.2f;
      float lean = height * (0.25f + 0.3f * h1);
      float leanX = (float) Math.cos(out) * lean;
      float leanZ = (float) Math.sin(out) * lean;
      float bx = x + (float) Math.cos(out) * width * 0.4f;
      float bz = z + (float) Math.sin(out) * width * 0.4f;
      addBlade(s, bx, bz, baseY, height, width, out + HALF_PI, leanX, leanZ, rootC, midC, tipC);
    }
  }

  // Land + hill grass, unlit. With the shader: the paint shader multiplies the
  // brush texture into the land colors and warms them at sunset; the hill grass
  // goes through the toon shader like the meadow grass.
  private void drawLand(boolean north, boolean south, boolean useShader) {
    noLights();
    if (useShader) {
      shader(this.paintShader);
      this.paintShader.set("uMode", 2);
      this.paintShader.set("uSunset", this.sunsetAmount);
    }
    if (north) {
      shape(this.landNorth);
    }
    if (south) {
      shape(this.landSouth);
    }
    if (useShader) {
      shader(this.toonShader);
      this.toonShader.set("uMode", 0);
    }
    if (north) {
      shape(this.hillGrassNorth);
    }
    if (south) {
      shape(this.hillGrassSouth);
    }
    if (useShader) {
      resetShader();
    }
  }

  // ---- Comic-style objects (clouds, rocks) ----------------------------------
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
    int haze = far ? color(182, 198, 200) : color(176, 186, 160);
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
          float treeBumps = 0.0f;   // smooth grassy ridges (no tree tops)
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
                c = lerpColor(color(80, 98, 62), color(150, 154, 88), lit);
              }
            } else {
              // Grassy hills in the meadow's own olive colors
              c = lerpColor(color(78, 100, 44), color(156, 156, 80), lit);
            }
            float fog = 0.8f * (layerHaze + (far ? 0.32f : 0.3f) * (1.0f - smooth01(0.0f, far ? 500.0f : 300.0f, alt)));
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
    }
    if (south) {
      shape(this.farRangeSouth);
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
        img.set(px, py, groundPaint(x, z));
      }
    }
    return img;
  }

  // The painted ground color at (x, z): meadow color in the grass's shade,
  // long diagonal brush strokes, small dark dabs, and the light of the mounds.
  // Grass roots use exactly this color, so blades grow out of the ground with
  // no visible seam.
  private int groundPaint(float x, float z) {
    float along = (x * 0.8f + z * 0.6f) / 14.0f;
    float across = (-x * 0.6f + z * 0.8f) / 3.5f;
    float f = 0.92f + 0.16f * valueNoise(along, across, 96);
    if (valueNoise(x / 7.0f, z / 7.0f, 97) > 0.7f) {
      f = f * 0.9f;
    }
    return scaleColor(groundColor(x, z), f * meadowLight(x, z));
  }

  // Light on the gentle mounds: slopes that face the sun (south-west) are a
  // little brighter, slopes facing away a little darker. Ground AND grass use
  // this same value, so a patch of grass is lit like one soft mass (the trick
  // anime-style grass uses) instead of every blade having its own shading.
  private float meadowLight(float x, float z) {
    // Slope measured over 36 units (not just next door): the noise behind the
    // mounds is flat exactly on its grid lines, and a short measurement
    // turned those grid lines into visible light/dark stripes.
    float slopeX = (meadowBump(x + 18.0f, z) - meadowBump(x - 18.0f, z)) / 36.0f;
    float slopeZ = (meadowBump(x, z + 18.0f) - meadowBump(x, z - 18.0f)) / 36.0f;
    float facing = -slopeX * 0.46f + slopeZ * 0.71f;
    return constrain(1.0f + 1.6f * facing, 0.86f, 1.14f);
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

  // Which wind band a tuft belongs to: diagonal stripes 160 units wide, numbered
  // 0, 1, 2, 3, 2, 1, 0, 1, ... (back and forth), so two neighbouring stripes
  // always differ by just one step. Each step sways an eighth of a swing later,
  // so the gust rolls across the meadow without a visible seam between stripes.
  private int windBand(float x, float z) {
    int stripe = (int) Math.floor((x + z + 2400.0f) / 160.0f) % 6;
    if (stripe > 3) {
      return 6 - stripe;
    } else {
      return stripe;
    }
  }

  // ---- Meadow grass (art team reference: short, low-saturation, cosy) ------
  // Dense, short, wide blades on a jittered 7-unit grid (about 24,000 tufts).
  // The look comes from three rules:
  //   1. Each blade's root color IS the ground color under it (groundPaint),
  //      so grass and ground melt together.
  //   2. Color comes from big soft patches (meadowColor + meadowLight), shared
  //      by neighbouring tufts, not from random per-tuft shading.
  //   3. Blades only get a little lighter and warmer toward the tip.
  // Only tufts in the given wind band are added to this shape.
  private PShape buildGrassField(int band) {
    PShape s = createShape();
    s.beginShape(QUADS);
    s.noStroke();
    for (int gx = 0; gx < 143; gx++) {
      for (int gz = 0; gz < 171; gz++) {
        float x = constrain(-497.0f + gx * 7.0f + (hash01(gx, gz) - 0.5f) * 6.0f, -498.0f, 498.0f);
        float z = constrain(-597.0f + gz * 7.0f + (hash01(gz + 71, gx + 13) - 0.5f) * 6.0f, -598.0f, 598.0f);
        boolean onStone = onSteppingStone(x, z);
        boolean onPedestal = dist(x, z, -180.0f, 0.0f) < 46.0f || dist(x, z, 180.0f, 0.0f) < 46.0f;
        boolean onDoorSill = Math.abs(x) < 100.0f && Math.abs(z) > 560.0f;
        if (windBand(x, z) == band && !onStone && !onPedestal && !onDoorSill) {
          addTuft(s, x, z, gx, gz);
        }
      }
    }

    // Beyond the East and West edges the meadow carries on and thins out over
    // about 300 units, so it fades into the land instead of stopping at a line.
    // Never in the North/South corridor (|x| < 560 beyond |z| = 600), where
    // the neighbouring rooms stand.
    for (int side = -1; side <= 1; side += 2) {
      for (int gx = 0; gx < 32; gx++) {
        for (int gz = 0; gz < 180; gz++) {
          float x = side * (505.0f + gx * 10.0f + hash01(gx + 600, gz + 5) * 8.0f);
          float z = -895.0f + gz * 10.0f + (hash01(gz + 700, gx + 9) - 0.5f) * 8.0f;
          boolean inCorridor = Math.abs(x) < 560.0f && Math.abs(z) > 600.0f;
          float keep = outerGrassFade(x, z);
          boolean kept = hash01(gx * 7 + side * 300 + 1000, gz * 3 + 1) < keep;
          if (windBand(x, z) == band && kept && !inCorridor) {
            addTuft(s, x, z, gx + 250 + side * 60, gz + 400);
          }
        }
      }
    }
    s.endShape();
    return s;
  }

  // 1 inside the room, falling smoothly to 0 about 300 units outside the
  // East/West edges (and toward the far North/South ends of that strip).
  private float outerGrassFade(float x, float z) {
    return (1.0f - smooth01(560.0f, 820.0f, Math.abs(x))) * (1.0f - smooth01(600.0f, 880.0f, Math.abs(z)));
  }

  // One tuft: 2-3 short, wide, blunt blades fanning out a little and combed
  // toward the local wind direction.
  private void addTuft(PShape s, float x, float z, int gx, int gz) {
    // How much this spot belongs to the wild edge band (0..1, smooth): near the
    // room edge, but fading out toward the screens and the two gates.
    float edge = Math.max(smooth01(425.0f, 465.0f, Math.abs(x)), smooth01(525.0f, 565.0f, Math.abs(z)));
    float tallness = edge * smooth01(40.0f, 140.0f, screenDistance(x, z)) * smooth01(110.0f, 170.0f, Math.abs(x));
    float onPath = 1.0f - smooth01(20.0f, 40.0f, pathDistance(x, z));
    float growth = valueNoise(x / 45.0f + 17.0f, z / 45.0f + 17.0f, 98);

    int rootC = groundPaint(x, z);
    float light = meadowLight(x, z);
    float patch = valueNoise(x / 30.0f + 23.0f, z / 30.0f + 23.0f, 100);
    int tipC = lerpColor(scaleColor(meadowColor(x, z), (1.0f + 0.06f * patch) * light), color(190, 180, 114),
                         0.06f + 0.18f * meadowDry(x, z));
    // Outside the room the grass takes on the color of the land it grows from
    float outside = Math.max(smooth01(500.0f, 700.0f, Math.abs(x)), smooth01(600.0f, 800.0f, Math.abs(z)));
    if (outside > 0.0f) {
      float r = (float) Math.sqrt(x * x + z * z);
      int landC = landColor(x, z, landHeight(x, z), r);
      rootC = lerpColor(rootC, landC, outside);
      tipC = lerpColor(tipC, scaleColor(landC, 1.12f), outside * 0.7f);
    }
    int midC = lerpColor(rootC, tipC, 0.45f);

    float combAngle = 0.8f + 1.2f * valueNoise(x / 200.0f + 19.0f, z / 200.0f + 19.0f, 99);
    // Stand on the ground: the meadow mounds inside the room, the land outside
    float baseY = groundY(x, z) - 0.7f - meadowBump(x, z);
    float outerFade = outerGrassFade(x, z);
    int blades = 2 + ((growth > 0.5f) ? 1 : 0);
    float startAngle = TWO_PI * hash01(gx * 17 + 1, gz * 19 + 3);

    for (int b = 0; b < blades; b++) {
      float h1 = hash01(gx * 13 + b, gz * 17 + 3);
      float h2 = hash01(gz * 11 + b * 5, gx * 19 + 7);
      float shortHeight = (6.0f + 7.0f * h1) * (0.7f + 0.6f * growth) * (1.0f - 0.35f * onPath);
      float height = lerp(shortHeight, 20.0f + 14.0f * h1, tallness) * (0.45f + 0.55f * outerFade);
      float out = startAngle + TWO_PI * b / blades + (h2 - 0.5f) * 0.8f;
      float lean = height * (0.3f + 0.3f * h1);
      float leanX = (float) Math.cos(out) * lean * 0.6f + (float) Math.cos(combAngle) * lean * 0.5f;
      float leanZ = (float) Math.sin(out) * lean * 0.6f + (float) Math.sin(combAngle) * lean * 0.5f;
      float leanDir = (float) Math.atan2(leanZ, leanX);
      float width = 3.0f + 1.6f * h2;
      float bx = x + (float) Math.cos(out) * 1.2f;
      float bz = z + (float) Math.sin(out) * 1.2f;
      addBlade(s, bx, bz, baseY, height, width, leanDir + HALF_PI, leanX, leanZ, rootC, midC, tipC);
    }
  }

  // One blade: 2 segments bending more toward the top (lean grows with t * t),
  // nearly equally wide, ending in a short blunt point (art team: no sharp tips).
  // The blade's flat side faces the way it bends.
  private void addBlade(PShape s, float bx, float bz, float baseY, float height, float width, float faceAngle,
                        float leanX, float leanZ, int rootC, int midC, int tipC) {
    float px = (float) Math.cos(faceAngle) * width * 0.5f;
    float pz = (float) Math.sin(faceAngle) * width * 0.5f;
    float midX = bx + leanX * 0.25f;
    float midZ = bz + leanZ * 0.25f;
    float midY = baseY - height * 0.55f;
    float topX = bx + leanX;
    float topZ = bz + leanZ;
    float topY = baseY - height;

    s.fill(rootC);
    s.vertex(bx - px, baseY, bz - pz);
    s.vertex(bx + px, baseY, bz + pz);
    s.fill(midC);
    s.vertex(midX + px * 0.9f, midY, midZ + pz * 0.9f);
    s.vertex(midX - px * 0.9f, midY, midZ - pz * 0.9f);

    s.vertex(midX - px * 0.9f, midY, midZ - pz * 0.9f);
    s.vertex(midX + px * 0.9f, midY, midZ + pz * 0.9f);
    s.fill(tipC);
    s.vertex(topX + px * 0.75f, topY, topZ + pz * 0.75f);
    s.vertex(topX - px * 0.75f, topY, topZ - pz * 0.75f);

    // Blunt tip: a low, wide point
    s.vertex(topX - px * 0.75f, topY, topZ - pz * 0.75f);
    s.vertex(topX + px * 0.75f, topY, topZ + pz * 0.75f);
    s.vertex(topX + leanX * 0.12f, topY - height * 0.08f, topZ + leanZ * 0.12f);
    s.vertex(topX + leanX * 0.12f, topY - height * 0.08f, topZ + leanZ * 0.12f);
  }

  // Wind: lean one band of grass sideways a little, more at the tips than at
  // the roots (a shear anchored at the ground). Band k swings an eighth of a
  // cycle after band k - 1, so the gust travels across the field.
  private void drawGrassInWind(PShape grass, int band) {
    float sway = 0.06f * (float) Math.sin(frameCount * 0.04 - band * QUARTER_PI);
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
    drawLand(north, south, true);
    this.roomLight.display(engine);

    // Painted surfaces: keep their vertex colors (only the sunset tint applies)
    shader(this.toonShader);
    this.toonShader.set("uMode", 0);
    drawGrassInWind(this.grassBand0, 0);
    drawGrassInWind(this.grassBand1, 1);
    drawGrassInWind(this.grassBand2, 2);
    drawGrassInWind(this.grassBand3, 3);

    // Meadow rocks: comic shading, no outline. (No trees, houses or windmill:
    // the art team wants only open meadow and hills behind the room.)
    this.toonShader.set("uMode", 1);
    this.toonShader.set("uLitBias", 0.0f);
    this.toonShader.set("uUpWeight", 0.1f);
    this.toonShader.set("uInkWidth", 0.0f);
    shape(this.meadowProps);
    resetShader();

    drawCloudCards(north, south, true);
    this.roomLight.display(engine);
  }

  // Fallback without the shader files: painted parts and clouds unlit,
  // rocks shaded by Processing's normal lights. No sunset colors,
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
    drawLand(north, south, false);
    noLights();
    drawMeadowGround(false);
    drawGrassInWind(this.grassBand0, 0);
    drawGrassInWind(this.grassBand1, 1);
    drawGrassInWind(this.grassBand2, 2);
    drawGrassInWind(this.grassBand3, 3);

    this.roomLight.display(engine);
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

  // ---- Gallery walls and frames (art team sketch, 2026-12-09) ---------------

  // A plain white gallery wall with some thickness, standing on the meadow
  // from the ground (y = 130) up to y = -250 (the old ceiling height), with
  // a slightly darker base strip.
  // The sun light comes from high above, so it barely reaches upright walls;
  // a little self-glow (emissive) keeps them reading as white, not gray.
  private void drawWhiteWall(float centerX, float centerZ, float sizeX, float sizeZ) {
    noStroke();
    emissive(110, 108, 104);
    fill(238, 236, 230);
    pushMatrix();
    translate(centerX, -60.0f, centerZ);
    box(sizeX, 380, sizeZ);
    popMatrix();
    emissive(70, 68, 64);
    fill(206, 202, 194);
    pushMatrix();
    translate(centerX, 125.0f, centerZ);
    box(sizeX + 2, 10, sizeZ + 2);
    popMatrix();
    emissive(0, 0, 0);
  }

  // Turn angle for a work on a given wall: its front then faces into the room.
  private float wallTurn(Painting p) {
    String side = p.getWallSide();
    if (side.equals("WEST")) {
      return HALF_PI;
    } else if (side.equals("EAST")) {
      return -HALF_PI;
    } else if (side.equals("SOUTH")) {
      return PI;
    } else {
      return 0.0f;
    }
  }

  // The artwork image `offset` units in front of the wall, plus its label
  // centered at labelY. Uses the engine's own textured-quad method, so the
  // image gets the same room-light tint as every other painting.
  private void drawArtworkImage(GalleryEngine engine, Painting p, PImage plaque, float y,
                                float w, float h, float offset, float labelY) {
    float turn = wallTurn(p);
    float nx = (float) Math.sin(turn);
    float nz = (float) Math.cos(turn);
    engine.drawTexturedQuad(p.getCanvasImage(), p.getX() + nx * offset, y, p.getZ() + nz * offset, w, h, turn);
    engine.drawTexturedQuad(plaque, p.getX() + nx * 0.6f, labelY, p.getZ() + nz * 0.6f, 128, 30, turn);
  }

  // Frame 1 (reference: cat picture): the work on a sheet of handmade paper,
  // laced with thick twine to four crooked branches that cross at the
  // corners, where they are lashed with several turns of rope plus an X wrap.
  // Hangs from a twine loop on a nail.
  private void drawBranchFrame(GalleryEngine engine, Painting p, PImage plaque, float y, float w, float h) {
    if (p == null) {
      return;
    }
    float pad = 10.0f;
    float radius = 5.5f;
    float stickX = w * 0.5f + pad + 9.0f + radius;
    float stickY = h * 0.5f + pad + 9.0f + radius;
    float backZ = radius;
    float frontZ = radius * 3.0f;
    // Branch ends: uprights at the back, cross pieces in front (overhanging)
    float leftTop = -stickY - 18.0f;
    float leftBottom = stickY + 18.0f;
    float rightTop = -stickY - 15.0f;
    float rightBottom = stickY + 21.0f;
    float topLeft = -stickX - 20.0f;
    float topRight = stickX + 16.0f;
    float bottomLeft = -stickX - 14.0f;
    float bottomRight = stickX + 22.0f;

    pushMatrix();
    translate(p.getX(), y, p.getZ());
    rotateY(wallTurn(p));
    noStroke();

    // Handmade paper sheet behind the image
    emissive(90, 88, 80);
    fill(234, 228, 210);
    pushMatrix();
    translate(0, 0, 0.4f);
    box(w + pad * 2.0f, h + pad * 2.0f, 0.8f);
    popMatrix();
    emissive(0, 0, 0);

    // Four crooked branches (seed 11-14 makes each one bend differently).
    // A little self-glow: the high sun barely lights their sides.
    emissive(52, 40, 28);
    drawBranch(-stickX, leftTop, -stickX, leftBottom, backZ, radius, 11, -1.0f, 0.0f);
    drawBranch(stickX, rightTop, stickX, rightBottom, backZ, radius, 12, 1.0f, 0.0f);
    drawBranch(topLeft, -stickY, topRight, -stickY, frontZ, radius, 13, 0.0f, -1.0f);
    drawBranch(bottomLeft, stickY, bottomRight, stickY, frontZ, radius, 14, 0.0f, 1.0f);

    // Rope lashing at each crossing (for-loop over the 4 corners)
    emissive(84, 74, 54);
    for (int corner = 0; corner < 4; corner++) {
      float cx = stickX;
      int upright = 12;
      float uTop = rightTop;
      float uBottom = rightBottom;
      if (corner % 2 == 0) {
        cx = -stickX;
        upright = 11;
        uTop = leftTop;
        uBottom = leftBottom;
      }
      float cy = stickY;
      int cross = 14;
      float cLeft = bottomLeft;
      float cRight = bottomRight;
      if (corner < 2) {
        cy = -stickY;
        cross = 13;
        cLeft = topLeft;
        cRight = topRight;
      }
      // Where the two (bent) branches really are at this corner
      float crossY = cy + branchBend(cross, (cx - cLeft) / (cRight - cLeft));
      float uprightX = cx - branchBend(upright, (cy - uTop) / (uBottom - uTop));
      drawLashing(uprightX, crossY, backZ, frontZ, radius, corner);
    }

    // Thick twine lacing from the paper's edge around the branches
    for (float t = -w * 0.5f - pad + 8.0f; t < w * 0.5f + pad - 4.0f; t += 16.0f) {
      float topY = -stickY + branchBend(13, (t + 4.0f - topLeft) / (topRight - topLeft));
      float bottomY = stickY + branchBend(14, (t + 4.0f - bottomLeft) / (bottomRight - bottomLeft));
      drawLace(t, -h * 0.5f - pad + 1.5f, t + 4.0f, topY, frontZ, radius, 0.0f, -1.0f);
      drawLace(t, h * 0.5f + pad - 1.5f, t + 4.0f, bottomY, frontZ, radius, 0.0f, 1.0f);
    }
    for (float t = -h * 0.5f - pad + 8.0f; t < h * 0.5f + pad - 4.0f; t += 16.0f) {
      float leftX = -stickX - branchBend(11, (t + 4.0f - leftTop) / (leftBottom - leftTop));
      float rightX = stickX - branchBend(12, (t + 4.0f - rightTop) / (rightBottom - rightTop));
      drawLace(-w * 0.5f - pad + 1.5f, t, leftX, t + 4.0f, backZ, radius, -1.0f, 0.0f);
      drawLace(w * 0.5f + pad - 1.5f, t, rightX, t + 4.0f, backZ, radius, 1.0f, 0.0f);
    }

    // Hanging twine up to a nail
    float nailY = -stickY - 46.0f;
    drawRope(-stickX + 6.0f, -stickY - radius, frontZ, 0, nailY, 1.5f, 1.1f);
    drawRope(stickX - 6.0f, -stickY - radius, frontZ, 0, nailY, 1.5f, 1.1f);
    noStroke();
    emissive(0, 0, 0);
    fill(90, 88, 84);
    pushMatrix();
    translate(0, nailY, 2.0f);
    box(3.5f, 3.5f, 4);
    popMatrix();
    popMatrix();

    drawArtworkImage(engine, p, plaque, y, w, h, 1.2f, y + stickY + radius + 24.0f);
  }

  // How far a branch bows sideways at position t (0 = start, 1 = end): one
  // gentle overall bend plus two smaller kinks, different for every seed.
  private float branchBend(int seed, float t) {
    float bow = (hash01(seed, 1) - 0.5f) * 9.0f * (float) Math.sin(PI * t);
    float kink = 1.8f * (float) Math.sin(TWO_PI * 1.6f * t + hash01(seed, 2) * 6.0f);
    float jitter = 0.9f * (float) Math.sin(TWO_PI * 4.3f * t + hash01(seed, 3) * 6.0f);
    return bow + kink + jitter;
  }

  // One crooked branch from (x1, y1) to (x2, y2), `z` in front of the wall.
  // Built from 12 short tubes that follow branchBend, get thinner toward the
  // tip, wobble in and out a little, change bark color, and swell at 2 knots.
  // Two short twig stubs point outward (outX, outY), and both ends show a
  // pale sawn cut.
  private void drawBranch(float x1, float y1, float x2, float y2, float z, float radius, int seed,
                          float outX, float outY) {
    int pieces = 12;
    float len = dist(x1, y1, x2, y2);
    float ux = (x2 - x1) / len;
    float uy = (y2 - y1) / len;
    float px = -uy;
    float py = ux;
    noStroke();
    for (int k = 0; k < pieces; k++) {
      float t0 = (float) k / pieces;
      float t1 = (float) (k + 1) / pieces;
      float b0 = branchBend(seed, t0);
      float b1 = branchBend(seed, t1);
      float z0 = z + (hash01(seed + 30, k) - 0.5f) * 1.4f;
      float z1 = z + (hash01(seed + 30, k + 1) - 0.5f) * 1.4f;
      float r0 = radius * (1.12f - 0.25f * t0) * (0.9f + 0.2f * hash01(seed + 50, k));
      float r1 = radius * (1.12f - 0.25f * t1) * (0.9f + 0.2f * hash01(seed + 50, k + 1));
      // Bark: dark brown with lighter, grayer patches
      int bark = lerpColor(color(78, 54, 34), color(122, 96, 70), hash01(seed + 90, k));
      if (hash01(seed + 70, k) > 0.75f) {
        bark = lerpColor(bark, color(132, 124, 108), 0.5f);
      }
      fill(bark);
      drawTube(x1 + ux * len * t0 + px * b0, y1 + uy * len * t0 + py * b0, z0,
               x1 + ux * len * t1 + px * b1, y1 + uy * len * t1 + py * b1, z1, r0, r1, 7);
      // Knots: a small dark bump growing out of the bark at two joints
      if (k == 3 || k == 8) {
        float side = 1.0f;
        if (hash01(seed + 20, k) > 0.5f) {
          side = -1.0f;
        }
        float kx = x1 + ux * len * t1 + px * b1;
        float ky = y1 + uy * len * t1 + py * b1;
        fill(70, 50, 32);
        drawTube(kx, ky, z1 + r1 * 0.3f, kx + px * side * r1 * 1.05f, ky + py * side * r1 * 1.05f, z1 + r1 * 0.75f,
                 r1 * 0.55f, r1 * 0.25f, 6);
      }
    }

    // Two twig stubs pointing away from the picture
    for (int twig = 0; twig < 2; twig++) {
      float t = 0.28f + 0.42f * twig + 0.08f * hash01(seed, 40 + twig);
      float b = branchBend(seed, t);
      float sx = x1 + ux * len * t + px * b;
      float sy = y1 + uy * len * t + py * b;
      float lean = (hash01(seed, 50 + twig) - 0.5f) * 1.2f;
      float twigLen = 9.0f + 6.0f * hash01(seed, 60 + twig);
      float dx = outX * 0.8f + ux * lean;
      float dy = outY * 0.8f + uy * lean;
      float dLen = (float) Math.sqrt(dx * dx + dy * dy);
      fill(96, 70, 46);
      drawTube(sx, sy, z, sx + dx / dLen * twigLen, sy + dy / dLen * twigLen, z + 1.5f, radius * 0.38f, radius * 0.16f, 5);
    }

    // Pale sawn ends
    fill(196, 160, 112);
    float bStart = branchBend(seed, 0.0f);
    float bEnd = branchBend(seed, 1.0f);
    drawDisc(x1 + px * bStart, y1 + py * bStart, z, -ux, -uy, 0.0f, radius * 1.1f);
    drawDisc(x2 + px * bEnd, y2 + py * bEnd, z, ux, uy, 0.0f, radius * 0.86f);
  }

  // Rope lashing where an upright branch (at x = ux, behind) meets a cross
  // branch (at y = cy, in front): 5 turns around each branch next to the
  // crossing, an X wrap over the joint, and a loose tail on the lower corners.
  private void drawLashing(float ux, float cy, float backZ, float frontZ, float radius, int corner) {
    float turnR = radius * 1.15f + 1.0f;
    for (int turn = -2; turn <= 2; turn++) {
      float off = turn * 2.5f + 0.4f * (hash01(corner, turn + 10) - 0.5f);
      // Turns around the cross branch (axis along x), on both sides of the joint
      drawRopeRing(ux - radius - 5.0f + off * 0.6f, cy, frontZ, turnR, true);
      drawRopeRing(ux + radius + 5.0f + off * 0.6f, cy, frontZ, turnR, true);
      // Turns around the upright branch (axis along y)
      drawRopeRing(ux, cy - radius - 8.0f + off * 0.6f, backZ, turnR, false);
      drawRopeRing(ux, cy + radius + 8.0f + off * 0.6f, backZ, turnR, false);
    }
    // X wrap over the crossing
    float frontFace = frontZ + turnR;
    drawRope(ux - 9.0f, cy - 9.0f, frontFace - 1.0f, ux + 9.0f, cy + 9.0f, frontFace - 1.0f, 1.3f);
    drawRope(ux + 9.0f, cy - 9.0f, frontFace - 0.6f, ux - 9.0f, cy + 9.0f, frontFace - 0.6f, 1.3f);
    // Knot and loose tail
    fill(176, 150, 104);
    pushMatrix();
    translate(ux + 2.0f, cy + 3.0f, frontFace);
    box(4.5f, 4.0f, 3.0f);
    popMatrix();
    if (corner >= 2) {
      float side = 1.0f;
      if (corner % 2 == 0) {
        side = -1.0f;
      }
      drawRope(ux + 2.0f, cy + 4.0f, frontFace, ux + 2.0f + side * 4.0f, cy + 14.0f, frontFace - 1.5f, 1.1f);
      drawRope(ux + 2.0f + side * 4.0f, cy + 14.0f, frontFace - 1.5f, ux + side * 3.0f, cy + 22.0f, frontFace - 3.0f, 1.0f);
    }
  }

  // One stitch of lacing: from the paper's edge (px, py) up over the front of
  // the branch whose centre is at (bx, by, bz), then down its outer side
  // (outX, outY points away from the picture) toward the wall.
  private void drawLace(float px, float py, float bx, float by, float bz, float radius, float outX, float outY) {
    float wrapR = radius + 0.9f;
    float frontX = bx - outX * wrapR * 0.35f;
    float frontY = by - outY * wrapR * 0.35f;
    float topX = bx + outX * wrapR * 0.55f;
    float topY = by + outY * wrapR * 0.55f;
    drawRope(px, py, 1.2f, frontX, frontY, bz + wrapR * 0.92f, 0.85f);
    drawRope(frontX, frontY, bz + wrapR * 0.92f, topX, topY, bz + wrapR * 0.8f, 0.85f);
    drawRope(topX, topY, bz + wrapR * 0.8f, bx + outX * wrapR, by + outY * wrapR, bz - wrapR * 0.2f, 0.85f);
  }

  // One turn of rope around a branch: a ring of 10 short rope pieces, around
  // the x axis (alongX = true, for a cross branch) or the y axis (upright).
  private void drawRopeRing(float cx, float cy, float cz, float ringR, boolean alongX) {
    for (int k = 0; k < 10; k++) {
      float a0 = TWO_PI * k / 10.0f;
      float a1 = TWO_PI * (k + 1) / 10.0f;
      if (alongX) {
        drawRope(cx, cy + (float) Math.cos(a0) * ringR, cz + (float) Math.sin(a0) * ringR,
                 cx, cy + (float) Math.cos(a1) * ringR, cz + (float) Math.sin(a1) * ringR, 1.15f);
      } else {
        drawRope(cx + (float) Math.cos(a0) * ringR, cy, cz + (float) Math.sin(a0) * ringR,
                 cx + (float) Math.cos(a1) * ringR, cy, cz + (float) Math.sin(a1) * ringR, 1.15f);
      }
    }
  }

  // A piece of twisted rope: short tube pieces in alternating light/dark
  // twine colors, so it reads as twisted strands.
  private void drawRope(float x1, float y1, float z1, float x2, float y2, float z2, float r) {
    float len = (float) Math.sqrt((x2 - x1) * (x2 - x1) + (y2 - y1) * (y2 - y1) + (z2 - z1) * (z2 - z1));
    int pieces = Math.max(1, Math.round(len / 2.4f));
    noStroke();
    for (int k = 0; k < pieces; k++) {
      float t0 = (float) k / pieces;
      float t1 = (float) (k + 1) / pieces;
      if (k % 2 == 0) {
        fill(218, 194, 144);
      } else {
        fill(178, 150, 104);
      }
      drawTube(lerp(x1, x2, t0), lerp(y1, y2, t0), lerp(z1, z2, t0),
               lerp(x1, x2, t1), lerp(y1, y2, t1), lerp(z1, z2, t1), r, r, 5);
    }
  }

  // A tube (open cylinder) from point 1 (radius r1) to point 2 (radius r2)
  // with `sides` flat sides and smooth normals, in the current fill color.
  private void drawTube(float x1, float y1, float z1, float x2, float y2, float z2, float r1, float r2, int sides) {
    float ax = x2 - x1;
    float ay = y2 - y1;
    float az = z2 - z1;
    float len = (float) Math.sqrt(ax * ax + ay * ay + az * az);
    if (len < 0.001f) {
      return;
    }
    ax = ax / len;
    ay = ay / len;
    az = az / len;
    // Helper direction: wall normal (0,0,1), unless the axis points along it
    float hx = 0.0f;
    float hy = 0.0f;
    float hz = 1.0f;
    if (Math.abs(az) > 0.9f) {
      hy = 1.0f;
      hz = 0.0f;
    }
    // side = axis x helper, other = axis x side
    float sx = ay * hz - az * hy;
    float sy = az * hx - ax * hz;
    float sz = ax * hy - ay * hx;
    float sLen = (float) Math.sqrt(sx * sx + sy * sy + sz * sz);
    sx = sx / sLen;
    sy = sy / sLen;
    sz = sz / sLen;
    float ox = ay * sz - az * sy;
    float oy = az * sx - ax * sz;
    float oz = ax * sy - ay * sx;

    beginShape(QUADS);
    for (int k = 0; k < sides; k++) {
      float c0 = (float) Math.cos(TWO_PI * k / sides);
      float s0 = (float) Math.sin(TWO_PI * k / sides);
      float c1 = (float) Math.cos(TWO_PI * (k + 1) / sides);
      float s1 = (float) Math.sin(TWO_PI * (k + 1) / sides);
      float n0x = sx * c0 + ox * s0;
      float n0y = sy * c0 + oy * s0;
      float n0z = sz * c0 + oz * s0;
      float n1x = sx * c1 + ox * s1;
      float n1y = sy * c1 + oy * s1;
      float n1z = sz * c1 + oz * s1;
      normal(n0x, n0y, n0z);
      vertex(x1 + n0x * r1, y1 + n0y * r1, z1 + n0z * r1);
      vertex(x2 + n0x * r2, y2 + n0y * r2, z2 + n0z * r2);
      normal(n1x, n1y, n1z);
      vertex(x2 + n1x * r2, y2 + n1y * r2, z2 + n1z * r2);
      vertex(x1 + n1x * r1, y1 + n1y * r1, z1 + n1z * r1);
    }
    endShape();
  }

  // A flat round cap (sawn branch end) centred at (cx, cy, cz), facing the
  // direction (dx, dy, dz) in the wall plane.
  private void drawDisc(float cx, float cy, float cz, float dx, float dy, float dz, float r) {
    // In-plane side direction (perpendicular to the facing) and the wall normal
    float sx = -dy;
    float sy = dx;
    beginShape(TRIANGLES);
    normal(dx, dy, dz);
    for (int k = 0; k < 8; k++) {
      float c0 = (float) Math.cos(TWO_PI * k / 8);
      float s0 = (float) Math.sin(TWO_PI * k / 8);
      float c1 = (float) Math.cos(TWO_PI * (k + 1) / 8);
      float s1 = (float) Math.sin(TWO_PI * (k + 1) / 8);
      vertex(cx, cy, cz);
      vertex(cx + sx * c0 * r, cy + sy * c0 * r, cz + s0 * r);
      vertex(cx + sx * c1 * r, cy + sy * c1 * r, cz + s1 * r);
    }
    endShape();
    // Growth rings: a darker inner circle
    fill(160, 124, 82);
    beginShape(TRIANGLES);
    normal(dx, dy, dz);
    for (int k = 0; k < 8; k++) {
      float c0 = (float) Math.cos(TWO_PI * k / 8);
      float s0 = (float) Math.sin(TWO_PI * k / 8);
      float c1 = (float) Math.cos(TWO_PI * (k + 1) / 8);
      float s1 = (float) Math.sin(TWO_PI * (k + 1) / 8);
      vertex(cx + dx * 0.05f, cy + dy * 0.05f, cz);
      vertex(cx + dx * 0.05f + sx * c0 * r * 0.45f, cy + dy * 0.05f + sy * c0 * r * 0.45f, cz + s0 * r * 0.45f);
      vertex(cx + dx * 0.05f + sx * c1 * r * 0.45f, cy + dy * 0.05f + sy * c1 * r * 0.45f, cz + s1 * r * 0.45f);
    }
    endShape();
  }

  // Frame 2 (reference: museum painting): a wide white mat standing out from
  // the wall around a slightly recessed image, a thin dark gap around the
  // image, and a narrow metal frame on the outside.
  private void drawMuseumFrame(GalleryEngine engine, Painting p, PImage plaque, float y, float w, float h) {
    if (p == null) {
      return;
    }
    float gap = 3.0f;
    float mat = 24.0f;
    float metal = 6.0f;
    float innerW = w + gap * 2.0f;
    float innerH = h + gap * 2.0f;
    float matW = innerW + mat * 2.0f;
    float matH = innerH + mat * 2.0f;

    pushMatrix();
    translate(p.getX(), y, p.getZ());
    rotateY(wallTurn(p));
    noStroke();

    // Dark gap board behind the image
    fill(62, 60, 56);
    pushMatrix();
    translate(0, 0, 0.3f);
    box(innerW, innerH, 0.6f);
    popMatrix();

    // White mat: 4 raised strips around the image (6 units deep).
    // Some self-glow, like the walls, so it reads white under the high sun.
    emissive(100, 98, 94);
    fill(238, 233, 222);
    drawFrameBorder(innerW, innerH, mat, 6.0f);

    // Metal outer frame (9 units deep, so it stands out past the mat)
    emissive(30, 31, 31);
    fill(110, 114, 112);
    drawFrameBorder(matW, matH, metal, 9.0f);
    emissive(0, 0, 0);
    popMatrix();

    drawArtworkImage(engine, p, plaque, y, w, h, 1.0f, y + matH * 0.5f + metal + 26.0f);
  }

  // Four boxes forming a border of `band` width around a holeW x holeH hole,
  // `depth` units out from the wall (in the frame's own coordinates).
  private void drawFrameBorder(float holeW, float holeH, float band, float depth) {
    float outerW = holeW + band * 2.0f;
    pushMatrix();
    translate(0, -(holeH + band) * 0.5f, depth * 0.5f);
    box(outerW, band, depth);
    popMatrix();
    pushMatrix();
    translate(0, (holeH + band) * 0.5f, depth * 0.5f);
    box(outerW, band, depth);
    popMatrix();
    pushMatrix();
    translate(-(holeW + band) * 0.5f, 0, depth * 0.5f);
    box(band, holeH, depth);
    popMatrix();
    pushMatrix();
    translate((holeW + band) * 0.5f, 0, depth * 0.5f);
    box(band, holeH, depth);
    popMatrix();
  }

  // Frame 3 (reference: blue exhibition): the work floats between two clear
  // acrylic plates with blue-tinted edges, held off the wall by 4 metal
  // standoffs, casting a soft shadow on the wall. Transparent parts are drawn
  // after the image so the image shows through them.
  private void drawAcrylicFrame(GalleryEngine engine, Painting p, PImage plaque, float y, float w, float h) {
    if (p == null) {
      return;
    }
    float margin = 14.0f;
    float plateW = w + margin * 2.0f;
    float plateH = h + margin * 2.0f;
    float turn = wallTurn(p);

    pushMatrix();
    translate(p.getX(), y, p.getZ());
    rotateY(turn);
    noStroke();

    // Soft shadow on the wall, a little below and to the right
    fill(60, 62, 66, 55);
    pushMatrix();
    translate(5.0f, 7.0f, 0.3f);
    box(plateW, plateH, 0.2f);
    popMatrix();

    // 4 metal standoffs (for-loop over the corners)
    fill(206, 208, 212);
    for (int corner = 0; corner < 4; corner++) {
      float cx = plateW * 0.5f - 9.0f;
      if (corner % 2 == 0) {
        cx = -cx;
      }
      float cy = plateH * 0.5f - 9.0f;
      if (corner < 2) {
        cy = -cy;
      }
      pushMatrix();
      translate(cx, cy, 4.2f);
      box(5, 5, 8.4f);
      popMatrix();
      pushMatrix();
      translate(cx, cy, 8.0f);
      box(7.5f, 7.5f, 1.2f);
      popMatrix();
    }

    // Back plate (clear)
    fill(205, 228, 240, 28);
    pushMatrix();
    translate(0, 0, 4.6f);
    box(plateW, plateH, 1.2f);
    popMatrix();
    popMatrix();

    drawArtworkImage(engine, p, plaque, y, w, h, 5.6f, y + plateH * 0.5f + 30.0f);

    pushMatrix();
    translate(p.getX(), y, p.getZ());
    rotateY(turn);
    noStroke();
    // Front plate (clear) and its blue edges
    fill(215, 235, 246, 32);
    pushMatrix();
    translate(0, 0, 6.6f);
    box(plateW, plateH, 1.6f);
    popMatrix();
    fill(110, 165, 212, 200);
    float edgeZ = 5.7f;
    float edgeDepth = 3.4f;
    pushMatrix();
    translate(0, -plateH * 0.5f, edgeZ);
    box(plateW, 1.6f, edgeDepth);
    popMatrix();
    pushMatrix();
    translate(0, plateH * 0.5f, edgeZ);
    box(plateW, 1.6f, edgeDepth);
    popMatrix();
    pushMatrix();
    translate(-plateW * 0.5f, 0, edgeZ);
    box(1.6f, plateH, edgeDepth);
    popMatrix();
    pushMatrix();
    translate(plateW * 0.5f, 0, edgeZ);
    box(1.6f, plateH, edgeDepth);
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
