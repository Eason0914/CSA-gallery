// ============================================================================
// Painting.pde — AP CSA Unit 3 (Class Creation) + Unit 1 (Math & String)
// ============================================================================
// STUDENT GUIDE:
// Each Painting object represents one artwork curated by your AP 2D Art
// partner. It encapsulates the painting's 3D position on the wall, its dimensions,
// its loaded PImage texture, and its AP 2D Art FFCC analysis.
// ============================================================================

class Painting {
  // --- [AP CSA UNIT 3: Class Creation] Private Instance Variables (Encapsulation) ---
  private String title;
  private String artist;
  private String yearAndMedium;
  private String formAndContent;     // AP 2D Art: Form & Content
  private String historicalContext;  // AP 2D Art: Function & Context

  // Wall placement & dimensions in 3D space
  private String wallSide;           // "NORTH", "SOUTH", "EAST", or "WEST"
  private float x;
  private float y;
  private float z;
  private float frameWidth;
  private float frameHeight;
  private boolean isCircularTondo;

  // Image texture loaded from the data/ folder (or auto-generated sample)
  private PImage canvasImage;
  private PImage plaqueImage;
  private PImage exhibitPlacard;
  private float placardSide;
  private boolean organicFrame;

  // --- [AP CSA UNIT 3: Class Creation] Constructor ---
  public Painting(
      GalleryEngine engine,
      String title,
      String artist,
      String yearAndMedium,
      String imageFileName,
      String wallSide,
      float x,
      float y,
      float z,
      float frameWidth,
      float frameHeight,
      boolean isCircularTondo,
      String formAndContent,
      String historicalContext) {

    this(title, artist, yearAndMedium, wallSide, x, y, z, frameWidth, frameHeight,
         isCircularTondo, formAndContent, historicalContext);
    canvasImage = engine.loadOrCreateArtwork(imageFileName, title);
    plaqueImage = engine.createWallPlaqueTexture(title, artist, yearAndMedium);
  }

  public Painting(GalleryEngine engine, ExhibitInfo info, String wallSide,
      float x, float y, float z, float maxWidth, float maxHeight,
      float placardSide, boolean organicFrame) {
    this(info.getTitle(), info.getArtist(), info.getMedium(), wallSide, x, y, z,
         maxWidth, maxHeight, false, info.getForm(), info.getContext());
    this.placardSide = placardSide;
    this.organicFrame = organicFrame;
    canvasImage = engine.loadExhibitImage(info.getAsset());
    if (canvasImage != null) {
      float scale = min(maxWidth / canvasImage.width, maxHeight / canvasImage.height);
      frameWidth = canvasImage.width * scale;
      frameHeight = canvasImage.height * scale;
    }
    exhibitPlacard = info.makePlacard(engine, canvasImage != null ? "墙面作品" : "待布展");
  }

  private Painting(String title, String artist, String yearAndMedium, String wallSide,
      float x, float y, float z, float frameWidth, float frameHeight,
      boolean isCircularTondo, String formAndContent, String historicalContext) {
    this.title = title;
    this.artist = artist;
    this.yearAndMedium = yearAndMedium;
    this.wallSide = wallSide;
    this.x = x;
    this.y = y;
    this.z = z;
    this.frameWidth = frameWidth;
    this.frameHeight = frameHeight;
    this.isCircularTondo = isCircularTondo;
    this.formAndContent = formAndContent;
    this.historicalContext = historicalContext;

  }

  // --- [AP CSA UNIT 1] Using the Math class (Math.sqrt and Math.pow) ---
  // Calculates the horizontal 2D floor distance between the visitor and this painting.
  public float distanceToVisitor(float visitorX, float visitorZ) {
    double dx = this.x - visitorX;
    double dz = this.z - visitorZ;
    return (float) Math.sqrt(Math.pow(dx, 2) + Math.pow(dz, 2));
  }

  // --- [AP CSA UNIT 2] Boolean Expressions & Return Values ---
  // Returns true if the visitor is standing within viewing distance (250 units).
  public boolean isVisitorNear(float visitorX, float visitorZ) {
    float distance = distanceToVisitor(visitorX, visitorZ);
    return distance < 250.0f;
  }

  // --- [AP CSA UNIT 1] Using String Methods (toUpperCase, indexOf, substring) ---
  // Returns a formatted museum header string for the Curator HUD.
  public String getFormattedHeader() {
    String upperTitle = this.title.toUpperCase();
    String credit = (artist == null || artist.isEmpty()) ? yearAndMedium : artist + " (" + yearAndMedium + ")";
    return upperTitle + "  |  " + credit;
  }

