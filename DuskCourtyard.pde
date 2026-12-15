// Unified open-air twilight meadow courtyard for Room 3 (The Unwritten Atlas).
// Preserves The Unwritten Atlas's dusk sky, glowing sun, misty ridges, bronze title arch,
// and warm twilight lanterns, while adopting Room 2's lush wind-swaying meadow grass,
// oval stepping-stone path, freestanding white gallery walls, boulders, and mossy ruins.
class DuskCourtyard {
  private final int RING_STONES = 28;
  private final float RING_RADIUS_X = 320.0f;
  private final float RING_RADIUS_Z = 360.0f;
  private final float GATE_START_Z = 405.0f;
  private final float GATE_STEP_Z = 45.0f;

  private final PImage exhibitionTitle;
  private final PShape sky;
  private final PShape meadowGround;
  private final PShape distantLand;
  private final PShape grassBand0;
  private final PShape grassBand1;
  private final PShape grassBand2;
  private final PShape grassBand3;
  private final PShape outerGrass0;
  private final PShape outerGrass1;
  private final PShape outerGrass2;
  private final PShape outerGrass3;
  private final PShape pedestalGrass;
  private final PShape meadowRocks;

  DuskCourtyard(GalleryEngine engine) {
    PGraphics panel = createGraphics(1000, 260);
    panel.beginDraw();
    panel.background(19, 38, 39);
    panel.noFill();
    panel.stroke(183, 141, 88);
    panel.strokeWeight(3);
    panel.rect(9, 9, 982, 242);
    panel.line(350, 206, 650, 206);
    panel.textAlign(CENTER, CENTER);
    panel.fill(247, 227, 189);
    panel.textFont(engine.uiFont);
    panel.textSize(64);
    panel.text("自然异谱", 500, 85);
    panel.textFont(createFont("Serif", 38, true));
    panel.text("T H E   U N W R I T T E N   A T L A S", 500, 159);
    panel.endDraw();
    exhibitionTitle = panel.get();

    sky = buildSky();
    meadowGround = buildMeadowGround(paintMeadowGround());
    distantLand = buildDistantLand();
    grassBand0 = buildGrassField(0);
    grassBand1 = buildGrassField(1);
    grassBand2 = buildGrassField(2);
    grassBand3 = buildGrassField(3);
    outerGrass0 = buildOuterGrass(0);
    outerGrass1 = buildOuterGrass(1);
    outerGrass2 = buildOuterGrass(2);
    outerGrass3 = buildOuterGrass(3);
    pedestalGrass = buildPedestalGrass();
    meadowRocks = buildMeadowRocks();
  }

  // ---- Unwritten Atlas signature twilight dusk sky & glowing sun ------------
  private PShape buildSky() {
    PShape dome = createShape();
    dome.beginShape(QUADS);
    dome.noStroke();
    for (int band = 0; band < 28; band++) {
      float below = map(band, 0, 28, -HALF_PI, HALF_PI);
      float above = map(band + 1, 0, 28, -HALF_PI, HALF_PI);
      for (int segment = 0; segment < 64; segment++) {
        float a = TWO_PI * segment / 64;
        float b = TWO_PI * (segment + 1) / 64;
        skyPoint(dome, below, a);
        skyPoint(dome, below, b);
        skyPoint(dome, above, b);
        skyPoint(dome, above, a);
      }
    }
    dome.endShape();
    return dome;
  }

  private void skyPoint(PShape dome, float latitude, float longitude) {
    float elevation = sin(latitude);
    int horizon = color(234, 170, 127);
    int blue = color(101, 126, 151);
    int zenith = color(35, 60, 84);
    int tint = elevation < 0
      ? lerpColor(horizon, color(76, 89, 101), constrain(-elevation * 3, 0, 1))
      : elevation < 0.25f
        ? lerpColor(horizon, blue, elevation * 4)
        : lerpColor(blue, zenith, (elevation - 0.25f) / 0.75f);
    dome.fill(tint);
    dome.vertex(3600 * cos(latitude) * cos(longitude),
      -3600 * elevation, 3600 * cos(latitude) * sin(longitude));
  }

