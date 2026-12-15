// ============================================================================
// Statue.pde — AP CSA Unit 3 (Class Creation) + 3D Floor Sculpture Placement
// ============================================================================
// STUDENT GUIDE:
// Each Statue object represents a 3D sculpture or classical vessel placed on
// the gallery floor at coordinates (x, z).
// - Supports loading 3D .obj models from data/ (e.g., "statue.obj", "vase.obj")
//   OR built-in Renaissance marble styles ("VENUS_MARBLE", "MEDICI_BUST", "URN").
// - Supports pedestal types: "BLOCK", "ROTATING" (twisted column), or "COLUMN".
// - Includes collidesWithVisitor(nextX, nextZ) so visitors cannot walk through
//   the pedestal, and isVisitorNear(camX, camZ) to show the AP 2D Art HUD!
// ============================================================================

class Statue {
  // --- [AP CSA UNIT 3: Class Creation] Private Instance Variables ---
  private String title;
  private String sculptor;
  private String yearAndMedium;
  private String modelOrStyle;      // "statue.obj", "vase.obj", "VENUS_MARBLE", "MEDICI_BUST"
  private String pedestalType;      // "BLOCK", "ROTATING", or "COLUMN"
  private float x;                  // Floor X coordinate (room center is 0)
  private float z;                  // Floor Z coordinate (room center is 0)
  private float rotatingSpeed;      // Degrees per second (0 = stationary)
  private float collisionRadius;    // Floor collision radius around pedestal
  private String formAndContent;    // AP 2D Art: Form & Content
  private String historicalContext; // AP 2D Art: Function & Context

  private PShape objModel;
  private float modelScale = 45.0f;
  private float modelCenterX = 0.0f;
  private float modelCenterY = 0.0f;
  private float modelCenterZ = 0.0f;
  private float modelHalfHeight = 50.0f;
  private PImage plaqueImage;
  private PImage previewImage;
  private PImage exhibitPlacard;
  private PImage floorPreview;
  private float placardX;
  private float placardZ;

  // --- [AP CSA UNIT 3: Class Creation] Constructor 1: Full Statue Constructor ---
  public Statue(
      GalleryEngine engine,
      String title,
      String sculptor,
      String yearAndMedium,
      String modelOrStyle,
      float x,
      float z,
      String pedestalType,
      float rotatingSpeed,
      String formAndContent,
      String historicalContext) {

    this.title = title;
    this.sculptor = sculptor;
    this.yearAndMedium = yearAndMedium;
    this.modelOrStyle = modelOrStyle;
    this.x = x;
    this.z = z;
    this.pedestalType = pedestalType;
    this.rotatingSpeed = rotatingSpeed;
    this.collisionRadius = 72.0f;
    this.formAndContent = formAndContent;
    this.historicalContext = historicalContext;

    if (engine != null) {
      this.plaqueImage = engine.createWallPlaqueTexture(title, sculptor, yearAndMedium);
      this.previewImage = engine.createStatuePreviewThumbnail(title, sculptor, modelOrStyle);
      if (modelOrStyle != null && modelOrStyle.toLowerCase().endsWith(".obj")) {
        engine.loadNormalizedObjStatue(this, modelOrStyle);
      }
    }
  }

  // --- [AP CSA UNIT 3: Class Creation] Constructor 2: Overloaded Constructor (Defaults to BLOCK & 30 deg/s) ---
  public Statue(
      GalleryEngine engine,
      String title,
      String sculptor,
      String yearAndMedium,
      String modelOrStyle,
      float x,
      float z,
      String formAndContent,
      String historicalContext) {
    this(engine, title, sculptor, yearAndMedium, modelOrStyle, x, z, "BLOCK", 30.0f, formAndContent, historicalContext);
  }

