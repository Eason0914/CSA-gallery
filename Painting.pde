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
  private String frameStyle = "MUSEUM";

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
    this(engine, info, wallSide, x, y, z, maxWidth, maxHeight, placardSide,
         organicFrame ? "BRANCH" : "MUSEUM");
  }

  public Painting(GalleryEngine engine, ExhibitInfo info, String wallSide,
      float x, float y, float z, float maxWidth, float maxHeight,
      float placardSide, String frameStyle) {
    this(info.getTitle(), info.getArtist(), info.getMedium(), wallSide, x, y, z,
         maxWidth, maxHeight, false, info.getForm(), info.getContext());
    this.placardSide = placardSide;
    this.frameStyle = (frameStyle == null) ? "MUSEUM" : frameStyle;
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
    float rotation = 0.0f;
    if (wallSide.equals("SOUTH")) rotation = PI;
    else if (wallSide.equals("WEST")) rotation = HALF_PI;
    else if (wallSide.equals("EAST")) rotation = -HALF_PI;

    float nx = sin(rotation);
    float nz = cos(rotation);
    float rightX = cos(rotation);
    float rightZ = -sin(rotation);

    float frameOuterHalfW;
    if (canvasImage == null) {
      pushMatrix();
      pushStyle();
      translate(x, y, z);
      rotateY(rotation);
      noFill();
      stroke(148, 152, 146);
      strokeWeight(1.25f);
      rect(-frameWidth / 2, -frameHeight / 2, frameWidth, frameHeight);
      popStyle();
      popMatrix();
      frameOuterHalfW = frameWidth * 0.5f + 16.0f;
    } else if ("BRANCH".equals(frameStyle)) {
      drawBranchExhibitFrame(engine, rotation, nx, nz);
      frameOuterHalfW = frameWidth * 0.5f + 46.0f;
    } else if ("ACRYLIC".equals(frameStyle)) {
      drawAcrylicExhibitFrame(engine, rotation, nx, nz);
      frameOuterHalfW = frameWidth * 0.5f + 20.0f;
    } else {
      drawMuseumExhibitFrame(engine, rotation, nx, nz);
      frameOuterHalfW = frameWidth * 0.5f + 36.0f;
    }

    // Clear acrylic wall intro label beside the frame (matching Room 2's drawWallIntro)
    float labelW = 92.0f;
    float labelH = 104.0f;
    float cardOffset = placardSide * (frameOuterHalfW + 14.0f + labelW * 0.5f);
    float lx = x + rightX * cardOffset;
    float ly = y + 12.0f;
    float lz = z + rightZ * cardOffset;

    pushMatrix();
    pushStyle();
    translate(lx, ly, lz);
    rotateY(rotation);
    noStroke();
    drawExhibitStandoffs(labelW, labelH);
    popStyle();
    popMatrix();

    engine.drawTexturedQuad(exhibitPlacard, lx + nx * 3.4f, ly, lz + nz * 3.4f, labelW, labelH, rotation);

    pushMatrix();
    pushStyle();
    translate(lx, ly, lz);
    rotateY(rotation);
    noStroke();
    drawExhibitAcrylicPlate(labelW, labelH, 4.0f);
    popStyle();
    popMatrix();
  }

  // ---- Museum metal + raised white mat frame (matching Room 2's drawMuseumFrame) ----
  private void drawMuseumExhibitFrame(GalleryEngine engine, float rotation, float nx, float nz) {
    float gap = 3.0f;
    float mat = 22.0f;
    float metal = 6.0f;
    float innerW = frameWidth + gap * 2.0f;
    float innerH = frameHeight + gap * 2.0f;
    float matW = innerW + mat * 2.0f;
    float matH = innerH + mat * 2.0f;

    pushMatrix();
    pushStyle();
    translate(x, y, z);
    rotateY(rotation);
    noStroke();
    fill(58, 58, 56);
    exhibitBoxAt(0, 0, 0.3f, innerW, innerH, 0.6f);
    emissive(34, 32, 34);
    fill(228, 224, 216);
    drawExhibitBorder(innerW, innerH, mat, 6.0f);
    emissive(16, 17, 18);
    fill(108, 112, 112);
    drawExhibitBorder(matW, matH, metal, 9.0f);
    emissive(0, 0, 0);
    popStyle();
    popMatrix();

    engine.drawTexturedQuad(canvasImage, x + nx * 1.1f, y, z + nz * 1.1f, frameWidth, frameHeight, rotation);
  }

  // ---- Clear acrylic floating frame + standoffs (matching Room 2's drawAcrylicFrame) ----
  private void drawAcrylicExhibitFrame(GalleryEngine engine, float rotation, float nx, float nz) {
    float margin = 14.0f;
    float plateW = frameWidth + margin * 2.0f;
    float plateH = frameHeight + margin * 2.0f;

    pushMatrix();
    pushStyle();
    translate(x, y, z);
    rotateY(rotation);
    noStroke();
    fill(54, 58, 64, 55);
    exhibitBoxAt(5.0f, 7.0f, 0.3f, plateW, plateH, 0.2f);
    fill(204, 206, 212);
    for (int corner = 0; corner < 4; corner++) {
      float cx = (corner % 2 == 0) ? -(plateW * 0.5f - 9.0f) : (plateW * 0.5f - 9.0f);
      float cy = (corner < 2) ? -(plateH * 0.5f - 9.0f) : (plateH * 0.5f - 9.0f);
      exhibitBoxAt(cx, cy, 4.2f, 5, 5, 8.4f);
      exhibitBoxAt(cx, cy, 8.0f, 7.5f, 7.5f, 1.2f);
    }
    fill(205, 226, 238, 28);
    exhibitBoxAt(0, 0, 4.6f, plateW, plateH, 1.2f);
    popStyle();
    popMatrix();

    engine.drawTexturedQuad(canvasImage, x + nx * 5.6f, y, z + nz * 5.6f, frameWidth, frameHeight, rotation);

    pushMatrix();
    pushStyle();
    translate(x, y, z);
    rotateY(rotation);
    noStroke();
    fill(215, 234, 244, 30);
    exhibitBoxAt(0, 0, 6.6f, plateW, plateH, 1.6f);
    fill(112, 162, 206, 195);
    float edgeZ = 5.7f;
    float edgeDepth = 3.4f;
    exhibitBoxAt(0, -plateH * 0.5f, edgeZ, plateW, 1.6f, edgeDepth);
    exhibitBoxAt(0, plateH * 0.5f, edgeZ, plateW, 1.6f, edgeDepth);
    exhibitBoxAt(-plateW * 0.5f, 0, edgeZ, 1.6f, plateH, edgeDepth);
    exhibitBoxAt(plateW * 0.5f, 0, edgeZ, 1.6f, plateH, edgeDepth);
    popStyle();
    popMatrix();
  }

  // ---- Crooked lashed branches + twine + handmade paper (matching Room 2's drawBranchFrame) ----
  private void drawBranchExhibitFrame(GalleryEngine engine, float rotation, float nx, float nz) {
    float pad = 10.0f;
    float radius = 5.5f;
    float stickX = frameWidth * 0.5f + pad + 9.0f + radius;
    float stickY = frameHeight * 0.5f + pad + 9.0f + radius;
    float backZ = radius;
    float frontZ = radius * 3.0f;
    float leftTop = -stickY - 18.0f;
    float leftBottom = stickY + 18.0f;
    float rightTop = -stickY - 15.0f;
    float rightBottom = stickY + 21.0f;
    float topLeft = -stickX - 20.0f;
    float topRight = stickX + 16.0f;
    float bottomLeft = -stickX - 14.0f;
    float bottomRight = stickX + 22.0f;

    pushMatrix();
    pushStyle();
    translate(x, y, z);
    rotateY(rotation);
    noStroke();

    // Handmade paper backing
    emissive(36, 34, 32);
    fill(230, 224, 208);
    exhibitBoxAt(0, 0, 0.4f, frameWidth + pad * 2.0f, frameHeight + pad * 2.0f, 0.8f);
    emissive(0, 0, 0);

    // Four crooked branches
    emissive(28, 22, 16);
    drawExhibitBranch(-stickX, leftTop, -stickX, leftBottom, backZ, radius, 21, -1.0f, 0.0f);
    drawExhibitBranch(stickX, rightTop, stickX, rightBottom, backZ, radius, 22, 1.0f, 0.0f);
    drawExhibitBranch(topLeft, -stickY, topRight, -stickY, frontZ, radius, 23, 0.0f, -1.0f);
    drawExhibitBranch(bottomLeft, stickY, bottomRight, stickY, frontZ, radius, 24, 0.0f, 1.0f);

    // Rope lashings at all 4 corners
    emissive(46, 40, 30);
    for (int corner = 0; corner < 4; corner++) {
      float cx = (corner % 2 == 0) ? -stickX : stickX;
      int upright = (corner % 2 == 0) ? 21 : 22;
      float uTop = (corner % 2 == 0) ? leftTop : rightTop;
      float uBottom = (corner % 2 == 0) ? leftBottom : rightBottom;
      float cy = (corner < 2) ? -stickY : stickY;
      int cross = (corner < 2) ? 23 : 24;
      float cLeft = (corner < 2) ? topLeft : bottomLeft;
      float cRight = (corner < 2) ? topRight : bottomRight;
      float crossY = cy + exhibitBranchBend(cross, (cx - cLeft) / (cRight - cLeft));
      float uprightX = cx - exhibitBranchBend(upright, (cy - uTop) / (uBottom - uTop));
      drawExhibitLashing(uprightX, crossY, backZ, frontZ, radius, corner);
    }

    // Thick twine lacing around all 4 edges
    for (float t = -frameWidth * 0.5f - pad + 8.0f; t < frameWidth * 0.5f + pad - 4.0f; t += 16.0f) {
      float topY = -stickY + exhibitBranchBend(23, (t + 4.0f - topLeft) / (topRight - topLeft));
      float bottomY = stickY + exhibitBranchBend(24, (t + 4.0f - bottomLeft) / (bottomRight - bottomLeft));
      drawExhibitLace(t, -frameHeight * 0.5f - pad + 1.5f, t + 4.0f, topY, frontZ, radius, 0.0f, -1.0f);
      drawExhibitLace(t, frameHeight * 0.5f + pad - 1.5f, t + 4.0f, bottomY, frontZ, radius, 0.0f, 1.0f);
    }
    for (float t = -frameHeight * 0.5f - pad + 8.0f; t < frameHeight * 0.5f + pad - 4.0f; t += 16.0f) {
      float leftX = -stickX - exhibitBranchBend(21, (t + 4.0f - leftTop) / (leftBottom - leftTop));
      float rightX = stickX - exhibitBranchBend(22, (t + 4.0f - rightTop) / (rightBottom - rightTop));
      drawExhibitLace(-frameWidth * 0.5f - pad + 1.5f, t, leftX, t + 4.0f, backZ, radius, -1.0f, 0.0f);
      drawExhibitLace(frameWidth * 0.5f + pad - 1.5f, t, rightX, t + 4.0f, backZ, radius, 1.0f, 0.0f);
    }

    // Hanging twine loop on a nail
    float nailY = -stickY - 40.0f;
    drawExhibitRope(-stickX + 6.0f, -stickY - radius, frontZ, 0, nailY, 1.5f, 1.1f);
    drawExhibitRope(stickX - 6.0f, -stickY - radius, frontZ, 0, nailY, 1.5f, 1.1f);
    noStroke();
    emissive(0, 0, 0);
    fill(90, 88, 84);
    exhibitBoxAt(0, nailY, 2.0f, 3.5f, 3.5f, 4.0f);
    popStyle();
    popMatrix();

    engine.drawTexturedQuad(canvasImage, x + nx * 1.2f, y, z + nz * 1.2f, frameWidth, frameHeight, rotation);
  }

  private void drawExhibitBorder(float holeW, float holeH, float band, float depth) {
    float outerW = holeW + band * 2.0f;
    exhibitBoxAt(0, -(holeH + band) * 0.5f, depth * 0.5f, outerW, band, depth);
    exhibitBoxAt(0, (holeH + band) * 0.5f, depth * 0.5f, outerW, band, depth);
    exhibitBoxAt(-(holeW + band) * 0.5f, 0, depth * 0.5f, band, holeH, depth);
    exhibitBoxAt((holeW + band) * 0.5f, 0, depth * 0.5f, band, holeH, depth);
  }

  private void drawExhibitStandoffs(float w, float h) {
    fill(194, 198, 202);
    for (int corner = 0; corner < 4; corner++) {
      float cx = (corner % 2 == 0) ? -(w * 0.5f - 5.0f) : (w * 0.5f - 5.0f);
      float cy = (corner < 2) ? -(h * 0.5f - 5.0f) : (h * 0.5f - 5.0f);
      exhibitBoxAt(cx, cy, 2.0f, 2.4f, 2.4f, 4.0f);
    }
  }

  private void drawExhibitAcrylicPlate(float w, float h, float pz) {
    emissive(48, 50, 52);
    fill(236, 244, 242, 12);
    exhibitBoxAt(0, 0, pz, w, h, 1.0f);
    fill(204, 220, 222, 150);
    exhibitBoxAt(0, -h * 0.5f, pz, w, 0.8f, 1.2f);
    exhibitBoxAt(0, h * 0.5f, pz, w, 0.8f, 1.2f);
    exhibitBoxAt(-w * 0.5f, 0, pz, 0.8f, h, 1.2f);
    exhibitBoxAt(w * 0.5f, 0, pz, 0.8f, h, 1.2f);
    fill(170, 174, 178);
    for (int corner = 0; corner < 4; corner++) {
      float cx = (corner % 2 == 0) ? -(w * 0.5f - 5.0f) : (w * 0.5f - 5.0f);
      float cy = (corner < 2) ? -(h * 0.5f - 5.0f) : (h * 0.5f - 5.0f);
      exhibitBoxAt(cx, cy, pz + 0.8f, 3.2f, 3.2f, 0.8f);
    }
    emissive(0, 0, 0);
  }

  private void exhibitBoxAt(float bx, float by, float bz, float bw, float bh, float bd) {
    pushMatrix();
    translate(bx, by, bz);
    box(bw, bh, bd);
    popMatrix();
  }

  private float exhibitHash01(int i, int j) {
    double v = Math.sin(i * 127.1 + j * 311.7) * 43758.5453;
    return (float) (v - Math.floor(v));
  }

  private float exhibitBranchBend(int seed, float t) {
    float bow = (exhibitHash01(seed, 1) - 0.5f) * 9.0f * sin(PI * t);
    float kink = 1.8f * sin(TWO_PI * 1.6f * t + exhibitHash01(seed, 2) * 6.0f);
    float jitter = 0.9f * sin(TWO_PI * 4.3f * t + exhibitHash01(seed, 3) * 6.0f);
    return bow + kink + jitter;
  }

  private void drawExhibitBranch(float x1, float y1, float x2, float y2, float bz, float radius, int seed,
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
      float b0 = exhibitBranchBend(seed, t0);
      float b1 = exhibitBranchBend(seed, t1);
      float z0 = bz + (exhibitHash01(seed + 30, k) - 0.5f) * 1.4f;
      float z1 = bz + (exhibitHash01(seed + 30, k + 1) - 0.5f) * 1.4f;
      float r0 = radius * (1.12f - 0.25f * t0) * (0.9f + 0.2f * exhibitHash01(seed + 50, k));
      float r1 = radius * (1.12f - 0.25f * t1) * (0.9f + 0.2f * exhibitHash01(seed + 50, k + 1));
      int bark = lerpColor(color(78, 54, 34), color(122, 96, 70), exhibitHash01(seed + 90, k));
      if (exhibitHash01(seed + 70, k) > 0.75f) {
        bark = lerpColor(bark, color(132, 124, 108), 0.5f);
      }
      fill(bark);
      drawExhibitTube(x1 + ux * len * t0 + px * b0, y1 + uy * len * t0 + py * b0, z0,
                      x1 + ux * len * t1 + px * b1, y1 + uy * len * t1 + py * b1, z1, r0, r1, 7);
      if (k == 3 || k == 8) {
        float side = (exhibitHash01(seed + 20, k) > 0.5f) ? -1.0f : 1.0f;
        float kx = x1 + ux * len * t1 + px * b1;
        float ky = y1 + uy * len * t1 + py * b1;
        fill(70, 50, 32);
        drawExhibitTube(kx, ky, z1 + r1 * 0.3f, kx + px * side * r1 * 1.05f, ky + py * side * r1 * 1.05f,
                        z1 + r1 * 0.75f, r1 * 0.55f, r1 * 0.25f, 6);
      }
    }
    for (int twig = 0; twig < 2; twig++) {
      float t = 0.28f + 0.42f * twig + 0.08f * exhibitHash01(seed, 40 + twig);
      float b = exhibitBranchBend(seed, t);
      float sx = x1 + ux * len * t + px * b;
      float sy = y1 + uy * len * t + py * b;
      float lean = (exhibitHash01(seed, 50 + twig) - 0.5f) * 1.2f;
      float twigLen = 9.0f + 6.0f * exhibitHash01(seed, 60 + twig);
      float dx = outX * 0.8f + ux * lean;
      float dy = outY * 0.8f + uy * lean;
      float dLen = sqrt(dx * dx + dy * dy);
      fill(96, 70, 46);
      drawExhibitTube(sx, sy, bz, sx + dx / dLen * twigLen, sy + dy / dLen * twigLen, bz + 1.5f,
                      radius * 0.38f, radius * 0.16f, 5);
    }
  }

  private void drawExhibitLashing(float ux, float cy, float backZ, float frontZ, float radius, int corner) {
    float turnR = radius * 1.15f + 1.0f;
    for (int turn = -2; turn <= 2; turn++) {
      float off = turn * 2.5f + 0.4f * (exhibitHash01(corner, turn + 10) - 0.5f);
      drawExhibitRopeRing(ux - radius - 5.0f + off * 0.6f, cy, frontZ, turnR, true);
      drawExhibitRopeRing(ux + radius + 5.0f + off * 0.6f, cy, frontZ, turnR, true);
      drawExhibitRopeRing(ux, cy - radius - 8.0f + off * 0.6f, backZ, turnR, false);
      drawExhibitRopeRing(ux, cy + radius + 8.0f + off * 0.6f, backZ, turnR, false);
    }
    float frontFace = frontZ + turnR;
    drawExhibitRope(ux - 9.0f, cy - 9.0f, frontFace - 1.0f, ux + 9.0f, cy + 9.0f, frontFace - 1.0f, 1.3f);
    drawExhibitRope(ux + 9.0f, cy - 9.0f, frontFace - 0.6f, ux - 9.0f, cy + 9.0f, frontFace - 0.6f, 1.3f);
    fill(176, 150, 104);
    exhibitBoxAt(ux + 2.0f, cy + 3.0f, frontFace, 4.5f, 4.0f, 3.0f);
    if (corner >= 2) {
      float side = (corner % 2 == 0) ? -1.0f : 1.0f;
      drawExhibitRope(ux + 2.0f, cy + 4.0f, frontFace, ux + 2.0f + side * 4.0f, cy + 14.0f, frontFace - 1.5f, 1.1f);
      drawExhibitRope(ux + 2.0f + side * 4.0f, cy + 14.0f, frontFace - 1.5f, ux + side * 3.0f, cy + 22.0f, frontFace - 3.0f, 1.0f);
    }
  }

  private void drawExhibitLace(float px, float py, float bx, float by, float bz, float radius, float outX, float outY) {
    float wrapR = radius + 0.9f;
    float frontX = bx - outX * wrapR * 0.35f;
    float frontY = by - outY * wrapR * 0.35f;
    float topX = bx + outX * wrapR * 0.55f;
    float topY = by + outY * wrapR * 0.55f;
    drawExhibitRope(px, py, 1.2f, frontX, frontY, bz + wrapR * 0.92f, 0.85f);
    drawExhibitRope(frontX, frontY, bz + wrapR * 0.92f, topX, topY, bz + wrapR * 0.8f, 0.85f);
    drawExhibitRope(topX, topY, bz + wrapR * 0.8f, bx + outX * wrapR, by + outY * wrapR, bz - wrapR * 0.2f, 0.85f);
  }

  private void drawExhibitRopeRing(float cx, float cy, float cz, float ringR, boolean alongX) {
    for (int k = 0; k < 10; k++) {
      float a0 = TWO_PI * k / 10.0f;
      float a1 = TWO_PI * (k + 1) / 10.0f;
      if (alongX) {
        drawExhibitRope(cx, cy + cos(a0) * ringR, cz + sin(a0) * ringR,
                        cx, cy + cos(a1) * ringR, cz + sin(a1) * ringR, 1.15f);
      } else {
        drawExhibitRope(cx + cos(a0) * ringR, cy, cz + sin(a0) * ringR,
                        cx + cos(a1) * ringR, cy, cz + sin(a1) * ringR, 1.15f);
      }
    }
  }

  private void drawExhibitRope(float x1, float y1, float z1, float x2, float y2, float z2, float r) {
    float len = sqrt((x2 - x1) * (x2 - x1) + (y2 - y1) * (y2 - y1) + (z2 - z1) * (z2 - z1));
    int pieces = max(1, Math.round(len / 2.4f));
    noStroke();
    for (int k = 0; k < pieces; k++) {
      float t0 = (float) k / pieces;
      float t1 = (float) (k + 1) / pieces;
      fill((k % 2 == 0) ? color(218, 194, 144) : color(178, 150, 104));
      drawExhibitTube(lerp(x1, x2, t0), lerp(y1, y2, t0), lerp(z1, z2, t0),
                      lerp(x1, x2, t1), lerp(y1, y2, t1), lerp(z1, z2, t1), r, r, 5);
    }
  }

  private void drawExhibitTube(float x1, float y1, float z1, float x2, float y2, float z2, float r1, float r2, int sides) {
    float ax = x2 - x1;
    float ay = y2 - y1;
    float az = z2 - z1;
    float len = sqrt(ax * ax + ay * ay + az * az);
    if (len < 0.001f) return;
    ax /= len; ay /= len; az /= len;
    float hx = 0.0f, hy = 0.0f, hz = 1.0f;
    if (abs(az) > 0.9f) { hy = 1.0f; hz = 0.0f; }
    float sx = ay * hz - az * hy;
    float sy = az * hx - ax * hz;
    float sz = ax * hy - ay * hx;
    float sLen = sqrt(sx * sx + sy * sy + sz * sz);
    sx /= sLen; sy /= sLen; sz /= sLen;
    float ox = ay * sz - az * sy;
    float oy = az * sx - ax * sz;
    float oz = ax * sy - ay * sx;
    beginShape(QUADS);
    for (int k = 0; k < sides; k++) {
      float c0 = cos(TWO_PI * k / sides), s0 = sin(TWO_PI * k / sides);
      float c1 = cos(TWO_PI * (k + 1) / sides), s1 = sin(TWO_PI * (k + 1) / sides);
      float n0x = sx * c0 + ox * s0, n0y = sy * c0 + oy * s0, n0z = sz * c0 + oz * s0;
      float n1x = sx * c1 + ox * s1, n1y = sy * c1 + oy * s1, n1z = sz * c1 + oz * s1;
      normal(n0x, n0y, n0z);
      vertex(x1 + n0x * r1, y1 + n0y * r1, z1 + n0z * r1);
      vertex(x2 + n0x * r2, y2 + n0y * r2, z2 + n0z * r2);
      normal(n1x, n1y, n1z);
      vertex(x2 + n1x * r2, y2 + n1y * r2, z2 + n1z * r2);
      vertex(x1 + n1x * r1, y1 + n1y * r1, z1 + n1z * r1);
    }
    endShape();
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
