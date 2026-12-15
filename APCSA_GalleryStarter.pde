// ============================================================================
// APCSA_GalleryStarter.pde — 3-Room Seamless Stencil Portal ("Anywhere Door")
// Room 1: Teacher (Botticelli) <-> Room 2: Our Team <-> Room 3: Unwritten Atlas
// ============================================================================
GalleryEngine engine;

Room1_Mythology room1;
Room2_StudentTemplate room2;
Room3_UnwrittenAtlas room3;

Doorway room1NorthDoor;
Doorway room2SouthDoor;
Doorway room2NorthDoor;
Doorway room3SouthDoor;

// Exact portal-to-portal center spacing (zero teleport on crossing!)
// Room 1 North archway (z = -600) meets Room 2 South archway (z = +600) -> 1200
// Room 2 North white door (z = -560) meets Room 3 South white door (z = +600) -> 1160
final float ROOM12_SPACING = 1200.0f;
final float ROOM23_SPACING = 1160.0f;

int currentRoomId = 2;

// Large bilingual intro card (bottom left) of the work the visitor stands at,
// from the room (null = none, then the engine's own card shows). [I] hides
// it together with the engine's card.
PImage introCard = null;
boolean introCardShown = true;

void settings() {
  size(1440, 900, P3D);
  smooth(4);
}

void setup() {
  surface.setTitle("AP CSA 3-Room Portal Gallery: Botticelli <-> Team new Gallery() <-> The Unwritten Atlas");
  println("[Joined Gallery] Initializing GalleryEngine...");
  engine = new GalleryEngine(this);

  println("[Joined Gallery] Loading Room 1 (Teacher Reference)...");
  room1 = new Room1_Mythology(engine);

  println("[Joined Gallery] Loading Room 2 (Our Team: team-new-gallery)...");
  room2 = new Room2_StudentTemplate(engine);

  println("[Joined Gallery] Loading Room 3 (The Unwritten Atlas)...");
  room3 = new Room3_UnwrittenAtlas(engine);

  room1NorthDoor = new Doorway("NORTH", 1, 2, room2.getRoomTitle(), 0.0f, 470.0f, -HALF_PI);
  room2SouthDoor = new Doorway("SOUTH", 2, 1, room1.getRoomTitle(), 0.0f, -470.0f, HALF_PI);
  room2NorthDoor = new Doorway("NORTH", 2, 3, room3.getRoomTitle(), 0.0f, 470.0f, -HALF_PI);
  room3SouthDoor = new Doorway("SOUTH", 3, 2, room2.getRoomTitle(), 0.0f, -470.0f, HALF_PI);

  println("[Joined Gallery] Setup complete! Press [1], [2], [3] or walk seamlessly through the doors.");
}

void checkPortalTransitions() {
  if (currentRoomId == 1) {
    if (engine.camX > -80.0f && engine.camX < 80.0f && engine.camZ < -600.0f) {
      currentRoomId = 2;
      engine.seamlessDoorwayStep(engine.camX, engine.camZ + ROOM12_SPACING, "Entered " + room2.getRoomTitle());
    }
  } else if (currentRoomId == 2) {
    if (engine.camX > -80.0f && engine.camX < 80.0f && engine.camZ > 600.0f) {
      currentRoomId = 1;
      engine.seamlessDoorwayStep(engine.camX, engine.camZ - ROOM12_SPACING, "Entered " + room1.getRoomTitle());
    } else if (engine.camX > -50.0f && engine.camX < 50.0f && engine.camZ < -560.0f) {
      currentRoomId = 3;
      engine.seamlessDoorwayStep(engine.camX, engine.camZ + ROOM23_SPACING, "Entered " + room3.getRoomTitle());
    }
  } else if (currentRoomId == 3) {
    if (engine.camX > -50.0f && engine.camX < 50.0f && engine.camZ > 600.0f) {
      currentRoomId = 2;
      engine.seamlessDoorwayStep(engine.camX, engine.camZ - ROOM23_SPACING, "Entered " + room2.getRoomTitle());
    }
  }
}