  public Statue(GalleryEngine engine, ExhibitInfo info, float x, float z, float rotatingSpeed) {
    this(engine, info.getTitle(), info.getArtist(), info.getMedium(),
         info.getAsset().isEmpty() ? "EMPTY_EXHIBIT" : info.getAsset(),
         x, z, "BLOCK", rotatingSpeed, info.getForm(), info.getContext());
    floorPreview = engine.loadExhibitImage(info.getPreview());
    String status = "待布展";
    if (objModel != null || isProceduralStyle()) status = "地面立体作品";
    else if (floorPreview != null) status = "服装四视图 · 3D 模型待补";
    else if (!info.getAsset().isEmpty()) status = "3D 模型待补";

    if (floorPreview != null) previewImage = floorPreview;
    else if (objModel == null && !isProceduralStyle()) previewImage = null;
    exhibitPlacard = info.makePlacard(engine, status);
    plaqueImage = null;
    placardX = x + (x < 0 ? -96 : 96);
    placardZ = z + 150;
  }

  private boolean isProceduralStyle() {
    return "VENUS_MARBLE".equalsIgnoreCase(modelOrStyle)
        || "MEDICI_BUST".equalsIgnoreCase(modelOrStyle)
        || "PORPHYRY_URN".equalsIgnoreCase(modelOrStyle)
        || "URN".equalsIgnoreCase(modelOrStyle);
  }

  public boolean shouldDrawProceduralModel() {
    return exhibitPlacard == null || isProceduralStyle();
  }

  public boolean usesCourtyardPedestal() {
    return exhibitPlacard != null;
  }

  // --- [AP CSA UNIT 1] Using Math.sqrt and Math.pow ---
  // Calculates the horizontal 2D floor distance between the visitor and this statue pedestal.
  public float distanceToVisitor(float visitorX, float visitorZ) {
    double dx = this.x - visitorX;
    double dz = this.z - visitorZ;
    return (float) Math.sqrt(Math.pow(dx, 2) + Math.pow(dz, 2));
  }

  // --- [AP CSA UNIT 2] Boolean Return: Proximity Check for Curator HUD ---
  public boolean isVisitorNear(float visitorX, float visitorZ) {
    return distanceToVisitor(visitorX, visitorZ) < 195.0f;
  }

  // --- [AP CSA UNIT 2] Boolean Return: Pedestal Collision Check ---
  // Returns true if (nextX, nextZ) is too close to the statue pedestal!
  public boolean collidesWithVisitor(float nextX, float nextZ) {
    boolean hitsPedestal = distanceToVisitor(nextX, nextZ) < collisionRadius;
    float dx = nextX - placardX;
    float dz = nextZ - placardZ;
    boolean hitsPlacard = exhibitPlacard != null && dx * dx + dz * dz < 55 * 55;
    return hitsPedestal || hitsPlacard;
  }

  // --- [AP CSA UNIT 1] String Formatting for Curator HUD ---
  public String getFormattedHeader() {
    String credit = (sculptor == null || sculptor.isEmpty()) ? yearAndMedium : sculptor + " (" + yearAndMedium + ")";
    return "[3D STATUE] " + title.toUpperCase() + "  |  " + credit;
  }

  // --- [AP CSA UNIT 3] Display Statue & Pedestal in 3D ---
  public void display(GalleryEngine engine) {
    if (engine == null) return;
    engine.drawStatueOnPedestal(this);
    if (exhibitPlacard != null) displayExhibit(engine);
  }