  // --- [AP CSA UNIT 3] Instance Method: Display Painting on Wall ---
  public void display(GalleryEngine engine) {
    if (exhibitPlacard != null) {
      displayExhibit(engine);
      return;
    }
    engine.drawFramedPaintingOnWall(
      this.canvasImage,
      this.plaqueImage,
      this.wallSide,
      this.x,
      this.y,
      this.z,
      this.frameWidth,
      this.frameHeight,
      this.isCircularTondo
    );
  }

  private void displayExhibit(GalleryEngine engine) {
    float rotation = 0;
    if (wallSide.equals("SOUTH")) rotation = PI;
    else if (wallSide.equals("WEST")) rotation = HALF_PI;
    else if (wallSide.equals("EAST")) rotation = -HALF_PI;

    pushMatrix();
    pushStyle();
    translate(x, y, z);
    rotateY(rotation);
    noStroke();
    fill(organicFrame ? color(73, 52, 35) : color(60, 74, 61));
    if (canvasImage == null) {
      noFill();
      stroke(117, 129, 109);
      strokeWeight(1.25f);
      rect(-frameWidth / 2, -frameHeight / 2, frameWidth, frameHeight);
      noStroke();
    } else {
      box(frameWidth + 14, frameHeight + 14, 8);
      engine.drawTexturedQuad(canvasImage, 0, 0, 4.6f, frameWidth, frameHeight, 0);
      if (organicFrame) drawOrganicFrame();
    }

    float cardX = placardSide * (frameWidth / 2 + 64);
    fill(53, 62, 49);
    pushMatrix();
    translate(cardX, 3, 1);
    box(106, 106, 5);
    popMatrix();
    engine.drawTexturedQuad(exhibitPlacard, cardX, 3, 4.6f, 102, 102, 0);
    popStyle();
    popMatrix();
  }

  private void drawOrganicFrame() {
    float hw = frameWidth / 2;
    float hh = frameHeight / 2;
    stroke(89, 64, 39);
    strokeWeight(6);
    line(-hw - 9, -hh - 17, 9, -hw - 2, hh + 11, 8);
    line(hw + 8, -hh - 9, 8, hw + 1, hh + 16, 9);
    line(-hw - 13, -hh - 3, 8, hw + 12, -hh - 6, 10);
    line(-hw - 15, hh + 6, 8, hw + 11, hh + 1, 9);
    strokeWeight(3);
    line(-hw - 7, -hh + 19, 9, -hw - 23, -hh - 11, 12);
    line(hw + 4, hh - 23, 8, hw + 21, hh - 44, 12);
    line(-hw - 4, hh - 13, 9, -hw - 21, hh + 9, 14);

    // Continue the painted lower-left seam into the room.
    float previousX = -hw * 0.42f;
    float previousY = hh * 0.22f;
    float previousZ = 6;
    for (int leaf = 1; leaf <= 16; leaf++) {
      float t = leaf / 16.0f;
      float lx = -hw * 0.42f - t * 14 + sin(t * 9) * 7;
      float ly = hh * 0.22f + t * (hh * 0.78f + 43);
      float lz = 6 + 18 * t;
      stroke(65, 82, 36);
      strokeWeight(2);
      line(previousX, previousY, previousZ, lx, ly, lz);
      drawLeaf(lx, ly, lz, leaf);
      previousX = lx;
      previousY = ly;
      previousZ = lz;
    }
    for (int leaf = 0; leaf < 13; leaf++) {
      drawLeaf(-hw + 2 + leaf * 4, hh + sin(leaf * 1.8f) * 4, 10, leaf);
    }
  }

  private void drawLeaf(float x, float y, float z, int leaf) {
    pushMatrix();
    translate(x, y, z);
    rotateZ(leaf % 2 == 0 ? 0.65f : -0.65f);
    rotateY(leaf % 2 == 0 ? 0.4f : -0.5f);
    noStroke();
    fill(84 + leaf % 3 * 15, 108 + leaf % 3 * 10, 49);
    beginShape(TRIANGLES);
    vertex(0, 3, 0);
    vertex(-3, -2, 1);
    vertex(0, -8, 0);
    vertex(0, 3, 0);
    vertex(0, -8, 0);
    vertex(4, -3, 2);
    endShape();
    popMatrix();
  }

  // --- [AP CSA UNIT 3] Accessor (Getter) Methods ---
  public String getTitle() {
    return this.title;
  }

  public String getArtist() {
    return this.artist;
  }

  public String getYearAndMedium() {
    return this.yearAndMedium;
  }

  public String getFormAndContent() {
    return this.formAndContent;
  }

  public String getHistoricalContext() {
    return this.historicalContext;
  }

  public String getWallSide() {
    return this.wallSide;
  }

  public float getX() {
    return this.x;
  }

  public float getZ() {
    return this.z;
  }

  public PImage getCanvasImage() {
    return this.canvasImage;
  }
}