void draw() {
  // 1. Update camera & convert coordinates BEFORE rendering so crossing is 0-jump, 0-flash!
  engine.updateCamera(currentRoomId, room1, room2, room3);
  checkPortalTransitions();

  // 2. Begin 3D scene for the active room
  if (currentRoomId == 3) {
    engine.begin3DScene(color(61, 77, 93));
    room3.drawSky(engine);
    engine.restoreRoomLighting();
  } else {
    engine.begin3DScene();
  }

  Painting activePainting = null;
  Statue activeStatue = null;
  introCard = null;
  Doorway activeDoorway = null;
  String activeRoomTitle = "";
  String activeCurators = "";
  Statue s1 = null;
  Statue s2 = null;
  GalleryLight currentLight = null;

  if (currentRoomId == 1) {
    room1.display(engine);
    room1NorthDoor.display(engine);
    room1.drawSouthEntranceWall(engine);

    // North Portal -> Room 2
    if (engine.camZ >= -600.0f) {
      engine.beginPortalMasks();
      engine.writePortalMask(1, -90.0f, 90.0f, -110.0f, 130.0f, -600.0f, -1.0f);
      engine.finishPortalMasksAndClearDepth();
      engine.usePortal(1);
      pushMatrix();
      translate(0, 0, -ROOM12_SPACING);
      room2.displayInPortal(engine);
      popMatrix();
      engine.endPortals();
      engine.applyRoomLight(room1.getRoomLight(), false);
    }

    activePainting = room1.getActivePainting(engine.camX, engine.camZ);
    activeStatue = room1.getActiveStatue(engine.camX, engine.camZ);
    activeRoomTitle = room1.getRoomTitle();
    activeCurators = room1.getCuratorNames();
    s1 = room1.getWestFloorStatue();
    s2 = room1.getEastFloorStatue();
    currentLight = room1.getRoomLight();

    if (room1NorthDoor.isVisitorNearArchway(engine.camX, engine.camZ)) {
      activeDoorway = room1NorthDoor;
    }

  } else if (currentRoomId == 2) {
    room2.display(engine);
    room2SouthDoor.display(engine);

    boolean drawSouthPortal = (engine.camZ <= 600.0f);
    boolean drawNorthPortal = (engine.camZ >= -560.0f);
    if (drawSouthPortal || drawNorthPortal) {
      engine.beginPortalMasks();
      if (drawSouthPortal) {
        engine.writePortalMask(1, -90.0f, 90.0f, -110.0f, 130.0f, 600.0f, 1.0f);
      }
      if (drawNorthPortal) {
        engine.writePortalMask(2, -56.0f, 56.0f, -104.0f, 126.0f, -560.0f, -1.0f);
      }
      engine.finishPortalMasksAndClearDepth();

      if (drawSouthPortal) {
        engine.usePortal(1);
        pushMatrix();
        translate(0, 0, ROOM12_SPACING);
        room1.display(engine);
        room1.drawSouthEntranceWall(engine);
        popMatrix();
      }
      if (drawNorthPortal) {
        engine.usePortal(2);
        pushMatrix();
        translate(0, 0, -ROOM23_SPACING);
        room3.displayInPortal(engine);
        popMatrix();
      }
      engine.endPortals();
    }

    engine.applyRoomLight(room2.getRoomLight(), false);

    activePainting = room2.getActivePainting(engine.camX, engine.camZ);
    activeStatue = room2.getActiveStatue(engine.camX, engine.camZ);
    introCard = room2.getIntroCard(engine.camX, engine.camZ);
    activeRoomTitle = room2.getRoomTitle();
    activeCurators = room2.getCuratorNames();
    s1 = room2.getWestFloorStatue();
    s2 = room2.getEastFloorStatue();
    currentLight = room2.getRoomLight();

    if (room2SouthDoor.isVisitorNearArchway(engine.camX, engine.camZ)) {
      activeDoorway = room2SouthDoor;
    } else if (room2NorthDoor.isVisitorNearArchway(engine.camX, engine.camZ)) {
      activeDoorway = room2NorthDoor;
    }

  } else if (currentRoomId == 3) {
    room3.display(engine);
    room2.displayDoorFrameAt(engine, 600.0f);
    engine.restoreRoomLighting();

    if (engine.camZ <= 600.0f) {
      engine.beginPortalMasks();
      engine.writePortalMask(1, -56.0f, 56.0f, -104.0f, 126.0f, 600.0f, 1.0f);
      engine.finishPortalMasksAndClearDepth();
      engine.usePortal(1);
      pushMatrix();
      translate(0, 0, ROOM23_SPACING);
      room2.displayInPortal(engine);
      popMatrix();
      engine.endPortals();
      engine.applyRoomLight(room3.getRoomLight(), false);
    }

    activePainting = room3.getActivePainting(engine.camX, engine.camZ);
    activeStatue = room3.getActiveStatue(engine.camX, engine.camZ);
    if (activeStatue != null && !facesExhibit(activeStatue.getX(), activeStatue.getZ())) {
      activeStatue = null;
    }
    if (activePainting != null && !facesExhibit(activePainting.getX(), activePainting.getZ())) {
      activePainting = null;
    }
    if (activePainting != null || activeStatue != null) {
      introCard = room3.getIntroCard(activePainting, activeStatue);
    }
    activeRoomTitle = room3.getRoomTitle();
    activeCurators = room3.getCuratorNames();
    s1 = room3.getWestFloorStatue();
    s2 = room3.getEastFloorStatue();
    currentLight = room3.getRoomLight();

    if (sin(engine.yaw) > 0.25f && room3SouthDoor.isVisitorNearArchway(engine.camX, engine.camZ)) {
      activeDoorway = room3SouthDoor;
    }
  }

  // At a doorway the engine's prompt sits where the large card would be:
  // then the engine's own small card shows instead
  if (activeDoorway != null) {
    introCard = null;
  }
  // The large card replaces the engine's small one for that work. When [I]
  // has hidden it, the engine's folded bar shows ("Press [I] ...").
  if (introCard != null && introCardShown) {
    activePainting = null;
    activeStatue = null;
  }
  engine.drawHUD(currentRoomId, activeRoomTitle, activeCurators, activePainting, activeStatue, activeDoorway, s1, s2, currentLight);
  if (introCard != null && introCardShown) {
    hint(DISABLE_DEPTH_TEST);
    camera();
    ortho();
    noLights();
    image(introCard, 22, height - 48 - introCard.height);
    hint(ENABLE_DEPTH_TEST);
  }
}