  void drawSky(float x, float y, float z) {
    noLights();
    hint(DISABLE_DEPTH_MASK);
    pushStyle();
    noStroke();
    pushMatrix();
    translate(x, y, z);
    shape(sky);
    popMatrix();
    pushMatrix();
    translate(175, -770, -2750);
    fill(247, 184, 131, 32);
    ellipse(0, 0, 366, 366);
    translate(0, 0, 2);
    fill(255, 203, 151, 42);
    ellipse(0, 0, 291, 291);
    translate(0, 0, 2);
    fill(255, 224, 171);
    ellipse(0, 0, 221, 221);
    popMatrix();
    popStyle();
    hint(ENABLE_DEPTH_MASK);
  }

  void display(GalleryEngine engine) {
    display(engine, false);
  }

  void display(GalleryEngine engine, boolean forceDistantRidge) {
    pushStyle();
    noStroke();

    boolean inOwnOrPortal = forceDistantRidge
      || (abs(modelX(0, 0, 0)) < 1.0f && abs(modelZ(0, 0, 0)) < 1.0f);

    // 1. Unlit twilight ridges, distant rolling dusk hills, meadow ground & swaying grass
    noLights();
    if (inOwnOrPortal) {
      drawDistantRidge();
      shape(distantLand);
    }
    shape(meadowGround);
    drawAllGrass(inOwnOrPortal);
    shape(pedestalGrass);
    engine.restoreRoomLighting();

    // 2. Lit meadow props: stepping stones, boulders, mossy ruins, gallery walls, title arch
    drawSteppingStonePath();
    shape(meadowRocks);
    drawRuinedStumps();
    drawGalleryWalls();
    drawTitleArch(engine);
    drawAmberLanterns();

    popStyle();
  }

  // Layered misty dusk mountain ridges framing the northern horizon
  private void drawDistantRidge() {
    drawRidge(-1380, 13, color(112, 125, 129));
    drawRidge(-1120, 44, color(73, 103, 103));
  }

  private void drawRidge(float z, float shift, int tone) {
    fill(tone);
    beginShape(QUAD_STRIP);
    for (int step = -28; step <= 28; step++) {
      float x = step * 78;
      float top = -10 + 36 * sin(step * 0.65f + shift)
                      + 26 * cos(step * 0.33f - shift) - (z < -1250 ? 55 : 0);
      vertex(x, top, z);
      vertex(x, 220, z);
    }
    endShape();
  }

  // ---- Freestanding white gallery walls (matching Room 2) -------------------
  // Four freestanding thick white walls behind Room 3's four paintings, leaving
  // the rest of the room open to the twilight meadow, hills, and dusk sky.
  private void drawGalleryWalls() {
    // North-West wall behind 01 Interwoven Life (x = -280, placard left)
    drawWhiteWall(-310.0f, -605.0f, 376.0f, 26.0f);
    // East wall behind 02 Volanpisces Nidulans (x = 492, placard south)
    drawWhiteWall(505.0f, 75.0f, 26.0f, 660.0f);
    // South-East wall behind 03 Nature Reclaims (x = 258, z = 582, branch frame + placard east)
    drawWhiteWall(304.0f, 595.0f, 416.0f, 26.0f);
    // West wall behind 04 Leporungula herbivora (x = -492, placard north)
    drawWhiteWall(-505.0f, -75.0f, 26.0f, 660.0f);
  }

  // Soft twilight gallery ivory tuned for Room 3's Courtyard Dusk light so its
  // luminance matches Room 2's freestanding white walls across the white door.
  private void drawWhiteWall(float centerX, float centerZ, float sizeX, float sizeZ) {
    noStroke();
    emissive(32, 30, 34);
    fill(228, 224, 218);
    stone(centerX, -60.0f, centerZ, sizeX, 380.0f, sizeZ);
    emissive(18, 18, 22);
    fill(188, 186, 182);
    stone(centerX, 125.0f, centerZ, sizeX + 2.0f, 10.0f, sizeZ + 2.0f);
    emissive(0, 0, 0);
  }

