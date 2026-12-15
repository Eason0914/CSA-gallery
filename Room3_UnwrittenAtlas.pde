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

  public Room3_UnwrittenAtlas(GalleryEngine engine) {
    roomTitle = "自然异谱  /  The Unwritten Atlas";
    curatorNames = "露天展庭  ·  六件关于自然、形态与分类的作品";
    roomLight = new GalleryLight("Courtyard Dusk", "NATURAL_DAYLIGHT", 1.15f);

    courtyard = new DuskCourtyard(engine);

    northLeftPainting = new Painting(engine, new ExhibitInfo("01", "North Wall"),
      "NORTH", -280, -30, -592, 192, 224, -1, "ACRYLIC");
    eastPainting = new Painting(engine, new ExhibitInfo("02", "East Wall"),
      "EAST", 492, -30, 0, 415, 195, 1, "MUSEUM");
    southRightPainting = new Painting(engine, new ExhibitInfo("03", "South Wall"),
      "SOUTH", 258, -30, 582, 210, 216, -1, "BRANCH");
    westPainting = new Painting(engine, new ExhibitInfo("04", "West Wall"),
      "WEST", -492, -30, 0, 415, 195, 1, "MUSEUM");

    westFloorStatue = new Statue(engine, new ExhibitInfo("05", "West Plinth"), -165, 0, 12);
    eastFloorStatue = new Statue(engine, new ExhibitInfo("06", "Garment"), 165, 0, 9);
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
    westFloorStatue.display(engine);
    eastFloorStatue.display(engine);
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
