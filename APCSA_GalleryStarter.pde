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

// Exhibition Auto-Tour ([T] to start/stop; any walk/look/room key yields to manual control)
boolean autoTourActive = false;
int tourShot = 6;              // starts at Room 2 entrance when launched in Room 2
float tourElapsed = 0.0f;
int tourLastMillis = 0;
final int TOUR_SHOT_COUNT = 25;
float tourTargetX = 0.0f;
float tourTargetZ = 0.0f;
float tourLookTargetX = 0.0f;
float tourLookTargetY = -15.0f;
float tourLookTargetZ = 0.0f;
float tourShotDuration = 4.0f;
int tourShotRoom = 2;
boolean tourIsPortalShot = false;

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

  println("[Joined Gallery] Setup complete! Press [1]/[2]/[3] to switch rooms, [T] for Auto-Tour.");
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
  // 1. Update camera (Auto-Tour or manual) & convert portal coordinates BEFORE rendering
  if (autoTourActive) {
    updateAutoTour();
  } else {
    engine.updateCamera(currentRoomId, room1, room2, room3);
  }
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

    // North Portal -> Room 2 (only render when facing North doorway)
    if (engine.camZ >= -600.0f && isPortalInView(-90.0f, 90.0f, -600.0f)) {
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

    boolean drawSouthPortal = (engine.camZ <= 600.0f) && isPortalInView(-90.0f, 90.0f, 600.0f);
    boolean drawNorthPortal = (engine.camZ >= -560.0f) && room2.isExitDoorOpen()
                           && isPortalInView(-56.0f, 56.0f, -560.0f);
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

    // Only render Room 2 portal when the South white door is open and in view
    if (engine.camZ <= 600.0f && room2.isExitDoorOpen() && isPortalInView(-56.0f, 56.0f, 600.0f)) {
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
    activeRoomTitle = room3.getRoomTitle();
    activeCurators = room3.getCuratorNames();
    s1 = room3.getWestFloorStatue();
    s2 = room3.getEastFloorStatue();
    currentLight = room3.getRoomLight();

    if (sin(engine.yaw) > 0.25f && room3SouthDoor.isVisitorNearArchway(engine.camX, engine.camZ)) {
      activeDoorway = room3SouthDoor;
    }
  }

  engine.drawHUD(currentRoomId, activeRoomTitle, activeCurators, activePainting, activeStatue, activeDoorway, s1, s2, currentLight);
  if (autoTourActive) {
    drawAutoTourBadge();
  }
}