  // Open bronze arch on the northern meadow edge framing the twilight sky & sun
  private void drawTitleArch(GalleryEngine engine) {
    // Low stone footings anchoring the arch in the grass
    fill(158, 154, 146);
    stone(-95, 124, -590, 26, 12, 30);
    stone(95, 124, -590, 26, 12, 30);

    fill(159, 118, 75);
    stone(-95, 12, -590, 10, 238, 19);
    stone(95, 12, -590, 10, 238, 19);
    for (int joint = 0; joint < 18; joint++) {
      float angle = PI * (joint + 0.5f) / 18.0f;
      pushMatrix();
      translate(95 * cos(angle), -106 - 95 * sin(angle), -590);
      rotateZ(HALF_PI - angle);
      box(17.4f, 10, 19);
      popMatrix();
    }
    fill(23, 48, 47);
    stone(0, -48, -582, 224, 62, 8);
    engine.drawTexturedQuad(exhibitionTitle, 0, -48, -576, 218, 56.68f, 0);
  }

  // Four low warm-glowing bronze lanterns nestled in the twilight meadow
  private void drawAmberLanterns() {
    drawLantern(-126, -576);
    drawLantern(126, -576);
    drawLantern(-88, 548);
    drawLantern(88, 548);
  }

  private void drawLantern(float x, float z) {
    fill(62, 64, 58);
    stone(x, 112, z, 10, 36, 10);
    pushMatrix();
    translate(x, 89, z);
    emissive(156, 89, 37);
    fill(228, 183, 109);
    box(13, 13, 13);
    emissive(0);
    popMatrix();
  }

  // ---- Oval stepping-stone path (matching Room 2) ---------------------------
  private void drawSteppingStonePath() {
    for (int i = 0; i < RING_STONES; i++) {
      float angle = TWO_PI * i / RING_STONES;
      drawSteppingStone(ringStoneX(i), ringStoneZ(i), angle + HALF_PI, i + 100);
    }
    // South entrance stones connecting directly through the white door to Room 2
    for (int k = 0; k < 4; k++) {
      drawSteppingStone(0.0f, GATE_START_Z + GATE_STEP_Z * k, 0.0f, 140 + k);
    }
    // North stones leading toward the open bronze exhibition arch
    for (int k = 0; k < 3; k++) {
      drawSteppingStone(0.0f, -GATE_START_Z - GATE_STEP_Z * k, 0.0f, 150 + k);
    }
  }

  private void drawSteppingStone(float x, float z, float turn, int seed) {
    noStroke();
    fill(152, 148, 138);
    pushMatrix();
    translate(x, 128.2f, z);
    rotateY(turn + 0.25f * (hash01(seed, 7) - 0.5f));
    box(42 + 8 * hash01(seed, 9), 3, 32);
    popMatrix();
  }

  // Mossy ruined pillar stumps in the open North-East & South-West meadow corners
  private void drawRuinedStumps() {
    for (int xPos = 200; xPos <= 420; xPos += 110) {
      drawRuinedStump(xPos, -565.0f, xPos + 70);
    }
    for (int xPos = -410; xPos <= -230; xPos += 90) {
      drawRuinedStump(xPos, 565.0f, xPos + 190);
    }
  }

  private void drawRuinedStump(float x, float z, int seed) {
    float h = 36.0f + 56.0f * hash01(seed, 3);
    noStroke();
    fill(170, 168, 158);
    pushMatrix();
    translate(x, 130.0f - h * 0.5f, z);
    rotateY(0.35f * hash01(seed, 5));
    box(28, h, 28);
    popMatrix();
    fill(66, 92, 54);
    stone(x, 123.0f, z, 34, 14, 34);
  }

  private float ringStoneX(int i) {
    return RING_RADIUS_X * cos(TWO_PI * i / RING_STONES);
  }

  private float ringStoneZ(int i) {
    return RING_RADIUS_Z * sin(TWO_PI * i / RING_STONES);
  }

  private float pathDistance(float x, float z) {
    float oval = sqrt((x / RING_RADIUS_X) * (x / RING_RADIUS_X) + (z / RING_RADIUS_Z) * (z / RING_RADIUS_Z));
    float toRing = abs(oval - 1.0f) * 340.0f;
    float toSouthLink = (z > 300.0f) ? abs(x) : 9999.0f;
    float toNorthLink = (z < -300.0f && z > -550.0f) ? abs(x) : 9999.0f;
    return min(toRing, min(toSouthLink, toNorthLink));
  }

