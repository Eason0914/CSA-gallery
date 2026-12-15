// North is the top of the artists' floor plan. The southern opening links to Room 2.
class Room3_UnwrittenAtlas {
  private final String roomTitle;
  private final String curatorNames;
  private final Painting westPainting;
  private final Painting eastPainting;
  private final Painting northLeftPainting;
  private final Painting southRightPainting;
  private final Statue westFloorStatue;
  private final Statue eastFloorStatue;
  private final GalleryLight roomLight;
  private final DuskCourtyard courtyard;
  // The texts of the 6 works (for the large on-screen intro cards)
  private final ExhibitInfo northInfo;
  private final ExhibitInfo eastInfo;
  private final ExhibitInfo southInfo;
  private final ExhibitInfo westInfo;
  private final ExhibitInfo womanInfo;
  private final ExhibitInfo garmentInfo;
  private final GalleryEngine galleryEngine;
  // Which way each sculpture faces (radians, turned about the vertical axis).
  // Both face the visitors coming in from Room 2 in the South (art team
  // 2026-12-15: the woman's face looks the same way as the garment's front).
  private final float WOMAN_TURN = 0.0f;
  private final float GARMENT_TURN = 0.0f;
  private final float GARMENT_HEIGHT = 175.0f;   // life size, standing on the grass

  public Room3_UnwrittenAtlas(GalleryEngine engine) {
    roomTitle = "自然异谱  /  The Unwritten Atlas";
    curatorNames = "露天展庭  ·  六件关于自然、形态与分类的作品";
    roomLight = new GalleryLight("Courtyard Dusk", "NATURAL_DAYLIGHT", 1.15f);

    courtyard = new DuskCourtyard(engine);

    galleryEngine = engine;
    northInfo = new ExhibitInfo("01", "North Wall");
    eastInfo = new ExhibitInfo("02", "East Wall");
    southInfo = new ExhibitInfo("03", "South Wall");
    westInfo = new ExhibitInfo("04", "West Wall");
    womanInfo = new ExhibitInfo("05", "West Plinth");
    garmentInfo = new ExhibitInfo("06", "Garment");
    northLeftPainting = new Painting(engine, northInfo,
      "NORTH", -280, -30, -592, 192, 224, -1, false);
    eastPainting = new Painting(engine, eastInfo,
      "EAST", 492, -30, 0, 415, 195, 1, false);
    southRightPainting = new Painting(engine, southInfo,
      "SOUTH", 258, -30, 592, 210, 216, -1, true);
    westPainting = new Painting(engine, westInfo,
      "WEST", -492, -30, 0, 415, 195, 1, false);

    // Still (rotating speed 0): each faces a fixed way, see drawSculpture
    westFloorStatue = new Statue(engine, womanInfo, -165, 0, 0);
    eastFloorStatue = new Statue(engine, garmentInfo, 165, 0, 0);
  }

  public void drawSky(GalleryEngine engine) {
    courtyard.drawSky(engine.camX - modelX(0, 0, 0), engine.camY, engine.camZ - modelZ(0, 0, 0));
  }

  public void display(GalleryEngine engine) {
    displayInternal(engine, false);
  }

  public void displayInPortal(GalleryEngine engine) {
    drawSky(engine);
    displayInternal(engine, true);
  }

  private void displayInternal(GalleryEngine engine, boolean inPortal) {
    engine.applyRoomLight(roomLight, false);
    courtyard.display(engine, inPortal);

    northLeftPainting.display(engine);
    eastPainting.display(engine);
    southRightPainting.display(engine);
    westPainting.display(engine);
    drawSculpture(engine, westFloorStatue, false, 0, WOMAN_TURN);
    drawSculpture(engine, eastFloorStatue, true, GARMENT_HEIGHT, GARMENT_TURN);
  }