void keyPressed() {
  if (key == 't' || key == 'T') {
    if (autoTourActive) {
      stopAutoTour("Auto-Tour stopped — manual control");
    } else {
      startAutoTour();
    }
    return;
  }

  // Any manual movement, turn, or room-jump key gracefully yields control from Auto-Tour
  boolean manualNavKey = (key == 'w' || key == 'W' || key == 's' || key == 'S'
                       || key == 'a' || key == 'A' || key == 'd' || key == 'D'
                       || key == 'q' || key == 'Q' || key == 'e' || key == 'E'
                       || key == 'v' || key == 'V'
                       || key == '1' || key == '2' || key == '3'
                       || (key == CODED && (keyCode == UP || keyCode == DOWN || keyCode == LEFT || keyCode == RIGHT)));
  if (autoTourActive && manualNavKey) {
    stopAutoTour("Auto-Tour paused — manual control");
  }

  engine.handleKeyPressed(key, keyCode);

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

// Conservative horizontal frustum check for a doorway portal spanning [x1, x2] at portalZ.
// Uses cos(60 deg) = 0.50 (wider than the 42.7 deg true half-FOV) so portals never pop in.
boolean isPortalInView(float x1, float x2, float portalZ) {
  float fx = cos(engine.yaw);
  float fz = sin(engine.yaw);
  return isPointInViewCone(x1, portalZ, fx, fz)
      || isPointInViewCone(0.0f, portalZ, fx, fz)
      || isPointInViewCone(x2, portalZ, fx, fz);
}

boolean isPointInViewCone(float px, float pz, float fx, float fz) {
  float dx = px - engine.camX;
  float dz = pz - engine.camZ;
  float distSq = dx * dx + dz * dz;
  if (distSq < 1600.0f) return true; // within 40 units of doorway: always render
  float dot = dx * fx + dz * fz;
  return dot > 0.0f && (dot * dot) > 0.25f * distSq; // cos(60 deg)^2 = 0.25
}

void keyReleased() {
  engine.handleKeyReleased(key, keyCode);
}

void mouseDragged() {
  if (autoTourActive) {
    stopAutoTour("Auto-Tour paused — manual control");
  }
  engine.handleMouseDragged();
}


// ============================================================================
// EXHIBITION AUTO-TOUR (Continuous [V]-Style Cinematic Glide Across 3 Rooms)
// Never hard-stops: uses [V] full-frame viewing distances, dynamic 3D pitch
// (looking up at tall works / arches / sky, down at sculptures / water),
// gentle lateral painting sweeps, and curved [V]-style 3D statue orbits.
// ============================================================================
void startAutoTour() {
  autoTourActive = true;
  tourElapsed = 0.0f;
  tourLastMillis = millis();
  if (currentRoomId == 1) {
    tourShot = 0;
  } else if (currentRoomId == 3) {
    tourShot = 15;
  } else {
    tourShot = 6;
  }
  engine.showToast("Auto-Tour ON — press [T] or move to stop", 150);
}

void stopAutoTour(String message) {
  autoTourActive = false;
  tourElapsed = 0.0f;
  engine.showToast(message, 120);
}

void updateAutoTour() {
  int now = millis();
  float dt = constrain((now - tourLastMillis) / 1000.0f, 0.001f, 0.05f);
  tourLastMillis = now;

  if (engine.toastTimer > 0) {
    engine.toastTimer--;
  }

  // Evaluate current shot at current progress to check room ownership
  evaluateTourShot(tourShot, 0.0f);
  if (currentRoomId != tourShotRoom) {
    // Just crossed a doorway portal into the next room: advance seamlessly!
    tourShot = (tourShot + 1) % TOUR_SHOT_COUNT;
    tourElapsed = 0.0f;
    evaluateTourShot(tourShot, 0.0f);
    if (currentRoomId != tourShotRoom) {
      if (currentRoomId == 1) tourShot = 0;
      else if (currentRoomId == 3) tourShot = 15;
      else tourShot = 6;
      evaluateTourShot(tourShot, 0.0f);
    }
  }

  // Evaluate shot at current progress first to measure arrival distance
  float rawT = (tourShotDuration > 0.01f) ? constrain(tourElapsed / tourShotDuration, 0.0f, 1.0f) : 1.0f;
  evaluateTourShot(tourShot, rawT);

  float remDx = tourTargetX - engine.camX;
  float remDz = tourTargetZ - engine.camZ;
  float remDist = sqrt(remDx * remDx + remDz * remDz);

  // While transitioning across the room between artworks, advance the shot clock
  // slowly so the transition feels calm and unhurried, and the full sweep plays on arrival.
  float clockRate = (tourIsPortalShot || remDist < 85.0f) ? 1.0f : 0.20f;
  tourElapsed += dt * clockRate;
  rawT = (tourShotDuration > 0.01f) ? constrain(tourElapsed / tourShotDuration, 0.0f, 1.0f) : 1.0f;
  evaluateTourShot(tourShot, rawT);

  // Smooth Steadicam tracking with capped transition speed (no fast zip or whip-pan!)
  float posRate = tourIsPortalShot ? 2.8f : 1.65f;
  float rotRate = 2.0f;
  float posAlpha = 1.0f - exp(-posRate * dt);
  float rotAlpha = 1.0f - exp(-rotRate * dt);

  float stepX = (tourTargetX - engine.camX) * posAlpha;
  float stepZ = (tourTargetZ - engine.camZ) * posAlpha;
  float stepLen = sqrt(stepX * stepX + stepZ * stepZ);
  float maxMoveStep = (tourIsPortalShot ? 185.0f : 140.0f) * dt;
  if (stepLen > maxMoveStep && stepLen > 0.0001f) {
    float s = maxMoveStep / stepLen;
    stepX *= s;
    stepZ *= s;
  }
  engine.camX += stepX;
  engine.camZ += stepZ;

  // Dynamic 3D yaw & pitch aimed directly at the 3D look target (real 抬头 / 低头!)
  float lookDx = tourLookTargetX - engine.camX;
  float lookDy = tourLookTargetY - engine.camY;
  float lookDz = tourLookTargetZ - engine.camZ;
  float horizDist = max(12.0f, sqrt(lookDx * lookDx + lookDz * lookDz));
  float desiredYaw = atan2(lookDz, lookDx);
  float desiredPitch = constrain(atan2(lookDy, horizDist), -0.45f, 0.45f);

  float yawStep = wrapAngleDiff(desiredYaw - engine.yaw) * rotAlpha;
  float maxYawStep = 0.95f * dt; // ~54 deg/sec max turn -> calm, cinematic pan
  yawStep = constrain(yawStep, -maxYawStep, maxYawStep);
  engine.yaw += yawStep;

  float pitchStep = (desiredPitch - engine.pitch) * rotAlpha;
  float maxPitchStep = 0.45f * dt;
  pitchStep = constrain(pitchStep, -maxPitchStep, maxPitchStep);
  engine.pitch += pitchStep;

  // Advance immediately when shot finishes (no dead stop!).
  // Portal shots keep gliding gently until checkPortalTransitions() switches rooms.
  if (tourElapsed >= tourShotDuration && !tourIsPortalShot) {
    tourShot = (tourShot + 1) % TOUR_SHOT_COUNT;
    tourElapsed = 0.0f;
  }
}

// [V]-style full-frame painting shot: computes exact full-frame distance from
// the 60-deg lens, glides smoothly parallel to the wall without stopping, and
// gently tilts pitch from upper canvas to lower canvas/plaque so 100% is visible.
void setPaintingShot(int roomId, float duration, float t,
                     String wallSide, float artX, float artY, float artZ,
                     float artW, float artH, float maxBack, float lateralSweep) {
  tourShotRoom = roomId;
  tourShotDuration = duration;
  tourIsPortalShot = false;

  float halfLens = tan(PI / 6.0f);
  float aspect = (float) width / (float) height;
  float back = max(artH * 0.86f / halfLens, artW * 0.82f / (halfLens * aspect));
  if (maxBack > 0.0f) {
    back = min(back, maxBack);
  }

  float outX = 0.0f;
  float outZ = 0.0f;
  float tangX = 0.0f;
  float tangZ = 0.0f;
  if (wallSide.equals("WEST")) {
    outX = 1.0f; tangZ = -1.0f;
  } else if (wallSide.equals("EAST")) {
    outX = -1.0f; tangZ = 1.0f;
  } else if (wallSide.equals("NORTH")) {
    outZ = 1.0f; tangX = 1.0f;
  } else {
    outZ = -1.0f; tangX = -1.0f;
  }

  float u = t * t * (3.0f - 2.0f * t);
  float shift = lerp(-lateralSweep, lateralSweep, u);
  // Subtle dolly-in then out (+14 -> -6 -> +10) so the camera always feels alive
  float depthWave = 10.0f * cos(t * TWO_PI);

  tourTargetX = artX + outX * (back + depthWave) + tangX * shift;
  tourTargetZ = artZ + outZ * (back + depthWave) + tangZ * shift;
  tourLookTargetX = artX + tangX * (shift * 0.22f);
  tourLookTargetY = artY + lerp(-14.0f, 10.0f, u);
  tourLookTargetZ = artZ + tangZ * (shift * 0.22f);
}

// [V]-style continuous 3D statue orbit: sweeps a smooth curved arc around the
// sculpture while gently tilting pitch up/down to showcase full 3D silhouette.
void setStatueOrbitShot(int roomId, float duration, float t,
                        float sx, float sz, float radius,
                        float angleStart, float angleEnd,
                        float lookYStart, float lookYEnd) {
  tourShotRoom = roomId;
  tourShotDuration = duration;
  tourIsPortalShot = false;

  float u = t * t * (3.0f - 2.0f * t);
  float angle = lerp(angleStart, angleEnd, u);
  tourTargetX = sx + radius * cos(angle);
  tourTargetZ = sz + radius * sin(angle);
  tourLookTargetX = sx;
  tourLookTargetY = lerp(lookYStart, lookYEnd, u);
  tourLookTargetZ = sz;
}

// Continuous panorama / corridor / portal-crossing shot with smooth 3D look sweep.
void setGlideShot(int roomId, float duration, float t, boolean isPortal,
                  float x0, float z0, float x1, float z1,
                  float lx0, float ly0, float lz0,
                  float lx1, float ly1, float lz1) {
  tourShotRoom = roomId;
  tourShotDuration = duration;
  tourIsPortalShot = isPortal;

  float u = isPortal ? t : (t * t * (3.0f - 2.0f * t));
  tourTargetX = lerp(x0, x1, u);
  tourTargetZ = lerp(z0, z1, u);
  tourLookTargetX = lerp(lx0, lx1, u);
  tourLookTargetY = lerp(ly0, ly1, u);
  tourLookTargetZ = lerp(lz0, lz1, u);
}

void evaluateTourShot(int shot, float t) {
  switch (shot) {
    // ---- ROOM 1 (Botticelli Reference) ----
    case 0: // Room 1 entrance panorama: look slightly up at coffered ceiling & archway
      setGlideShot(1, 3.6f, t, false, 0, 340, -120, 140, 0, -90, -250, -350, -20, 0);
      break;
    case 1: // Primavera (West wall, w=310, h=205, y=-15)
      setPaintingShot(1, 4.4f, t, "WEST", -492, -15, 0, 310, 205, 340, 34);
      break;
    case 2: // Venus de' Medici statue orbit (West pedestal -210, -190)
      setStatueOrbitShot(1, 4.4f, t, -210, -190, 165, 1.55f, 0.25f, 15, -20);
      break;
    case 3: // Palette of King Narmer orbit (East pedestal +210, -190)
      setStatueOrbitShot(1, 4.4f, t, 210, -190, 165, 2.85f, 1.55f, 15, -18);
      break;
    case 4: // The Birth of Venus (East wall, w=290, h=190, y=-15)
      setPaintingShot(1, 4.4f, t, "EAST", 492, -15, 0, 290, 190, 340, 34);
      break;
    case 5: // Approach & glide seamlessly through Room 1 North Archway -> Room 2
      setGlideShot(1, 4.2f, t, true, 140, -220, 0, -645, 0, -35, -750, 0, -25, -950);
      break;

    // ---- ROOM 2 (Our Team: nature) ----
    case 6: // Room 2 meadow entrance panorama: tilt up toward sky & hills, then toward West wing
      setGlideShot(2, 4.0f, t, false, 0, 460, -100, 355, 0, -135, -200, -380, -65, 320);
      break;
    case 7: // Work I: THE CUT (West wall, y=-60, w=160, h=200 -> full branch frame + label!)
      setPaintingShot(2, 4.6f, t, "WEST", -466, -60, 365, 160, 200, 300, 28);
      break;
    case 8: // Cy's Water Stone Sculpture: [V]-style orbit looking down into ripples & water drops!
      setStatueOrbitShot(2, 5.2f, t, -180, 0, 175, 2.30f, 4.25f, 18, -12);
      break;
    case 9: // Work II: THE OVERGROWN (West wall, y=-60, w=320, h=196 -> full wide frame!)
      setPaintingShot(2, 4.8f, t, "WEST", -466, -60, -129, 320, 196, 295, 28);
      break;
    case 10: // Work III: THE COEXIST (North-West wall, y=-50, w=164, h=200 -> full acrylic frame!)
      setPaintingShot(2, 4.6f, t, "NORTH", -398, -50, -566, 164, 200, 300, 30);
      break;
    case 11: // Qxy's Cabinet (Wrong Classification): smooth [V]-style curved orbit across front!
      setStatueOrbitShot(2, 5.2f, t, 180, 0, 175, -1.95f, 1.95f, -18, 12);
      break;
    case 12: // Qxy's Dragon (Rhodophaga insectivora, East wall, y=-50, w=290, h=132)
      setPaintingShot(2, 4.6f, t, "EAST", 466, -50, 0, 290, 132, 210, 32);
      break;
    case 13: // Smooth approach to North white door (slow glide so door swings open into dusk!)
      setGlideShot(2, 3.8f, t, false, 180, -210, 0, -405, 0, -65, -620, 0, -35, -800);
      break;
    case 14: // Continuous glide straight through open white door -> Room 3!
      setGlideShot(2, 2.2f, t, true, 0, -415, 0, -610, 0, -35, -850, 0, -60, -1000);
      break;

    // ---- ROOM 3 (The Unwritten Atlas) ----
    case 15: // Dusk Courtyard panorama: tilt UP to showcase bronze arch, sunset sun & evening sky!
      setGlideShot(3, 4.2f, t, false, 0, 490, -120, 250, 0, -165, -700, -350, -35, 30);
      break;
    case 16: // West Painting: Leporungula (w=415, h=195, diagonal clear view South of West plinth!)
      setGlideShot(3, 4.6f, t, false, -210, 165, -245, 75, -492, -45, 10, -492, -18, -20);
      break;
    case 17: // Ethereal Woman sculpture: smooth curved orbit looking gently down & up!
      setStatueOrbitShot(3, 5.0f, t, -165, 0, 165, 1.55f, -0.85f, 18, -16);
      break;
    case 18: // North-Left Painting: Interwoven Life (w=192, h=224, y=-30 -> full frame!)
      setPaintingShot(3, 4.6f, t, "NORTH", -280, -30, -592, 192, 224, 325, 30);
      break;
    case 19: // Bronze Arch & Dusk Sun panorama: slow tilt UP toward glowing sunset!
      setGlideShot(3, 3.8f, t, false, -90, -290, 45, -220, 0, -130, -750, 40, -185, -900);
      break;
    case 20: // Fantasy Gown 3D garment: smooth curved orbit from hem up to shoulders!
      setStatueOrbitShot(3, 5.2f, t, 165, 0, 175, 2.35f, 4.05f, 22, -32);
      break;
    case 21: // East Painting: Volanpisces (w=415, h=195, clear diagonal view South of East plinth!)
      setGlideShot(3, 4.6f, t, false, 245, 75, 210, 175, 492, -45, -15, 492, -18, 20);
      break;
    case 22: // South-Right Painting: Nature Reclaims (organic vine frame, w=210, h=216, y=-30!)
      setPaintingShot(3, 4.8f, t, "SOUTH", 258, -30, 592, 210, 216, 315, 32);
      break;
    case 23: // Slow glide toward South white door (opens into Room 2's meadow!) & cross!
      setGlideShot(3, 4.6f, t, true, 120, 340, 0, 650, 0, -45, 750, 0, -30, 950);
      break;

    // ---- RETURN GLIDE THROUGH ROOM 2 -> ROOM 1 (Loops back to Shot 0!) ----
    default:
      setGlideShot(2, 6.2f, t, true, 0, -420, 0, 650, 0, -70, 500, 0, -20, 950);
      break;
  }
}

float wrapAngleDiff(float diff) {
  while (diff > PI) diff -= TWO_PI;
  while (diff < -PI) diff += TWO_PI;
  return diff;
}

void drawAutoTourBadge() {
  hint(DISABLE_DEPTH_TEST);
  camera();
  ortho();
  noLights();
  textFont(engine.uiFont);
  noStroke();
  fill(20, 26, 28, 220);
  rect(width - 216, height - 74, 196, 30, 6);
  stroke(216, 174, 118, 210);
  strokeWeight(1.2f);
  noFill();
  rect(width - 216, height - 74, 196, 30, 6);
  float pulse = 0.55f + 0.45f * sin(millis() * 0.005f);
  noStroke();
  fill(116, 220, 148, 255 * pulse);
  ellipse(width - 199, height - 59, 8, 8);
  fill(244, 230, 196);
  textAlign(LEFT, CENTER);
  textSize(12);
  text("AUTO-TOUR  ([T] Stop)", width - 187, height - 59);
  hint(ENABLE_DEPTH_TEST);
}