  private boolean onSteppingStone(float x, float z) {
    float angle = atan2(z / RING_RADIUS_Z, x / RING_RADIUS_X);
    int i = Math.round(angle / (TWO_PI / RING_STONES));
    if (dist(x, z, ringStoneX(i), ringStoneZ(i)) < 21.0f) return true;
    if (z > 360.0f) {
      int k = constrain(Math.round((z - GATE_START_Z) / GATE_STEP_Z), 0, 3);
      if (dist(x, z, 0.0f, GATE_START_Z + GATE_STEP_Z * k) < 21.0f) return true;
    }
    if (z < -360.0f && z > -560.0f) {
      int k = constrain(Math.round((-z - GATE_START_Z) / GATE_STEP_Z), 0, 2);
      if (dist(x, z, 0.0f, -(GATE_START_Z + GATE_STEP_Z * k)) < 21.0f) return true;
    }
    return false;
  }

  private float screenDistance(float x, float z) {
    float west = dist(0.0f, 0.0f, max(0.0f, x + 492.0f), max(0.0f, abs(z + 75.0f) - 330.0f));
    float east = dist(0.0f, 0.0f, max(0.0f, 492.0f - x), max(0.0f, abs(z - 75.0f) - 330.0f));
    float nw = dist(0.0f, 0.0f, max(0.0f, abs(x + 310.0f) - 188.0f), max(0.0f, z + 592.0f));
    float se = dist(0.0f, 0.0f, max(0.0f, abs(x - 304.0f) - 208.0f), max(0.0f, 582.0f - z));
    return min(min(west, east), min(nw, se));
  }

  // ---- Shared twilight meadow color field (identical palette to Room 2) -----
  private float hash01(int i, int j) {
    double v = Math.sin(i * 127.1 + j * 311.7) * 43758.5453;
    return (float) (v - Math.floor(v));
  }

  private float smooth01(float edge0, float edge1, float v) {
    float t = constrain((v - edge0) / (edge1 - edge0), 0.0f, 1.0f);
    return t * t * (3.0f - 2.0f * t);
  }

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

  private float meadowDry(float x, float z) {
    return smooth01(0.45f, 1.0f, valueNoise(x / 160.0f + 17.0f, z / 160.0f + 17.0f, 93));
  }

  private int meadowColor(float x, float z) {
    float big = valueNoise(x / 220.0f + 13.0f, z / 220.0f + 13.0f, 91);
    float sunny = valueNoise(x / 120.0f + 15.0f, z / 120.0f + 15.0f, 92);
    int c = lerpColor(color(56, 76, 52), color(78, 96, 58), big);
    c = lerpColor(c, color(114, 116, 74), smooth01(0.3f, 1.0f, sunny) * 0.45f);
    return lerpColor(c, color(134, 118, 86), meadowDry(x, z) * 0.4f);
  }

  private int scaleColor(int c, float f) {
    return color(red(c) * f, green(c) * f, blue(c) * f);
  }

  private int groundColor(float x, float z) {
    return scaleColor(meadowColor(x, z), 0.82f);
  }

  private float meadowBump(float x, float z) {
    float mound = valueNoise(x / 70.0f + 21.0f, z / 70.0f + 21.0f, 94) * 0.7f
                + valueNoise(x / 28.0f + 23.0f, z / 28.0f + 23.0f, 95) * 0.3f;
    float edgeFade = (1.0f - smooth01(430.0f, 490.0f, abs(x))) * (1.0f - smooth01(530.0f, 590.0f, abs(z)));
    float pathFlat = smooth01(25.0f, 60.0f, pathDistance(x, z));
    float pedFlat = smooth01(55.0f, 90.0f, min(dist(x, z, -165.0f, 0.0f), dist(x, z, 165.0f, 0.0f)));
    float screenFlat = smooth01(10.0f, 70.0f, screenDistance(x, z));
    return 9.0f * mound * edgeFade * pathFlat * pedFlat * screenFlat;
  }