void keyPressed() {
  engine.handleKeyPressed(key, keyCode);
  if (key == 'i' || key == 'I') {
    introCardShown = !introCardShown;
  }

  GalleryLight activeLight = (currentRoomId == 1) ? room1.getRoomLight()
                           : (currentRoomId == 2) ? room2.getRoomLight()
                                                  : room3.getRoomLight();
  if (activeLight != null) {
    if (key == 'l' || key == 'L') {
      activeLight.cyclePreset();
      engine.showToast("Light Preset -> " + activeLight.getFormattedSummary(), 140);
    } else if (key == '[' || key == '-') {
      activeLight.adjustIntensity(-0.05f);
      engine.showToast("Dimmed Light -> " + activeLight.getFormattedSummary(), 110);
    } else if (key == ']' || key == '=' || key == '+') {
      activeLight.adjustIntensity(0.05f);
      engine.showToast("Brightened Light -> " + activeLight.getFormattedSummary(), 110);
    }
  }

  if (key == '1') {
    currentRoomId = 1;
    engine.teleportVisitor(0, 260, -HALF_PI, "Teleported to " + room1.getRoomTitle());
  } else if (key == '2') {
    currentRoomId = 2;
    engine.teleportVisitor(0, 260, -HALF_PI, "Teleported to " + room2.getRoomTitle());
  } else if (key == '3') {
    currentRoomId = 3;
    engine.teleportVisitor(0, 440, -HALF_PI, "Teleported to " + room3.getRoomTitle());
    engine.pitch = -0.08f;
  }
}

boolean facesExhibit(float x, float z) {
  float dx = x - engine.camX;
  float dz = z - engine.camZ;
  float forward = dx * cos(engine.yaw) + dz * sin(engine.yaw);
  return forward > 0.42f * sqrt(dx * dx + dz * dz);
}

void keyReleased() {
  engine.handleKeyReleased(key, keyCode);
}

void mouseDragged() {
  engine.handleMouseDragged();
}
