class DuskCourtyard {
  private final PImage exhibitionTitle;
  private final PShape sky;
  private final PShape foliage;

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
    drawPaving();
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

  private void drawPaving() {
    for (int row = 0; row < 12; row++) {
      for (int col = 0; col < 10; col++) {
        int shade = (row * 37 + col * 13) % 18;
        if (col >= 4 && col <= 5) fill(121 + shade, 131 + shade, 117 + shade);
        else fill(87 + shade, 105 + shade, 100 + shade);
        stone(col * 98 - 441, 131, row * 100 - 550, 95, 3, 97);
      }
    }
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
    pushMatrix();
    translate(0, 128.3f, 0);
    rotateX(HALF_PI);
    noFill();
    strokeWeight(2);
    stroke(193, 155, 107);
    ellipse(0, 0, 770, 697);
    strokeWeight(1);
    ellipse(0, 0, 785, 712);
    popMatrix();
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