  private float meadowLight(float x, float z) {
    float slopeX = (meadowBump(x + 18.0f, z) - meadowBump(x - 18.0f, z)) / 36.0f;
    float slopeZ = (meadowBump(x, z + 18.0f) - meadowBump(x, z - 18.0f)) / 36.0f;
    float facing = -slopeX * 0.46f + slopeZ * 0.71f;
    return constrain(1.0f + 1.6f * facing, 0.86f, 1.14f);
  }

  private int groundPaint(float x, float z) {
    float along = (x * 0.8f + z * 0.6f) / 14.0f;
    float across = (-x * 0.6f + z * 0.8f) / 3.5f;
    float f = 0.92f + 0.16f * valueNoise(along, across, 96);
    if (valueNoise(x / 7.0f, z / 7.0f, 97) > 0.7f) {
      f = f * 0.9f;
    }
    return scaleColor(groundColor(x, z), f * meadowLight(x, z));
  }

  // ---- Mounded meadow floor & distant twilight hills ------------------------
  private PImage paintMeadowGround() {
    int w = 520;
    int h = 624;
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

  private PShape buildMeadowGround(PImage tex) {
    float step = 20.0f;
    PShape s = createShape();
    s.beginShape(QUADS);
    s.textureMode(NORMAL);
    s.texture(tex);
    s.noStroke();
    for (int gx = 0; gx < 50; gx++) {
      float x = -500.0f + gx * step;
      for (int gz = 0; gz < 60; gz++) {
        float z = -600.0f + gz * step;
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

  // Rolling dusk hills around East, West, and North (flat in South corridor toward Room 2)
  private float landHeight(float x, float z) {
    float r = sqrt(x * x + z * z);
    float southCorridorSafe = (z > 0.0f)
      ? max(smooth01(560.0f, 1180.0f, abs(x)), 0.5f * smooth01(1960.0f, 2150.0f, r))
      : 1.0f;
    float nearZone = smooth01(650.0f, 1100.0f, r);
    float footZone = smooth01(1200.0f, 1680.0f, r);
    float rolling = 0.55f + 0.22f * sin(x * 0.0024f + 2.1f)
                          + 0.18f * sin(z * 0.0019f + 0.9f)
                          + 0.12f * sin((x - z) * 0.0038f + 1.4f);
    float valleyDrop = 140.0f * nearZone * (1.0f - footZone);
    float undulation = 42.0f * rolling * nearZone;
    float angle = atan2(z, x);
    float ridgeNoise = valueNoise(cos(angle) * 3.0f + 50.0f, sin(angle) * 3.0f + 50.0f, 61) * 0.55f
                     + valueNoise(x / 320.0f + 40.0f, z / 320.0f + 40.0f, 63) * 0.45f;
    float backHills = (55.0f + 310.0f * ridgeNoise) * smooth01(1350.0f, 1980.0f, r);
    return (undulation - valleyDrop + backHills) * southCorridorSafe;
  }

  private int landColor(float x, float z, float h, float r) {
    int c = groundColor(x, z);
    float hillAmount = smooth01(25.0f, 200.0f, h);
    float hillPatch = valueNoise(x / 260.0f + 31.0f, z / 260.0f + 31.0f, 65);
    int hillC = lerpColor(color(58, 76, 62), color(96, 102, 78), hillPatch);
    c = lerpColor(c, hillC, hillAmount * 0.82f);
    float haze = pow(smooth01(700.0f, 2050.0f, r), 1.15f) * 0.65f;
    return lerpColor(c, color(116, 126, 132), haze);
  }

  private PShape buildDistantLand() {
    int rings = 44;
    int slices = 112;
    float maxRadius = 2100.0f;
    PShape s = createShape();
    s.beginShape(QUADS);
    s.noStroke();
    for (int i = 0; i < rings; i++) {
      float r0 = maxRadius * pow((float) i / rings, 1.35f);
      float r1 = maxRadius * pow((float) (i + 1) / rings, 1.35f);
      for (int j = 0; j < slices; j++) {
        float a0 = TWO_PI * j / slices;
        float a1 = TWO_PI * (j + 1) / slices;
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
    float x = r * cos(angle);
    float z = r * sin(angle);
    float h = landHeight(x, z);
    s.fill(landColor(x, z, h, r));
    s.vertex(x, 130.5f - h, z);
  }

  // ---- Wind-swaying twilight meadow grass (matching Room 2) -----------------
  private int windBand(float x, float z) {
    int stripe = (int) Math.floor((x + z + 2400.0f) / 160.0f) % 6;
    return (stripe > 3) ? (6 - stripe) : stripe;
  }

  private float outerGrassFade(float x, float z) {
    float ew = 1.0f - smooth01(540.0f, 800.0f, abs(x));
    float ns = (z < 0.0f)
      ? (1.0f - smooth01(600.0f, 860.0f, -z))
      : (1.0f - smooth01(560.0f, 780.0f, z));
    return ew * ns;
  }

  private PShape buildGrassField(int band) {
    PShape s = createShape();
    s.beginShape(QUADS);
    s.noStroke();
    for (int gx = 0; gx < 125; gx++) {
      for (int gz = 0; gz < 150; gz++) {
        float x = constrain(-496.0f + gx * 8.0f + (hash01(gx, gz) - 0.5f) * 6.5f, -496.0f, 496.0f);
        float z = constrain(-596.0f + gz * 8.0f + (hash01(gz + 71, gx + 13) - 0.5f) * 6.5f, -596.0f, 582.0f);
        if (windBand(x, z) != band) continue;
        boolean onStone = onSteppingStone(x, z);
        boolean onPedestal = dist(x, z, -165.0f, 0.0f) < 46.0f || dist(x, z, 165.0f, 0.0f) < 46.0f;
        boolean onStand = (abs(x + 261.0f) < 52.0f && abs(z - 150.0f) < 26.0f)
                       || (abs(x - 261.0f) < 52.0f && abs(z - 150.0f) < 26.0f);
        boolean onDoorSill = abs(x) < 100.0f && z > 555.0f;
        boolean onSouthWall = x > 92.0f && z > 568.0f;
        boolean nearSouthEdge = z > 580.0f || abs(x) > 480.0f || z < -582.0f;
        if (!onStone && !onPedestal && !onStand && !onDoorSill && !onSouthWall && !nearSouthEdge) {
          addTuft(s, x, z, gx, gz);
        }
      }
    }
    s.endShape();
    return s;
  }

  private PShape buildOuterGrass(int band) {
    PShape s = createShape();
    s.beginShape(QUADS);
    s.noStroke();
    // East & West strips outside the room footprint
    for (int side = -1; side <= 1; side += 2) {
      for (int gx = 0; gx < 28; gx++) {
        for (int gz = 0; gz < 160; gz++) {
          float x = side * (488.0f + gx * 11.0f + hash01(gx + 600, gz + 5) * 8.0f);
          float z = -850.0f + gz * 10.5f + (hash01(gz + 700, gx + 9) - 0.5f) * 8.0f;
          boolean inSouthCorridor = abs(x) < 560.0f && z > 560.0f;
          float keep = outerGrassFade(x, z);
          if (windBand(x, z) == band && !inSouthCorridor
              && hash01(gx * 7 + side * 300 + 1000, gz * 3 + 1) < keep) {
            addTuft(s, x, z, gx + 250 + side * 60, gz + 400);
          }
        }
      }
    }
    // North meadow beyond the open bronze arch
    for (int gx = 0; gx < 96; gx++) {
      for (int gz = 0; gz < 26; gz++) {
        float x = -520.0f + gx * 11.0f + (hash01(gx + 800, gz + 3) - 0.5f) * 8.0f;
        float z = -610.0f - gz * 10.5f - hash01(gz + 900, gx + 7) * 8.0f;
        float keep = outerGrassFade(x, z);
        if (windBand(x, z) == band && hash01(gx * 5 + 1400, gz * 9 + 11) < keep) {
          addTuft(s, x, z, gx + 500, gz + 700);
        }
      }
    }
    s.endShape();
    return s;
  }

  private PShape buildPedestalGrass() {
    PShape s = createShape();
    s.beginShape(QUADS);
    s.noStroke();
    for (int side = -1; side <= 1; side += 2) {
      float cx = side * 165.0f;
      for (int i = 0; i < 36; i++) {
        float a = TWO_PI * i / 36.0f + 0.12f * hash01(i, side + 400);
        float rx = 44.0f + 6.0f * hash01(i, side + 410);
        float x = cx + cos(a) * rx;
        float z = sin(a) * rx;
        int rootC = groundPaint(x, z);
        int tipC = lerpColor(scaleColor(meadowColor(x, z), 1.06f), color(158, 146, 104), 0.14f);
        int midC = lerpColor(rootC, tipC, 0.45f);
        float baseY = 129.8f - meadowBump(x, z);
        for (int b = 0; b < 2; b++) {
          float h = 10.0f + 10.0f * hash01(i * 3 + b, side + 420);
          float out = a + (hash01(i * 3 + b, side + 430) - 0.5f) * 0.9f;
          float lean = h * 0.35f;
          float lx = cos(out) * lean;
          float lz = sin(out) * lean;
          addBlade(s, x, z, baseY, h, 3.4f, atan2(lz, lx) + HALF_PI, lx, lz, rootC, midC, tipC);
        }
      }
    }
    s.endShape();
    return s;
  }

  private void addTuft(PShape s, float x, float z, int gx, int gz) {
    float edge = max(smooth01(425.0f, 465.0f, abs(x)), smooth01(525.0f, 565.0f, abs(z)));
    float tallness = edge * smooth01(40.0f, 140.0f, screenDistance(x, z)) * smooth01(110.0f, 170.0f, abs(x));
    float onPath = 1.0f - smooth01(20.0f, 40.0f, pathDistance(x, z));
    float growth = valueNoise(x / 45.0f + 17.0f, z / 45.0f + 17.0f, 98);

    int rootC = groundPaint(x, z);
    float light = meadowLight(x, z);
    float patch = valueNoise(x / 30.0f + 23.0f, z / 30.0f + 23.0f, 100);
    int tipC = lerpColor(scaleColor(meadowColor(x, z), (1.0f + 0.06f * patch) * light),
                         color(158, 146, 104), 0.06f + 0.16f * meadowDry(x, z));
    float outside = max(smooth01(500.0f, 700.0f, abs(x)), smooth01(600.0f, 800.0f, abs(z)));
    if (outside > 0.0f) {
      float r = sqrt(x * x + z * z);
      int landC = landColor(x, z, landHeight(x, z), r);
      rootC = lerpColor(rootC, landC, outside);
      tipC = lerpColor(tipC, scaleColor(landC, 1.12f), outside * 0.7f);
    }
    int midC = lerpColor(rootC, tipC, 0.45f);

    float combAngle = 0.8f + 1.2f * valueNoise(x / 200.0f + 19.0f, z / 200.0f + 19.0f, 99);
    float baseY = 129.8f - landHeight(x, z) - meadowBump(x, z);
    float outerFade = outerGrassFade(x, z);
    int blades = 2 + ((growth > 0.48f) ? 1 : 0);
    float startAngle = TWO_PI * hash01(gx * 17 + 1, gz * 19 + 3);

    for (int b = 0; b < blades; b++) {
      float h1 = hash01(gx * 13 + b, gz * 17 + 3);
      float h2 = hash01(gz * 11 + b * 5, gx * 19 + 7);
      float shortH = (6.0f + 7.5f * h1) * (0.7f + 0.6f * growth) * (1.0f - 0.35f * onPath);
      float h = lerp(shortH, 19.0f + 13.0f * h1, tallness) * (0.45f + 0.55f * outerFade);
      float out = startAngle + TWO_PI * b / blades + (h2 - 0.5f) * 0.8f;
      float lean = h * (0.3f + 0.3f * h1);
      float lx = cos(out) * lean * 0.6f + cos(combAngle) * lean * 0.5f;
      float lz = sin(out) * lean * 0.6f + sin(combAngle) * lean * 0.5f;
      float leanDir = atan2(lz, lx);
      float w = 3.2f + 1.6f * h2;
      addBlade(s, x + cos(out) * 1.2f, z + sin(out) * 1.2f, baseY, h, w,
               leanDir + HALF_PI, lx, lz, rootC, midC, tipC);
    }
  }

  private void addBlade(PShape s, float bx, float bz, float baseY, float h, float w, float faceAngle,
                        float leanX, float leanZ, int rootC, int midC, int tipC) {
    float px = cos(faceAngle) * w * 0.5f;
    float pz = sin(faceAngle) * w * 0.5f;
    float midX = bx + leanX * 0.25f;
    float midZ = bz + leanZ * 0.25f;
    float midY = baseY - h * 0.55f;
    float topX = bx + leanX;
    float topZ = bz + leanZ;
    float topY = baseY - h;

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

    s.vertex(topX - px * 0.75f, topY, topZ - pz * 0.75f);
    s.vertex(topX + px * 0.75f, topY, topZ + pz * 0.75f);
    s.vertex(topX + leanX * 0.12f, topY - h * 0.08f, topZ + leanZ * 0.12f);
    s.vertex(topX + leanX * 0.12f, topY - h * 0.08f, topZ + leanZ * 0.12f);
  }

  private void drawAllGrass(boolean drawOuter) {
    drawGrassInWind(grassBand0, 0);
    drawGrassInWind(grassBand1, 1);
    drawGrassInWind(grassBand2, 2);
    drawGrassInWind(grassBand3, 3);
    if (drawOuter) {
      drawGrassInWind(outerGrass0, 0);
      drawGrassInWind(outerGrass1, 1);
      drawGrassInWind(outerGrass2, 2);
      drawGrassInWind(outerGrass3, 3);
    }
  }

  private void drawGrassInWind(PShape grass, int band) {
    float sway = 0.06f * sin(frameCount * 0.04f - band * QUARTER_PI);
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

  // ---- Rounded twilight gray boulders in the meadow (matching Room 2) -------
  private PShape buildMeadowRocks() {
    PShape s = createShape();
    s.beginShape(QUADS);
    s.noStroke();
    addRock(s, -458.0f, 126.0f, 345.0f, 24.0f, 15.0f, 22.0f);
    addRock(s, 456.0f, 126.0f, -355.0f, 26.0f, 17.0f, 24.0f);
    addRock(s, 170.0f, 127.0f, -530.0f, 17.0f, 11.0f, 15.0f);
    addRock(s, -260.0f, 128.0f, 470.0f, 15.0f, 9.0f, 13.0f);
    s.endShape();
    return s;
  }

  private void addRock(PShape s, float cx, float cy, float cz, float rx, float ry, float rz) {
    s.fill(134, 138, 146);
    int rings = 7;
    int slices = 10;
    for (int i = 0; i < rings; i++) {
      float u0 = -HALF_PI + PI * i / rings;
      float u1 = -HALF_PI + PI * (i + 1) / rings;
      for (int j = 0; j < slices; j++) {
        float v0 = TWO_PI * j / slices;
        float v1 = TWO_PI * (j + 1) / slices;
        addRockVertex(s, cx, cy, cz, rx, ry, rz, u0, v0);
        addRockVertex(s, cx, cy, cz, rx, ry, rz, u0, v1);
        addRockVertex(s, cx, cy, cz, rx, ry, rz, u1, v1);
        addRockVertex(s, cx, cy, cz, rx, ry, rz, u1, v0);
      }
    }
  }

  private void addRockVertex(PShape s, float cx, float cy, float cz, float rx, float ry, float rz, float u, float v) {
    float up = sin(u);
    float ring = cos(u);
    float nx = ring * cos(v);
    float ny = -up;
    float nz = ring * sin(v);
    if (up < -0.3f) {
      up = -0.3f;
      nx *= 0.3f;
      ny = 1.0f;
      nz *= 0.3f;
    }
    s.normal(nx, ny, nz);
    s.vertex(cx + ring * cos(v) * rx, cy - up * ry, cz + ring * sin(v) * rz);
  }

  private void stone(float x, float y, float z, float w, float h, float d) {
    pushMatrix();
    translate(x, y, z);
    box(w, h, d);
    popMatrix();
  }
}
