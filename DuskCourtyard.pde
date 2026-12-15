class DuskCourtyard {
  private final PImage exhibitionTitle;
  private final PShape sky;
  private final PShape foliage;
  // Room 2's meadow (art team 2026-12-15: one style for both rooms): painted
  // ground and fine grass in 4 wind bands, instead of the stone paving
  private final PShape meadowGround;
  private final PShape grass0;
  private final PShape grass1;
  private final PShape grass2;
  private final PShape grass3;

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
    foliage = buildFoliage();
    meadowGround = buildMeadowGround();
    grass0 = buildGrass(0);
    grass1 = buildGrass(1);
    grass2 = buildGrass(2);
    grass3 = buildGrass(3);
  }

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
    drawDistantRidge(engine, forceDistantRidge);
    drawStonework();
    drawMeadow(engine);
    drawPerimeterGarden();
    engine.drawTexturedQuad(exhibitionTitle, 0, -48, -576, 218, 56.68f, 0);
    drawAmberDetails();
    popStyle();
  }

  private void drawDistantRidge(GalleryEngine engine, boolean forceDistantRidge) {
    // Only render distant ridges when the visitor is inside this courtyard
    // or viewing it through a stencil portal.
    if (!forceDistantRidge && (abs(modelX(0, 0, 0)) > 1.0f || abs(modelZ(0, 0, 0)) > 1.0f)) return;
    // The remote ridges only occupy the northern horizon.
    noLights();
    drawRidge(-1110, 13, color(112, 125, 129));
    drawRidge(-890, 44, color(73, 103, 103));
    engine.restoreRoomLighting();
  }

  private void drawRidge(float z, float shift, int tone) {
    fill(tone);
    beginShape(QUAD_STRIP);
    for (int step = -20; step <= 20; step++) {
      float x = step * 55;
      float top = 34 + 23 * sin(step * 0.78f + shift)
                     + 18 * cos(step * 0.39f - shift) - (z < -1000 ? 35 : 0);
      vertex(x, top, z);
      vertex(x, 198, z);
    }
    endShape();
  }

  private void drawStonework() {
    fill(85, 98, 94);
    stone(0, 135, 0, 1020, 10, 1220);

    fill(76, 96, 94);
    stone(-506, -15, 0, 14, 290, 1200);
    stone(506, -15, 0, 14, 290, 1200);
    stone(-306, -24, -604, 388, 308, 8);
    stone(306, -24, -604, 388, 308, 8);
    stone(-282, -16, 604, 436, 292, 8);
    stone(282, -16, 604, 436, 292, 8);
    stone(0, -137, 604, 128, 50, 8);
    stone(0, 99, -604, 224, 62, 12);

    // Taller insets sit behind the four artworks.
    fill(110, 126, 114);
    stone(-503, -45, 24, 9, 301, 705);
    stone(503, -45, -24, 9, 301, 705);
    stone(-291, -39, -601, 381, 273, 8);
    stone(285, -28, 601, 379, 251, 8);

    fill(130, 142, 124);
    for (int side = -1; side <= 1; side += 2) {
      stone(side * 505, -149, 0, 24, 15, 1204);
      stone(side * 305, -176, -606, 396, 9, 20);
      for (int z = -580; z <= 580; z += 290) {
        if (abs(z) >= 550 || abs(z) < 1) {
          stone(side * 504, 104, z, 23, 52, 19);
        }
      }
    }

    // Open bronze arch frames the skyline beyond the title.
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
  }

  // ---- Meadow (same grass, colors and evening grade as Room 2) -------------
  // Unlit like Room 2's grass: its colors are painted in, so it looks the same
  // in both rooms whatever the lights do.
  private void drawMeadow(GalleryEngine engine) {
    noLights();
    shape(meadowGround);
    drawGrassInWind(grass0, 0);
    drawGrassInWind(grass1, 1);
    drawGrassInWind(grass2, 2);
    drawGrassInWind(grass3, 3);
    engine.restoreRoomLighting();
    // Stepping stones down the middle, North to South (like Room 2's gate path)
    fill(152, 148, 138);
    for (int z = -520; z <= 560; z += 72) {
      pushMatrix();
      translate((hash01(z, 3) - 0.5f) * 10, 128.2f, z);
      rotateY(0.25f * (hash01(z, 7) - 0.5f));
      box(44 + 8 * hash01(z, 9), 3, 34);
      popMatrix();
    }
  }

  // Wind: shear one band of grass a little, more at the tips (as in Room 2)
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

  private PShape buildMeadowGround() {
    PShape g = createShape();
    g.beginShape(QUADS);
    g.noStroke();
    for (int x = -500; x < 500; x += 10) {
      for (int z = -600; z < 600; z += 10) {
        groundVertex(g, x, z);
        groundVertex(g, x + 10, z);
        groundVertex(g, x + 10, z + 10);
        groundVertex(g, x, z + 10);
      }
    }
    g.endShape();
    return g;
  }

  private void groundVertex(PShape g, float x, float z) {
    g.fill(groundPaint(x, z));
    g.vertex(x, 129.5f, z);
  }

  // Tufts of 3 long thin blades on a jittered 10-unit grid, with a few
  // wildflowers; none on the stones, plinths, sign stands or garden beds
  private PShape buildGrass(int band) {
    PShape s = createShape();
    s.beginShape(QUADS);
    s.noStroke();
    for (int gx = 0; gx < 97; gx++) {
      for (int gz = 0; gz < 117; gz++) {
        float x = -480 + gx * 10 + (hash01(gx, gz) - 0.5f) * 9;
        float z = -580 + gz * 10 + (hash01(gz + 71, gx + 13) - 0.5f) * 9;
        boolean onPath = abs(x) < 26;
        boolean onPlinth = abs(abs(x) - 165) < 46 && abs(z) < 46;
        boolean onSign = abs(abs(x) - 261) < 30 && abs(z + 124) < 26;
        boolean inBed = abs(x) > 448 && abs(z) > 352;
        boolean inDoor = abs(x) < 110 && z < -560;
        if (windBand(x, z) == band && !onPath && !onPlinth && !onSign && !inBed && !inDoor) {
          addTuft(s, x, z, gx, gz);
        }
      }
    }
    s.endShape();
    return s;
  }

  private int windBand(float x, float z) {
    int stripe = floor((x + z + 2400) / 160.0f) % 6;
    return stripe > 3 ? 6 - stripe : stripe;
  }

  private void addTuft(PShape s, float x, float z, int gx, int gz) {
    // short beside the path and in front of the walls (sign plates, labels)
    float nearPath = 1 - smooth01(26, 70, abs(x));
    float nearWall = 1 - smooth01(20, 90, min(445 - abs(x), 545 - abs(z)));
    float shortness = max(nearPath, nearWall);
    float growth = valueNoise(x / 45 + 17, z / 45 + 17, 98);
    int rootC = groundPaint(x, z);
    float patch = valueNoise(x / 30 + 23, z / 30 + 23, 100);
    int tipC = evening(lerpColor(scaleColor(meadowColor(x, z), 1.12f + 0.08f * patch),
                                 color(204, 198, 128), 0.12f + 0.25f * meadowDry(x, z)));
    int midC = lerpColor(rootC, tipC, 0.45f);
    float comb = 0.8f + 1.2f * valueNoise(x / 200 + 19, z / 200 + 19, 99);
    float tallest = 0;
    for (int b = 0; b < 3; b++) {
      float h1 = hash01(gx * 13 + b, gz * 17 + 3);
      float h2 = hash01(gz * 11 + b * 5, gx * 19 + 7);
      float h3 = hash01(gx * 23 + b * 9, gz * 29 + 11);
      float height = lerp((16 + 16 * h1) * (0.8f + 0.4f * growth), 6 + 8 * h1, shortness);
      tallest = max(tallest, height);
      float out = TWO_PI * h2 + 0.8f;
      float lean = height * (0.2f + 0.3f * h1);
      float leanX = cos(out) * lean * 0.7f + cos(comb) * lean * 0.3f;
      float leanZ = sin(out) * lean * 0.7f + sin(comb) * lean * 0.3f;
      addBlade(s, x + (h1 - 0.5f) * 5, z + (h3 - 0.5f) * 5, height, 1.1f + 0.8f * h2,
               TWO_PI * h3, leanX, leanZ, rootC, midC, tipC);
    }
    if (hash01(gx * 37 + 3, gz * 41 + 5) < 0.05f) {
      float kind = hash01(gx * 43, gz * 47);
      int petal = kind < 0.65f ? color(250, 248, 238) : kind < 0.95f ? color(246, 222, 112) : color(238, 188, 206);
      float y = 128.8f - tallest * 0.8f;
      s.fill(evening(petal));
      s.vertex(x, y - 1.5f, z);
      s.vertex(x + 1.5f, y, z);
      s.vertex(x, y + 1.5f, z);
      s.vertex(x - 1.5f, y, z);
      s.vertex(x, y - 1.5f, z);
      s.vertex(x, y, z + 1.5f);
      s.vertex(x, y + 1.5f, z);
      s.vertex(x, y, z - 1.5f);
    }
  }

  // A thin blade of 4 segments, bending more toward the top, narrowing to the tip
  private void addBlade(PShape s, float bx, float bz, float height, float width, float face,
                        float leanX, float leanZ, int rootC, int midC, int tipC) {
    float px = cos(face) * width * 0.5f;
    float pz = sin(face) * width * 0.5f;
    for (int k = 0; k < 4; k++) {
      float t0 = k / 4.0f;
      float t1 = (k + 1) / 4.0f;
      float w0 = 1 - 0.75f * pow(t0, 1.5f);
      float w1 = 1 - 0.75f * pow(t1, 1.5f);
      s.fill(bladeColor(t0, rootC, midC, tipC));
      s.vertex(bx + leanX * t0 * t0 - px * w0, 128.8f - height * t0, bz + leanZ * t0 * t0 - pz * w0);
      s.vertex(bx + leanX * t0 * t0 + px * w0, 128.8f - height * t0, bz + leanZ * t0 * t0 + pz * w0);
      s.fill(bladeColor(t1, rootC, midC, tipC));
      s.vertex(bx + leanX * t1 * t1 + px * w1, 128.8f - height * t1, bz + leanZ * t1 * t1 + pz * w1);
      s.vertex(bx + leanX * t1 * t1 - px * w1, 128.8f - height * t1, bz + leanZ * t1 * t1 - pz * w1);
    }
  }

  private int bladeColor(float t, int rootC, int midC, int tipC) {
    return t < 0.5f ? lerpColor(rootC, midC, t / 0.5f) : lerpColor(midC, tipC, (t - 0.5f) / 0.5f);
  }

  // Room 2's meadow colors: big soft patches of muted olive greens and straw
  private int meadowColor(float x, float z) {
    float big = valueNoise(x / 220 + 3, z / 220 + 3, 91);
    float sunny = valueNoise(x / 120 + 5, z / 120 + 5, 92);
    int c = lerpColor(color(84, 108, 44), color(112, 134, 54), big);
    c = lerpColor(c, color(146, 150, 74), smooth01(0.3f, 1, sunny) * 0.5f);
    return lerpColor(c, color(160, 150, 92), meadowDry(x, z) * 0.45f);
  }

  private float meadowDry(float x, float z) {
    return smooth01(0.45f, 1, valueNoise(x / 160 + 7, z / 160 + 7, 93));
  }

  // Ground: meadow color in the grass's shade with long brush strokes
  private int groundPaint(float x, float z) {
    float along = (x * 0.8f + z * 0.6f) / 14;
    float across = (-x * 0.6f + z * 0.8f) / 3.5f;
    float f = 0.92f + 0.16f * valueNoise(along, across, 96);
    if (valueNoise(x / 7, z / 7, 97) > 0.7f) f *= 0.9f;
    return evening(scaleColor(meadowColor(x, z), 0.82f * f));
  }

  // Room 2's evening grade (its shader at the default 0.4 sunset amount):
  // a little dimmer, a little less colorful, slightly warm
  private int evening(int c) {
    float r = red(c) / 255.0f;
    float g = green(c) / 255.0f;
    float b = blue(c) / 255.0f;
    float lum = r * 0.30f + g * 0.59f + b * 0.11f;
    float dr = lerp(r, lum, 0.3f) * 0.86f + 0.02f;
    float dg = lerp(g, lum, 0.3f) * 0.72f;
    float db = lerp(b, lum, 0.3f) * 0.68f + 0.03f;
    return color(lerp(r, dr, 0.4f) * 255, lerp(g, dg, 0.4f) * 255, lerp(b, db, 0.4f) * 255);
  }

  private int scaleColor(int c, float f) {
    return color(red(c) * f, green(c) * f, blue(c) * f);
  }

  private float hash01(int i, int j) {
    double v = Math.sin(i * 127.1 + j * 311.7) * 43758.5453;
    return (float) (v - Math.floor(v));
  }

  private float smooth01(float edge0, float edge1, float v) {
    float t = constrain((v - edge0) / (edge1 - edge0), 0, 1);
    return t * t * (3 - 2 * t);
  }

  private float valueNoise(float x, float y, int seed) {
    int xi = floor(x);
    int yi = floor(y);
    float ux = (x - xi) * (x - xi) * (3 - 2 * (x - xi));
    float uy = (y - yi) * (y - yi) * (3 - 2 * (y - yi));
    float a = hash01(xi + seed * 131, yi + seed * 17);
    float b = hash01(xi + 1 + seed * 131, yi + seed * 17);
    float c = hash01(xi + seed * 131, yi + 1 + seed * 17);
    float d = hash01(xi + 1 + seed * 131, yi + 1 + seed * 17);
    return lerp(lerp(a, b, ux), lerp(c, d, ux), uy);
  }

  private void drawPerimeterGarden() {
    fill(37, 59, 51);
    for (int side = -1; side <= 1; side += 2) {
      for (int end = -1; end <= 1; end += 2) {
        stone(side * 477, 120, end * 468, 52, 19, 224);
      }
    }
    shape(foliage);
  }

  private PShape buildFoliage() {
    PShape plants = createShape();
    plants.beginShape(TRIANGLES);
    plants.noStroke();
    for (int side = -1; side <= 1; side += 2) {
      for (int end = -1; end <= 1; end += 2) {
        for (int tuft = 0; tuft < 13; tuft++) {
          float x = side * (470 + (tuft * 7 % 17));
          float z = end * (375 + tuft * 16);
          for (int leaf = 0; leaf < 9; leaf++) {
            float angle = leaf * 2.39f + tuft;
            float reach = 12 + leaf * 2;
            float rise = 15 + (tuft * 9 + leaf * 7) % 36;
            float dx = cos(angle) * reach;
            float dz = sin(angle) * reach;
            float halfWidth = 4.5f;
            plants.fill(40 + leaf * 3, 69 + leaf * 5, 53 + leaf * 3);
            plants.vertex(x, 111, z);
            plants.vertex(x + dx * 0.53f - sin(angle) * halfWidth,
              111 - rise * 0.72f, z + dz * 0.53f + cos(angle) * halfWidth);
            plants.vertex(x + dx, 111 - rise, z + dz);
            plants.fill(56 + leaf * 3, 88 + leaf * 4, 67 + leaf * 3);
            plants.vertex(x, 111, z);
            plants.vertex(x + dx, 111 - rise, z + dz);
            plants.vertex(x + dx * 0.49f + sin(angle) * halfWidth,
              111 - rise * 0.7f, z + dz * 0.49f - cos(angle) * halfWidth);
          }
        }
      }
    }
    plants.endShape();
    return plants;
  }

  private void drawAmberDetails() {
    noStroke();

    // Small bronze lamps mark the four ends of the garden beds.
    for (int side = -1; side <= 1; side += 2) {
      for (int end = -1; end <= 1; end += 2) {
        fill(62, 64, 53);
        stone(side * 453, 110, end * 356, 10, 40, 10);
        pushMatrix();
        translate(side * 453, 85, end * 356);
        emissive(156, 89, 37);
        fill(228, 183, 109);
        box(14, 14, 14);
        emissive(0);
        popMatrix();
      }
    }
  }

  private void stone(float x, float y, float z, float w, float h, float d) {
    pushMatrix();
    translate(x, y, z);
    box(w, h, d);
    popMatrix();
  }
}