  // A sculpture turned to face a fixed way: on the courtyard plinth, or
  // (onFloor) standing straight on the grass at `height` units tall, like the
  // garment on its dress form in the artist's photo. Without a model file the
  // Statue draws itself as before.
  private void drawSculpture(GalleryEngine engine, Statue st, boolean onFloor, float height, float turn) {
    PShape model = st.getObjModel();
    if (model == null) {
      st.display(engine);
      return;
    }
    float baseY = 43.0f;                 // top of the plinth
    float grow = 1.0f;
    pushMatrix();
    translate(st.getX(), 0, st.getZ());
    noStroke();
    if (onFloor) {
      baseY = 130.0f;
      grow = height / (2.0f * st.getModelHalfHeight());
    } else {
      fill(38, 55, 56);
      pushMatrix(); translate(0, 123, 0); box(80, 14, 80); popMatrix();
      fill(65, 84, 81);
      pushMatrix(); translate(0, 89, 0); box(68, 68, 68); popMatrix();
      fill(182, 139, 91);
      pushMatrix(); translate(0, 45.5f, 0); box(78, 5, 78); popMatrix();
    }
    translate(0, baseY - st.getModelHalfHeight() * grow, 0);
    rotateY(turn);
    float sc = st.getModelScale() * grow;
    scale(sc, -sc, sc);
    translate(-st.getModelCenterX(), -st.getModelCenterY(), -st.getModelCenterZ());
    fill(238, 232, 220);
    shape(model);
    popMatrix();
    st.displayPlacard(engine);
  }

  public Painting getActivePainting(float visitorX, float visitorZ) {
    if (westPainting.isVisitorNear(visitorX, visitorZ)) {
      return westPainting;
    } else if (eastPainting.isVisitorNear(visitorX, visitorZ)) {
      return eastPainting;
    } else if (northLeftPainting.isVisitorNear(visitorX, visitorZ)) {
      return northLeftPainting;
    } else if (southRightPainting.isVisitorNear(visitorX, visitorZ)) {
      return southRightPainting;
    }
    return null;
  }

  public Statue getActiveStatue(float visitorX, float visitorZ) {
    if (westFloorStatue.isVisitorNear(visitorX, visitorZ)
        && westFloorStatue.distanceToVisitor(visitorX, visitorZ)
           < eastFloorStatue.distanceToVisitor(visitorX, visitorZ)) {
      return westFloorStatue;
    } else if (eastFloorStatue.isVisitorNear(visitorX, visitorZ)) {
      return eastFloorStatue;
    }
    return null;
  }

  // Large bilingual card for the work the HUD would show (the engine shows the
  // nearer of sculpture and painting), or null if that work has no card yet
  public PImage getIntroCard(Painting p, Statue st) {
    ExhibitInfo info = null;
    if (st != null && (p == null || st.distanceToVisitor(galleryEngine.camX, galleryEngine.camZ)
                                    < p.distanceToVisitor(galleryEngine.camX, galleryEngine.camZ))) {
      info = (st == westFloorStatue) ? womanInfo : garmentInfo;
    } else if (p == northLeftPainting) {
      info = northInfo;
    } else if (p == eastPainting) {
      info = eastInfo;
    } else if (p == southRightPainting) {
      info = southInfo;
    } else if (p == westPainting) {
      info = westInfo;
    }
    return info == null ? null : info.getCard(galleryEngine);
  }

  public boolean canMoveTo(float nextX, float nextZ) {
    boolean insideWalls = nextX > -445 && nextX < 445 && nextZ > -545 && nextZ < 545;
    boolean inSouthDoorway = nextX > -50 && nextX < 50 && nextZ >= 545 && nextZ < 625;
    boolean hitsDisplay = westFloorStatue.collidesWithVisitor(nextX, nextZ)
                       || eastFloorStatue.collidesWithVisitor(nextX, nextZ);
    return (insideWalls || inSouthDoorway) && !hitsDisplay;
  }

  public boolean isEnteringNorthDoor(float visitorX, float visitorZ) {
    return visitorX > -80 && visitorX < 80 && visitorZ <= -562;
  }

  public boolean isEnteringSouthDoor(float visitorX, float visitorZ) {
    return visitorX > -80 && visitorX < 80 && visitorZ >= 562;
  }

  public String getRoomTitle() { return roomTitle; }
  public String getCuratorNames() { return curatorNames; }
  public Painting getWestPainting() { return westPainting; }
  public Painting getEastPainting() { return eastPainting; }
  public Painting getNorthLeftPainting() { return northLeftPainting; }
  public Painting getNorthRightPainting() { return null; }
  public Painting getSouthRightPainting() { return southRightPainting; }
  public Statue getWestFloorStatue() { return westFloorStatue; }
  public Statue getEastFloorStatue() { return eastFloorStatue; }
  public GalleryLight getRoomLight() { return roomLight; }
}