  private void displayExhibit(GalleryEngine engine) {
    pushStyle();
    noStroke();

    // Low slanted clear-acrylic label stand matching Room 2's drawIntroStand
    float w = 96.0f;
    float h = 104.0f;
    float topY = 58.0f;
    pushMatrix();
    translate(placardX, 0.0f, placardZ);
    fill(68, 70, 74);
    pushMatrix(); translate(0, 128.0f, 0); box(86, 4, 34); popMatrix();
    float legTop = topY + 10.0f;
    pushMatrix(); translate(-34.0f, (legTop + 128.0f) * 0.5f, 0); box(4, 128.0f - legTop, 4); popMatrix();
    pushMatrix(); translate(34.0f, (legTop + 128.0f) * 0.5f, 0); box(4, 128.0f - legTop, 4); popMatrix();

    translate(0, topY, 0);
    rotateX(radians(58.0f));
    emissive(36, 34, 36);
    fill(228, 224, 218);
    pushMatrix(); translate(0, 0, -2.0f); box(w + 6.0f, h + 6.0f, 3.0f); popMatrix();
    emissive(0, 0, 0);

    // 4 metal standoffs
    fill(192, 196, 200);
    for (int corner = 0; corner < 4; corner++) {
      float cx = (corner % 2 == 0) ? -(w * 0.5f - 5.0f) : (w * 0.5f - 5.0f);
      float cy = (corner < 2) ? -(h * 0.5f - 5.0f) : (h * 0.5f - 5.0f);
      pushMatrix(); translate(cx, cy, 1.5f); box(2.4f, 2.4f, 4.0f); popMatrix();
    }

    engine.drawTexturedQuad(exhibitPlacard, 0, 0, 2.2f, w, h, 0.0f);

    // Clear acrylic front plate + pale edges + screw caps
    noStroke();
    emissive(50, 52, 54);
    fill(236, 242, 242, 14);
    pushMatrix(); translate(0, 0, 2.8f); box(w, h, 1.0f); popMatrix();
    fill(204, 220, 222, 150);
    pushMatrix(); translate(0, -h * 0.5f, 2.8f); box(w, 0.8f, 1.2f); popMatrix();
    pushMatrix(); translate(0, h * 0.5f, 2.8f); box(w, 0.8f, 1.2f); popMatrix();
    pushMatrix(); translate(-w * 0.5f, 0, 2.8f); box(0.8f, h, 1.2f); popMatrix();
    pushMatrix(); translate(w * 0.5f, 0, 2.8f); box(0.8f, h, 1.2f); popMatrix();
    fill(170, 174, 178);
    for (int corner = 0; corner < 4; corner++) {
      float cx = (corner % 2 == 0) ? -(w * 0.5f - 5.0f) : (w * 0.5f - 5.0f);
      float cy = (corner < 2) ? -(h * 0.5f - 5.0f) : (h * 0.5f - 5.0f);
      pushMatrix(); translate(cx, cy, 3.6f); box(3.2f, 3.2f, 0.8f); popMatrix();
    }
    emissive(0, 0, 0);
    popMatrix();
    engine.restoreRoomLighting();

    if (objModel == null && floorPreview != null && !isProceduralStyle()) {
      float scale = min(130.0f / floorPreview.width, 110.0f / floorPreview.height);
      float pw = floorPreview.width * scale;
      float ph = floorPreview.height * scale;
      float py = 43 - (ph + 8) / 2;
      pushMatrix();
      translate(x, py, z);
      fill(116, 120, 118);
      box(pw + 8, ph + 8, 7);
      popMatrix();
      engine.drawTexturedQuad(floorPreview, x, py, z + 4, pw, ph, 0);
      engine.drawTexturedQuad(floorPreview, x, py, z - 4, pw, ph, PI);
    }
    popStyle();
  }

  // Package helper called by GalleryEngine when normalizing an OBJ mesh
  public void setNormalizedModel(PShape shape, float cx, float cy, float cz, float scale, float halfH) {
    this.objModel = shape;
    this.modelCenterX = cx;
    this.modelCenterY = cy;
    this.modelCenterZ = cz;
    this.modelScale = scale;
    this.modelHalfHeight = halfH;
  }

  // --- [AP CSA UNIT 3] Accessor (Getter) Methods ---
  public String getTitle() { return this.title; }
  public String getSculptor() { return this.sculptor; }
  public String getYearAndMedium() { return this.yearAndMedium; }
  public String getModelOrStyle() { return this.modelOrStyle; }
  public String getPedestalType() { return this.pedestalType; }
  public float getX() { return this.x; }
  public float getZ() { return this.z; }
  public float getRotatingSpeed() { return this.rotatingSpeed; }
  public float getCollisionRadius() { return this.collisionRadius; }
  public String getFormAndContent() { return this.formAndContent; }
  public String getHistoricalContext() { return this.historicalContext; }
  public PShape getObjModel() { return this.objModel; }
  public float getModelScale() { return this.modelScale; }
  public float getModelCenterX() { return this.modelCenterX; }
  public float getModelCenterY() { return this.modelCenterY; }
  public float getModelCenterZ() { return this.modelCenterZ; }
  public float getModelHalfHeight() { return this.modelHalfHeight; }
  public PImage getPlaqueImage() { return this.plaqueImage; }
  public PImage getPreviewImage() { return this.previewImage; }
}
