// ============================================================================
// Room2_StudentTemplate.pde — Team new Gallery() Curated Room (AP CSA Units 1-3)
// Theme: Sala II — Team new Gallery() (Skeleton & Placeholder Layout Ready)
// ============================================================================
// AP CSA UNITS 1-3 COMPLIANCE (NO UNIT 4 ARRAYS / ARRAYLISTS):
// - Unit 1: Primitives, Math, String, calling object methods
// - Unit 2: for-loops (ceiling beams & floor medallions), if/else-if/else
//           proximity selection, compound booleans (&&, ||, !) for collision
// - Unit 3: Private encapsulation, composition (4 Paintings, 2 Statues,
//           1 GalleryLight), full & overloaded Statue constructors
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

  // === STUDENT TODO 2 (AP CSA Unit 3: Constructor & Overloading) ===
  public Room2_StudentTemplate(GalleryEngine engine) {
    this.roomTitle = "Sala II: Team new Gallery() — Curatorial Preview";
    this.curatorNames = "Curated by: Team new Gallery() (Eason & AP 2D Art)";

    // Presets: "WARM_MUSEUM", "NATURAL_DAYLIGHT", "DRAMATIC_CHIAROSCURO", "SOFT_CONSERVATION"
    this.roomLight = new GalleryLight(
      "Natural Skylight Daylight",
      "NATURAL_DAYLIGHT",
      0.88f
    );

    // TODO 2A: 4 Wall Painting objects in canonical slots matching the room minimap.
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
      "FORM & CONTENT: Placeholder 3:2 landscape canvas mounted on the West wall at (-492, -15, 0) to verify framing, lighting exposure, and sightlines.",
      "CONTEXT: Team new Gallery() Day 2 architectural skeleton. Will be replaced once our AP 2D Art teammates deliver final artwork files and FFCC text."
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
      "FORM & CONTENT: Placeholder 3:2 landscape canvas mounted on the East wall at (+492, -15, 0), balancing the West centerpiece across the gallery hall.",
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
      "FORM & CONTENT: Placeholder 4:5 vertical portrait canvas on the North-West wing at (-295, -20, -592), leaving the North doorway slot completely clear.",
      "CONTEXT: Positioned at y = -20 with height 200 so the lower brass wall plaque stays cleanly above the floor plane at y = +130."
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
      "FORM & CONTENT: Placeholder 3:2 canvas on the North-East wing at (+295, -10, -592), framed safely between the North archway and East corner pilaster.",
      "CONTEXT: All team assets live under data/new_gallery/ to prevent filename collisions when all class rooms are merged for exhibition day."
    );

    // TODO 2B: 2 Floor Statue objects placed symmetrically at x = +/-210, z = -140.
    // Keeps center walkway X in [-100, +100] unobstructed and avoids painting HUD overlap.
    // Uses Full 11-parameter Statue constructor (custom COLUMN pedestal & 20 deg/s rotation):
    this.westFloorStatue = new Statue(
      engine,
      "West Sculpture Preview",
      "Team new Gallery()",
      "2026, Built-in Marble Placeholder",
      "MEDICI_BUST",
      -210.0f, -140.0f,
      "COLUMN",
      20.0f,
      "FORM & CONTENT: Built-in portrait bust mounted on a classical COLUMN pedestal rotating clockwise at 20 deg/s, testing 3D floor collision and HUD triggers.",
      "CONTEXT: Placeholder sculpture using the full 11-argument Statue constructor. Ready to swap for a curated .obj scan (<= 50k faces) or marble style."
    );

    // Uses Overloaded 9-parameter Statue constructor (chains via this(...) -> BLOCK & 30 deg/s):
    this.eastFloorStatue = new Statue(
      engine,
      "East Sculpture Preview",
      "Team new Gallery()",
      "2026, Built-in Porphyry Placeholder",
      "PORPHYRY_URN",
      210.0f, -140.0f,
      "FORM & CONTENT: Built-in ceremonial porphyry urn on a default BLOCK pedestal rotating at 30 deg/s, mirroring the West statue across the central aisle.",
      "CONTEXT: Demonstrates AP CSA Unit 3 constructor overloading by invoking the 9-argument Statue constructor with default pedestal and rotation values."
    );
  }

  // === STUDENT TODO 3 (AP CSA Unit 2: Loops & Unit 3: Method Calls) ===
  public void display(GalleryEngine engine) {
    if (this.roomLight != null) {
      this.roomLight.display(engine);
    }

    // Standard gallery walls with South archway open to Room 1
    engine.drawStandardRoomWalls(false, true);

    // TODO 3A (AP CSA Unit 2: for-loop): Draw 9 ceiling beams spaced every 140 units
    for (int zPos = -560; zPos <= 560; zPos += 140) {
      engine.drawCeilingBeam(zPos);
    }

    // TODO 3B (AP CSA Unit 2: for-loop): Draw central floor inlay medallions along the walkway
    for (int zTile = -360; zTile <= 360; zTile += 240) {
      engine.drawFloorMedallion(0, zTile);
    }

    // Display all 4 Wall Paintings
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
