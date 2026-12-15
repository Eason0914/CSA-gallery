// ============================================================================
// Room2_StudentTemplate.pde — Team new Gallery() Curated Room (AP CSA Units 1-3)
// Theme: an open meadow gallery. The 2D works hang on three freestanding white
// walls in the grass (art team sketch 2026-12-09): works 1 + 2 share the West
// wall, work 3 has its own short wall beside a freestanding exit door. Each
// work has its own frame: lashed branches (1), museum metal + white mat (2),
// clear acrylic (3). Story arc = human overdevelopment -> nature reclaims what
// we built -> a balance where both live together.
// ============================================================================
// AP CSA UNITS 1-3 COMPLIANCE (NO UNIT 4 ARRAYS / ARRAYLISTS):
// - Unit 1: Primitives, Math (sin/cos/sqrt/floor), String, calling object methods
// - Unit 2: for-loops (stepping-stone path, ruined pillar stumps, nested loops that
//           build the sky / hills / grass), if/else-if/else proximity selection,
//           compound booleans (&&, ||, !) for collision and grass placement
// - Unit 3: Private encapsulation, composition (4 Paintings, 2 Statues,
//           1 GalleryLight), overloaded constructors chained with this(...)
// ============================================================================
// MERGE NOTE: the sky dome, clouds, valley and mountains reach outside this room's
// X [-500, 500] / Z [-600, 600] footprint. To stay out of other rooms:
// - land is flat (y = 130.5, just under a neighbour's floor at y = 130) inside
//   the North/South corridor until |z| > 1830, past the neighbours' far walls;
// - when this room is only drawn as a NEIGHBOUR of the visitor's room, it draws
//   just the half of the sky/land that faces away from the visitor's room, so
//   it never cuts through the room on the visitor's other side;
// - showDistantLandscape = false turns all of it off (footprint-only fallback).
// ============================================================================

class Room2_StudentTemplate {
  // === Named constants (Unit 1: final variables) ===
  // Layout numbers used in more than one place get a name, so they can never
  // drift apart (a "magic number" written twice is easy to change only once).
  private final float STATUE_X = 180.0f;        // cy's sculpture at -180, qxy's at +180 (z = 0)
  private final float DOOR_Z = -560.0f;         // the freestanding exit door (just
                                                // in front of a teacher North archway)
  private final int RING_STONES = 28;           // stepping stones around the oval path
  private final float RING_RADIUS_X = 320.0f;   // oval path: half-width (East-West)
  private final float RING_RADIUS_Z = 360.0f;   // oval path: half-length (North-South)
  private final float GATE_START_Z = 405.0f;    // first gate stone (North and South)
  private final float GATE_STEP_Z = 45.0f;      // spacing of the gate stones
  private final float WALL_THICKNESS = 26.0f;   // the white gallery walls
  private final float WEST_WALL_X = -479.0f;    // West wall: works I + II
  private final float WEST_WALL_Z = 16.0f;      // z = -498 .. +530 (longer on
  private final float WEST_WALL_LENGTH = 1028.0f; // 2026-12-12 for the intro labels)
  private final float NW_WALL_X = -310.0f;      // North-West wall: work III
  private final float NW_WALL_Z = -579.0f;      // x = -498 .. -122 (clear of a
                                                // teacher North archway, |x| <= 115)
  private final float NW_WALL_LENGTH = 376.0f;
  // cy's intro labels (clear acrylic, to the right of each work)
  private final float INTRO_W = 160.0f;         // wall label width (bilingual: English
                                                // left, Chinese right; height from the text)
  private final float STAND_X = -165.0f;        // slanted stand for cy's sculpture
  private final float STAND_Z = 235.0f;        // slanted plate reaches z >= 176 > orbit 175
  private final float EAST_WALL_X = 479.0f;     // East wall: qxy's work
  private final float EAST_WALL_Z = -80.0f;     // runs z = -360..+200 (longer to the
  private final float EAST_WALL_LENGTH = 560.0f; // North for qxy's label)

  // Work numbers (used to look up each work's size and for [V] viewing)
  private final int VIEW_NONE = 0;
  private final int WORK_I = 1;          // westSouthPainting, branch frame
  private final int WORK_II = 2;         // westPainting, museum frame
  private final int WORK_III = 3;        // northLeftPainting, acrylic frame
  private final int QXY_PAINTING = 4;    // eastPainting
  private final int CY_STATUE = 5;       // westFloorStatue
  private final int QXY_STATUE = 6;      // eastFloorStatue

  // === STUDENT TODO 1 (AP CSA Unit 3: Class Creation & Encapsulation) ===
  private String roomTitle;
  private String curatorNames;

  // 4 Individual Wall Paintings (no Unit 4 arrays)
  // westSouthPainting = work 1, westPainting = work 2 (both on the West wall),
  // northLeftPainting = work 3 (North-West wall, beside the exit door),
  // eastPainting = qxy's dragon illustration (East wall)
  private Painting westPainting;
  private Painting eastPainting;
  private Painting northLeftPainting;
  private Painting westSouthPainting;

  // Wall labels under each work, made once by the engine (we draw our own
  // frames, so the engine's built-in gold frame + label are not used)
  private PImage westPlaque;
  private PImage eastPlaque;
  private PImage northLeftPlaque;
  private PImage westSouthPlaque;

  // cy's full introductions (her own text), drawn once into images at
  // start-up and shown on clear acrylic labels: works I, II, III, sculpture
  private PImage introWorkI;
  private PImage introWorkII;
  private PImage introWorkIII;
  private PImage introSculpture;
  private PImage introQxyPainting;
  private PImage introQxyStatue;
  // The same introductions as large on-screen cards (bottom left), shown
  // by the main sketch when the visitor stands at one of cy's works
  private PImage cardWorkI;
  private PImage cardWorkII;
  private PImage cardWorkIII;
  private PImage cardSculpture;
  private PImage cardQxyPainting;
  private PImage cardQxyStatue;

  // 2 Individual Floor Statues placed at (x, z) coordinates
  private Statue westFloorStatue;   // cy's 3D work
  private Statue eastFloorStatue;   // qxy's 3D work

  // 1 GalleryLight Object Reference encapsulating the room's lighting condition
  private GalleryLight roomLight;

  // L1 custom decor: open-air meadow scenery, built ONCE in the constructor
  // and only re-drawn each frame (fast enough for the 10-room merge).
  private PShape skyNorth;
  private PShape skySouth;
  private PShape landNorth;
  private PShape landSouth;
  private PShape hillGrassNorth;
  private PShape hillGrassSouth;
  private PShape farRangeNorth;
  private PShape farRangeSouth;
  private PShape cloudsNorth;
  private PShape cloudsSouth;
  private PShape meadowGround;
  private PShape meadowProps;
  private PShape grassBand0;
  private PShape grassBand1;
  private PShape grassBand2;
  private PShape grassBand3;
  private PShape outerGrass0;   // the same 4 wind bands beyond the East/West edges
  private PShape outerGrass1;
  private PShape outerGrass2;
  private PShape outerGrass3;
  private boolean showDistantLandscape = true;
  private boolean portalRenderMode = false;

  // cy's sculpture base (cy's sketch 2026-12-10): a rough stone, wider at the
  // top than at the foot, holding still water on top; grass at its foot.
  private PShape cyStone;
  private PShape cyStoneGrass;
  private float cyStoneTop = 62.0f;   // y of the stone's top rim (floor is 130)
  // Stone + sculpture turned -90 degrees: the sculpture's front faces West,
  // parallel to work II, with the rising "wave" end to the South (cy's view
  // from work II, 2026-12-10)
  private float cyTurn = -HALF_PI;

  // Exit door in the style of the art team's reference (a lone, weathered
  // white door): peeling-paint overlay, ivy, and broken white-wall rubble.
  private PImage doorWear;
  private PShape doorIvy;
  private PShape doorRubble;
  private float doorOpen = 0.0f;   // 0 = shut, 1 = wide open (opens as visitors come near)
  private float doorSwing = 0.0f;  // the door's angle now (radians), for canMoveTo
  private float visitorLastX = 0.0f;   // where the visitor was last frame, in our
  private float visitorLastZ = 0.0f;   // room's coordinates (door collision, [V])
  private PShader toonShader;
  private PShader paintShader;
  private boolean shaderReady;
  private float sunsetAmount;   // 0 = midday, 1 = full sunset

  // One-key viewing (art team, 2026-12-10): press [V] near a work. A painting:
  // the camera glides to a straight-on view. A sculpture: the camera circles
  // it slowly (360 degrees). [V] again, or any walk key, ends the view.
  // Which work is being viewed: VIEW_NONE, WORK_I .. QXY_PAINTING, CY_STATUE
  // or QXY_STATUE (numbers 0-6, see the named constants at the top)
  private int viewWork = 0;
  private float orbitAngle = 0.0f;
  private int lastViewMillis = 0;
  private boolean vKeyWasDown = false;
  private String lastViewHint = "";

  // === STUDENT TODO 2 (AP CSA Unit 3: Constructor & Overloading) ===
  // Overloaded 1-parameter constructor (required by teacher integration) chains via this(...)
  public Room2_StudentTemplate(GalleryEngine engine) {
    this(engine, 1.15f);
  }

  // Full 2-parameter constructor: custom sunlight intensity (0.20f to 1.40f)
  public Room2_StudentTemplate(GalleryEngine engine, float sunIntensity) {
    // Kept short so the teacher's HUD boxes never cut it off (measured with
    // the engine's font): the Room 1 doorway prompt fits a title of about 26
    // characters, the top-left box about 55 for the curator line.
    this.roomTitle = "nature";
    this.curatorNames = "Curated by: Cao Yi, Qian Yixi, Wang Yixuan, Yan Zexuan";

    // Overloaded 11-argument custom RGB GalleryLight: the same soft evening
    // light as Room 3 (its NATURAL_DAYLIGHT colors, art team 2026-12-15).
    // The light sits high at y = -1500 so the engine's light-fixture box is
    // hidden far above the meadow (visitors can only look up about 56 degrees);
    // the stronger spot color makes up for the light being that far away.
    this.roomLight = new GalleryLight(
      "Courtyard Dusk",
      112, 114, 118,
      150, 148, 142,
      0.0f, -1500.0f, 0.0f,
      sunIntensity
    );

    // TODO 2A: 4 Painting objects, from the art team's sketch (2026-12-09).
    // x, z = the point on the wall surface where the work hangs; width/height
    // follow each image's pixel ratio (1639x2048, 2048x1253, 1678x2048) so
    // nothing is stretched. Titles and texts are drafts for the art team.
    this.westSouthPainting = new Painting(
      engine,
      "THE CUT",
      "Cao Yi",
      "2026, Digital illustration",
      "new_gallery/cy_work_1.jpg",
      "WEST",
      -466.0f, paintingY(WORK_I), 365.0f,
      paintingWidth(WORK_I), paintingHeight(WORK_I),
      false,
      "FORM & CONTENT: After Matisse's The Sorrows of the King and Fauvism. Cobalt blue and pale pink set off the dominant trunk; spotlights expose industrial logging tools hidden beneath it.",
      "CONTEXT: The tree stands for nature. The hidden tools reveal industrial encroachment, prompting reflection on excessive exploitation and the balance between humans and nature."
    );

    this.westPainting = new Painting(
      engine,
      "THE OVERGROWN",
      "Cao Yi",
      "2026, Digital illustration",
      "new_gallery/cy_work_2.jpg",
      "WEST",
      -466.0f, paintingY(WORK_II), -129.0f,
      paintingWidth(WORK_II), paintingHeight(WORK_II),
      false,
      "FORM & CONTENT: After Constructivism. Blue-green tones and diagonal light build three layers: foreground trees, an explorer on the water, and overgrown abandoned factories behind.",
      "CONTEXT: Nature is not passive: it uses power gathered over time to resist destruction and reclaim its place. Seen through the explorer's eyes, the work invites awe at nature's power."
    );

    this.northLeftPainting = new Painting(
      engine,
      "THE COEXIST",
      "Cao Yi",
      "2026, Digital illustration",
      "new_gallery/cy_work_3.jpg",
      "NORTH",
      -398.0f, paintingY(WORK_III), -566.0f,
      paintingWidth(WORK_III), paintingHeight(WORK_III),
      false,
      "FORM & CONTENT: After Naive Art, with flat simple forms and clear shadows: a top-down view of an underground pool ringed by fungi, ferns, moss and stones, with fish swimming below.",
      "CONTEXT: The pool's edge resembles a human profile, a symbol of balance. Nature's cycle goes on after human change; nature accepts humanity, prompting reflection on harmonious coexistence."
    );

    this.eastPainting = new Painting(
      engine,
      "Rhodophaga insectivora",
      "Qian Yixi",
      "2026, Digital illustration",
      "new_gallery/rhodophaga_insectivora.jpg",
      "EAST",
      466.0f, paintingY(QXY_PAINTING), 0.0f,
      paintingWidth(QXY_PAINTING), paintingHeight(QXY_PAINTING),
      false,
      "FORM & CONTENT: A natural-history plate shows an embryo, an adult with pink markings and spread wings, and a skeletal study of the dragon.",
      "CONTEXT: The pink-backed, insect-eating dragon is an invented species. The illustration uses the format of a field guide to make the imagined creature feel like a documented specimen."
    );

    createPlaques(engine);
    createIntroLabels();

    // TODO 2B: 2 Floor Statues side by side inside the stone ring path, at
    // x = -180 (cy) and x = +180 (qxy), z = 0 (moved in from +-200 on 2026-12-09).
    // 180 is the closest allowed: pedestal collision radius 72 keeps the
    // centre walkway X in [-100, +100] free. Their card zones (195 each) now
    // overlap a little in the middle, so getActiveStatue picks the nearer one.
    // Uses Full 11-parameter Statue constructor (cy's own water stone instead of the engine pedestal, rotation 0 = standing still):
    this.westFloorStatue = new Statue(
      engine,
      "CURRENT OF COEXISTENCE",
      "Cao Yi",
      "2026, 3D digital sculpture",
      "new_gallery/cy_sculpture.obj",
      -STATUE_X, 0.0f,
      "BLOCK",
      0.0f,
      "FORM & CONTENT: A school of glass-like fish in flattened, streamlined forms. Glass, a man-made material, stands for humanity reshaping nature and a renewed wish to unite with it.",
      "CONTEXT: Its transparency and fragility show humans becoming honest after recognizing past mistakes. The fish of the earlier illustrations take form, closing the cycle of coexistence."
    );

    // Keep the cabinet still so its front faces the South entrance. [V] lets visitors circle it.
    this.eastFloorStatue = new Statue(
      engine,
      "Wrong Classification",
      "Qian Yixi",
      "2026, Installation",
      "new_gallery/wrong_classification.obj",
      STATUE_X, 0.0f,
      "BLOCK",
      0.0f,
      "FORM & CONTENT: A cabinet holds five jars of specimens suspended in formalin. The objects blend features of animals, plants, minerals, organs and machines.",
      "CONTEXT: Blurred labels and measuring apparatus evoke a laboratory display. The specimens resist the categories suggested by the cabinet."
    );
    PShape cabinet = this.eastFloorStatue.getObjModel();
    if (cabinet != null) {
      // Processing loads the OBJ's material beside the model. Keep that style
      // if the engine's second texture lookup uses only the image's basename.
      cabinet.enableStyle();
    }

    // The HUD card shows a small picture of the active sculpture; the engine
    // makes a stand-in drawing (a little figure on a pedestal). Paint the
    // artists' own preview pictures over it (same image object, so this
    // works with the teacher's unchanged engine).
    usePreviewPicture(this.westFloorStatue, "new_gallery/cy_sculpture_preview.jpg");
    usePreviewPicture(this.eastFloorStatue, "new_gallery/wrong_classification_preview.jpg");

    // TODO 2C (L1 decor): build the open-air scenery once (the constructor
    // runs one time; display() runs 50-60 times a second, so all the heavy
    // shape building happens here).
    buildScenery();
    loadShaders(engine);
    this.sunsetAmount = 0.4f;
    buildMeadow();
    this.cyStone = buildCyStone();
    this.cyStoneGrass = buildCyStoneGrass();
    buildDoorDecor();
  }

  // Sky, distant land, hill grass, far mountains and clouds (each in a North
  // and a South half, see wantNorthHalf / wantSouthHalf)
  private void buildScenery() {
    this.skyNorth = buildSkyDome(-1);
    this.skySouth = buildSkyDome(1);
    PImage landTexture = paintLandDetail();
    this.landNorth = buildDistantLand(-1, landTexture);
    this.landSouth = buildDistantLand(1, landTexture);
    this.hillGrassNorth = buildHillGrass(-1);
    this.hillGrassSouth = buildHillGrass(1);
    PImage farRange = paintMountainRange();
    this.farRangeNorth = buildRangeBand(-1, farRange, 2150.0f, -1350.0f, 400.0f);
    this.farRangeSouth = buildRangeBand(1, farRange, 2150.0f, -1350.0f, 400.0f);
    PImage cloudAtlas = buildCloudAtlas();
    this.cloudsNorth = buildCloudCards(-1, cloudAtlas);
    this.cloudsSouth = buildCloudCards(1, cloudAtlas);
  }

  // Comic shader: only used if all four files are really there (otherwise the
  // room falls back to plain lighting instead of crashing the merged museum)
  private void loadShaders(GalleryEngine engine) {
    File toonFrag = new File(engine.app.dataPath("new_gallery/toon_frag.glsl"));
    File toonVert = new File(engine.app.dataPath("new_gallery/toon_vert.glsl"));
    File paintFrag = new File(engine.app.dataPath("new_gallery/paint_frag.glsl"));
    File paintVert = new File(engine.app.dataPath("new_gallery/paint_vert.glsl"));
    this.shaderReady = toonFrag.exists() && toonVert.exists() && paintFrag.exists() && paintVert.exists();
    if (this.shaderReady) {
      this.toonShader = loadShader("new_gallery/toon_frag.glsl", "new_gallery/toon_vert.glsl");
      this.paintShader = loadShader("new_gallery/paint_frag.glsl", "new_gallery/paint_vert.glsl");
    }
  }

  // The meadow inside the room: painted ground, rocks, and the grass in four
  // wind bands (each band sways a little out of step with the others)
  private void buildMeadow() {
    this.meadowGround = buildMeadowGround(paintMeadowGround());
    this.meadowProps = buildMeadowProps();
    this.grassBand0 = buildGrassField(0);
    this.grassBand1 = buildGrassField(1);
    this.grassBand2 = buildGrassField(2);
    this.grassBand3 = buildGrassField(3);
    this.outerGrass0 = buildOuterGrass(0);
    this.outerGrass1 = buildOuterGrass(1);
    this.outerGrass2 = buildOuterGrass(2);
    this.outerGrass3 = buildOuterGrass(3);
  }

  // The exit door's peeling paint, ivy and brick rubble
  private void buildDoorDecor() {
    this.doorWear = paintDoorWear();
    this.doorIvy = buildDoorIvy();
    this.doorRubble = buildDoorRubble();
  }

  // The small wall labels under each painting, made once (not every frame)
  private void createPlaques(GalleryEngine engine) {
    this.westSouthPlaque = engine.createWallPlaqueTexture(this.westSouthPainting.getTitle(),
        this.westSouthPainting.getArtist(), this.westSouthPainting.getYearAndMedium());
    this.westPlaque = engine.createWallPlaqueTexture(this.westPainting.getTitle(),
        this.westPainting.getArtist(), this.westPainting.getYearAndMedium());
    this.northLeftPlaque = engine.createWallPlaqueTexture(this.northLeftPainting.getTitle(),
        this.northLeftPainting.getArtist(), this.northLeftPainting.getYearAndMedium());
    this.eastPlaque = engine.createWallPlaqueTexture(this.eastPainting.getTitle(),
        this.eastPainting.getArtist(), this.eastPainting.getYearAndMedium());
  }

  // cy's introductions, word for word from her bilingual document
  // (2026-12-15: teacher asked for English and Chinese; English on the left,
  // Chinese on the right of the same clear plate). Each one is drawn once
  // into an image; display() only shows the images.
  private void createIntroLabels() {
    PFont regular = createFont("SansSerif", 24, true);
    PFont bold = new PFont(new java.awt.Font("SansSerif", java.awt.Font.BOLD, 48), true);
    PFont chinese = chineseFont();
    setIntro(WORK_I, regular, bold, chinese, "THE CUT", "\u300a\u4f10\u300b", "2026/11/29",
        "Digital Illustration. Referring to Matisse's \"The Sorrows of the King\" and Fauvism, using high-saturation contrasting colors.",
        "Cobalt blue and pale pink backgrounds contrast to highlight the trunk. The tree symbolizes nature, dominating the frame. Several spotlights expose the industrial logging tools hidden beneath the tree trunk, revealing industrial encroachment, which prompts reflection on excessive exploitation, guiding viewers to consider the balance between humans and nature.",
        "数字插画。借鉴亨利·马蒂斯（Matisse）的《国王的悲伤》与野兽派（Fauvism）风格，运用高饱和度的对比色彩。",
        "钴蓝与淡粉的背景形成鲜明对比，凸显出画面主体的树干。大树象征自然，占据着画面的主导地位。数道聚光灯照亮了隐藏在树干下方的工业的伐木工具，揭示出工业文明的侵蚀与扩张，以此引发人们对过度开采的反思，引导观者重新审视人与自然之间的平衡。");
    setIntro(WORK_II, regular, bold, chinese, "THE OVERGROWN", "\u300a\u8513\u300b", "2026/12/3",
        "Digital Illustration. Referring to Constructivism with a semi-realistic style and multi-layered spatial composition.",
        "Using large areas of blue-green tones and diagonal light, the work creates three layers: foreground trees, midground water with an explorer, and background overgrown abandoned factories. Fading colors create a secluded realm. The explorer is awed by nature's majestic vitality. It shows nature is not passive, but uses its power accumulated over time to resist destruction and reclaim its place. The work aims to guide the audience to appreciate the qualities of nature from the perspective of the explorer, provoking the audience's awe and reflection on nature's power.",
        "数字插画。借鉴构成主义（Constructivism）理念，融合半写实画风与多层次的空间构图。",
        "画面运用大面积的蓝绿色调与斜向光线，构建出三层空间：前景的林木、中景的水域与探索者，以及远景中蔓生着植物的废弃工厂。渐隐的色彩营造出一片静谧幽深的秘境感。画中的探索者正为自然界磅礴的生命力所震撼。作品意在表明自然并非被动承受，而是以岁月积淀的力量抵御破坏、重塑领地；旨在引导观者透过探索者的视角领略自然之大美，唤起人们对自然伟力的敬畏与沉思。");
    setIntro(WORK_III, regular, bold, chinese, "THE COEXIST", "\u300a\u5408\u300b", "2026/12/7",
        "Digital Illustration. Referring to Naive Art with flattened and simplified forms, rendered with distinct shadow delineation.",
        "A top-down view depicts an underground pool surrounded by fungi, ferns, moss, and stones, with fish swimming below, showcasing nature's vitality. The pool's edge resembles a human profile, symbolizing the balance between humans and nature. The vertical structure reflects nature's continuous cycle after human-induced changes. Nature magnanimously accepts humanity, prompting reflections on harmonious coexistence.",
        "数字插画。借鉴稚拙派艺术（Naive Art）风格，采用扁平化与简化的造型，辅以清晰的明暗轮廓刻画。",
        "画面以俯瞰视角呈现了一方地下幽潭，四周环绕着菌类、蕨类、青苔与顽石，潭底鱼群游弋，展现自然的勃勃生机。水潭的边缘轮廓酷似一张人类侧脸，象征着人与自然的微妙平衡。纵向的视觉结构映照出在人类活动介入之后，自然依然生生不息的循环。自然以博大的胸怀接纳了人类，促使观者对人与自然的和谐共生展开深思。");
    setIntro(CY_STATUE, regular, bold, chinese, "CURRENT OF COEXISTENCE", "\u300a\u6d41\u300b", "2026/12/10",
        "3D Digital Sculpture. Featuring glass-like textures with flattened and streamlined forms.",
        "The work presents a school of fish with a glass-like texture. Glass, as a man-made material, symbolizes humanity reshaping nature, reflecting a renewed appreciation and desire to unite with the natural world. The transparency and fragility of the glass represent humans becoming honest after contemplating nature's majesty and recognizing past mistakes, highlighting the need to cherish this fragile coexistence. Materializing the fish from the previous illustrations, it guides the audience to reconcile with nature through kindness and sincerity, achieving a cycle of coexistence.",
        "3D 数字雕塑。呈现玻璃般的通透质感，造型扁平而富有流线感。",
        "作品刻画了一群如玻璃般晶莹剔透的游鱼。玻璃作为一种人造材质，象征着人类对自然的重塑，亦折射出人类对自然世界重新燃起的珍视与相融之愿。玻璃的通透与脆弱，寓意着人类在仰望自然的宏伟、正视过往的失误后所回归的坦诚，凸显出这份脆弱的共生关系的珍贵。也与《合》与《蔓》画中的鱼群具象化，引导观者以善意与真诚与自然和解，最终达成生生不息的共生循环。");
    // qxy's works (her bilingual documents, 2026-12-15): two paragraphs each,
    // no headings
    setIntro(QXY_PAINTING, regular, bold, chinese, "Rhodophaga insectivora", "\u300a\u7c89\u810a\u98df\u866b\u9f99\u300b", "2026",
        "Rhodophaga insectivora is a fictional small dragon that feeds on insects. Through three stages of study - embryo, adult individual, and skeleton - the work presents its process from an initially curled life to the unfolding of its wings and the formation of a complete bodily structure. The pink markings are both its identifying feature and, like blood vessels, nerves, or physiological structures not yet fully determined, make it appear familiar yet impossible to truly locate.",
        "The illustration adopts the format of a natural history plate, placing the fantastical creature within a rigorous system of observation and documentation. Yet these structures do not fully conform to the logic of real organisms. Human naming, measurement, and dissection can only ever describe part of life, never truly grasp the complexity and mystery of nature itself.",
        "Rhodophaga insectivora是一种以昆虫为食的虚构小型飞龙。作品通过胚胎、成年个体与骨骼研究三个阶段，呈现它从最初的卷曲生命，到展开双翼、形成完整身体结构的过程。粉色纹路既是它的识别特征，也像血管、神经或尚未完全确定的生理结构，让它看起来既熟悉，又无法被真正寻找到。",
        "画面采用自然史图鉴的方式，把幻想生物放进严谨的观察与记录系统中。但这些结构并不完全符合现实生物的分类逻辑。人类的命名、测量和解剖永远只能描述生命的一部分，无法真正理解自然本身的复杂与神秘。");
    setIntro(QXY_STATUE, regular, bold, chinese, "Wrong Classification", "\u300a\u9519\u8bef\u7684\u5206\u7c7b\u300b", "2026",
        "This work depicts the process by which humanity attempts to understand nature, only to fail again and again. The five specimens, preserved in formalin, simultaneously exhibit characteristics of animals, plants, minerals, organs, and machines, making it impossible to classify them within any known biological category. The text on the labels is blurred and jumbled, suggesting that human naming and classification cannot truly explain nature.",
        "The glass cases, measuring instruments, anatomical diagrams, and cool white lighting form a seemingly rigorous research system. So-called \"research\" may simply be humanity's reduction of complex life and natural systems into specimens that can be observed, recorded, and controlled.",
        "这件作品呈现了人类试图理解自然，却不断失败的过程。五个浸泡在福尔马林中的标本同时具有动物、植物、矿物、器官和机器的特征，无法被归入任何已知的生物类别。标签上的文字模糊、错乱，说明人类的命名和分类并不能真正解释自然。",
        "玻璃柜、测量工具、解剖图和冷白灯光构成了一套看似严谨的研究系统。但标本仍在生长、变形，仿佛在提醒我们：自然并不服从人类建立的秩序。所谓“研究”，可能只是人类把复杂生命和自然系统简化成了可观察、可记录、可控制的标本。");
  }

  // One work's introduction: the clear wall plate (or the stand plate for the
  // sculpture) and the large on-screen card, both from the same texts
  private void setIntro(int work, PFont regular, PFont bold, PFont chinese, String title, String titleZh,
                        String date, String medium, String meaning, String mediumZh, String meaningZh) {
    // cy's texts have two headed parts; qxy's are two plain paragraphs
    boolean byCy = (work != QXY_PAINTING && work != QXY_STATUE);
    String artist = byCy ? "CAOYI" : "QIAN YIXI";
    PImage card = makeIntroCard(regular, bold, chinese, artist, byCy, title, titleZh, date, medium, meaning, mediumZh, meaningZh);
    if (work == WORK_I) {
      this.introWorkI = makeIntroLabel(regular, bold, chinese, 1280, 1200, artist, byCy, title, titleZh, date, medium, meaning, mediumZh, meaningZh);
      this.cardWorkI = card;
    } else if (work == WORK_II) {
      this.introWorkII = makeIntroLabel(regular, bold, chinese, 1280, 1200, artist, byCy, title, titleZh, date, medium, meaning, mediumZh, meaningZh);
      this.cardWorkII = card;
    } else if (work == WORK_III) {
      this.introWorkIII = makeIntroLabel(regular, bold, chinese, 1280, 1200, artist, byCy, title, titleZh, date, medium, meaning, mediumZh, meaningZh);
      this.cardWorkIII = card;
    } else if (work == QXY_PAINTING) {
      this.introQxyPainting = makeIntroLabel(regular, bold, chinese, 1280, 1200, artist, byCy, title, titleZh, date, medium, meaning, mediumZh, meaningZh);
      this.cardQxyPainting = card;
    } else if (work == QXY_STATUE) {
      this.introQxyStatue = makeIntroLabel(regular, bold, chinese, 1200, 1120, artist, byCy, title, titleZh, date, medium, meaning, mediumZh, meaningZh);
      this.cardQxyStatue = card;
    } else {
      this.introSculpture = makeIntroLabel(regular, bold, chinese, 1200, 880, artist, byCy, title, titleZh, date, medium, meaning, mediumZh, meaningZh);
      this.cardSculpture = card;
    }
  }

  // The large card: dark panel with a gold edge (like the engine's own card),
  // title on top, English on the left and Chinese on the right. The text is
  // laid out first on a clear layer to find out how tall the card must be.
  private PImage makeIntroCard(PFont regular, PFont bold, PFont chinese, String artist, boolean headed,
                               String title, String titleZh,
                               String date, String medium, String meaning, String mediumZh, String meaningZh) {
    int w = 680;                       // 2026-12-15: smaller, it hid too much of the view
    float colW = 301.0f;
    PGraphics t = createGraphics(w, 760);
    t.beginDraw();
    t.clear();
    t.textAlign(LEFT, TOP);
    t.fill(204, 168, 76);
    t.textFont(regular, 11);
    t.text(artist + "  \u00b7  " + date, 22, 12);
    t.fill(244, 236, 220);
    t.textFont(bold, 19);
    t.text(title, 22, 27);
    float titleW = t.textWidth(title);
    t.textFont(chinese, 18);
    t.text(titleZh, 22 + titleW + 12, 28);
    t.fill(204, 168, 76, 160);
    t.rect(22, 56, w - 44, 1);
    // English column
    float x = 22.0f;
    float y = 64.0f;
    if (headed) {
      t.fill(222, 194, 128);
      t.textFont(bold, 12);
      y = drawWrapped(t, "Medium & Reference", x, 66, colW, 16.0f);
    }
    t.fill(232, 226, 214);
    t.textFont(regular, 12);
    y = drawWrapped(t, medium, x, y + 1, colW, 16.0f);
    if (headed) {
      t.fill(222, 194, 128);
      t.textFont(bold, 12);
      y = drawWrapped(t, "Structure & Meaning", x, y + 6, colW, 16.0f);
    }
    t.fill(232, 226, 214);
    t.textFont(regular, 12);
    float endEnglish = drawWrapped(t, meaning, x, y + 1, colW, 16.0f);
    // Chinese column
    x = w - 22.0f - colW;
    t.textFont(chinese, 12);
    y = 64.0f;
    if (headed) {
      t.fill(222, 194, 128);
      y = drawWrappedChars(t, "\u5a92\u4ecb\u4e0e\u53c2\u8003", x, 66, colW, 17.0f);
    }
    t.fill(232, 226, 214);
    y = drawWrappedChars(t, mediumZh, x, y + 1, colW, 17.0f);
    if (headed) {
      t.fill(222, 194, 128);
      y = drawWrappedChars(t, "\u7ed3\u6784\u4e0e\u7acb\u610f", x, y + 6, colW, 17.0f);
    }
    t.fill(232, 226, 214);
    float endChinese = drawWrappedChars(t, meaningZh, x, y + 1, colW, 17.0f);
    t.endDraw();

    int h = (int) Math.max(endEnglish, endChinese) + 28;
    PGraphics g = createGraphics(w, h);
    g.beginDraw();
    g.clear();
    g.noStroke();
    g.fill(24, 22, 20, 218);
    g.rect(0, 0, w, h, 10);
    g.fill(204, 168, 76);
    g.rect(0, 10, 4, h - 20);
    g.stroke(204, 168, 76, 150);
    g.noFill();
    g.rect(0.5f, 0.5f, w - 1, h - 1, 10);
    g.noStroke();
    g.image(t, 0, 0);
    g.stroke(204, 168, 76, 90);
    g.line(w * 0.5f, 66, w * 0.5f, h - 30);
    g.noStroke();
    g.fill(170, 160, 140);
    g.textFont(regular, 10);
    g.textAlign(LEFT, TOP);
    g.text("[V] view the work    [I] hide this card", 22, h - 20);
    g.endDraw();
    return g.get();
  }

  // The large intro card of the work the visitor stands at (the same choice
  // as the engine's own card: the nearer of sculpture and painting), or null
  // when that work has no bilingual card (then the engine's card shows).
  // Only the main sketch calls this; the teacher's original main never does.
  public PImage getIntroCard(float visitorX, float visitorZ) {
    Statue st = getActiveStatue(visitorX, visitorZ);
    Painting p = getActivePainting(visitorX, visitorZ);
    if (st != null && (p == null || st.distanceToVisitor(visitorX, visitorZ) < p.distanceToVisitor(visitorX, visitorZ))) {
      if (st == this.westFloorStatue) {
        return this.cardSculpture;
      } else if (st == this.eastFloorStatue) {
        return this.cardQxyStatue;
      } else {
        return null;
      }
    } else if (p == this.westSouthPainting) {
      return this.cardWorkI;
    } else if (p == this.westPainting) {
      return this.cardWorkII;
    } else if (p == this.northLeftPainting) {
      return this.cardWorkIII;
    } else if (p == this.eastPainting) {
      return this.cardQxyPainting;
    } else {
      return null;
    }
  }

  // A font with Chinese characters: the Noto Sans CJK file in data/ if the
  // gallery has it, otherwise Java's "SansSerif" (which borrows Chinese
  // characters from the computer's own fonts)
  private PFont chineseFont() {
    if (new File(dataPath("NotoSansCJK-SC-Gallery.otf")).exists()) {
      return createFont("NotoSansCJK-SC-Gallery.otf", 24, true);
    } else {
      return createFont("SansSerif", 24, true);
    }
  }

  // Lays out one label like a museum wall text, in two columns: English on
  // the left (title, date, artist, the two headed paragraphs), the same in
  // Chinese on the right, a thin line between them. Dark text on a
  // transparent background, so the white wall shows through the clear acrylic.
  private PImage makeIntroLabel(PFont regular, PFont bold, PFont chinese, int w, int h,
                                String artist, boolean headed,
                                String title, String titleZh, String date,
                                String medium, String meaning, String mediumZh, String meaningZh) {
    PGraphics g = createGraphics(w, h);
    g.beginDraw();
    g.clear();
    g.fill(34, 34, 36);
    g.textAlign(LEFT, TOP);
    float colW = w * 0.5f - 72.0f;
    // English column
    float x = 40.0f;
    float y = 44.0f;
    g.textFont(bold, 44);
    y = drawWrapped(g, title, x, y, colW, 52.0f);
    g.textFont(regular, 24);
    y = drawWrapped(g, date, x, y + 4.0f, colW, 32.0f);
    g.textFont(bold, 25);
    y = drawWrapped(g, artist, x, y, colW, 32.0f);
    y += 22.0f;
    if (headed) {
      g.textFont(bold, 23);
      y = drawWrapped(g, "Medium & Reference:", x, y, colW, 31.0f);
    }
    g.textFont(regular, 23);
    y = drawWrapped(g, medium, x, y, colW, 31.0f);
    y += 16.0f;
    if (headed) {
      g.textFont(bold, 23);
      y = drawWrapped(g, "Structure & Meaning:", x, y, colW, 31.0f);
    }
    g.textFont(regular, 23);
    float endEnglish = drawWrapped(g, meaning, x, y, colW, 31.0f);
    // the line between the columns
    g.stroke(34, 34, 36, 90);
    g.strokeWeight(2);
    g.line(w * 0.5f, 44.0f, w * 0.5f, h - 44.0f);
    g.noStroke();
    // Chinese column
    x = w * 0.5f + 32.0f;
    y = 44.0f;
    g.textFont(chinese, 44);
    y = drawWrappedChars(g, titleZh, x, y, colW, 52.0f);
    g.textFont(chinese, 24);
    y = drawWrappedChars(g, date, x, y + 4.0f, colW, 32.0f);
    y = drawWrappedChars(g, artist, x, y, colW, 32.0f);
    y += 22.0f;
    if (headed) {
      g.textFont(chinese, 24);
      y = drawWrappedChars(g, "\u5a92\u4ecb\u4e0e\u53c2\u8003\uff1a", x, y, colW, 34.0f);
    }
    g.textFont(chinese, 23);
    y = drawWrappedChars(g, mediumZh, x, y, colW, 34.0f);
    y += 16.0f;
    if (headed) {
      g.textFont(chinese, 24);
      y = drawWrappedChars(g, "\u7ed3\u6784\u4e0e\u7acb\u610f\uff1a", x, y, colW, 34.0f);
    }
    g.textFont(chinese, 23);
    float endChinese = drawWrappedChars(g, meaningZh, x, y, colW, 34.0f);
    g.endDraw();
    if (Math.max(endEnglish, endChinese) > h - 20.0f) {
      println("[Room 2] intro label for " + title + " is too long for its plate");
    }
    return g.get();   // a plain image copy; the drawing surface can be freed
  }

  // Wrap for Chinese (no spaces between words): add one character at a time;
  // when the line would get wider than maxW, print it and start a new one.
  // A punctuation mark never starts a line (it stays at the end of the last).
  private float drawWrappedChars(PGraphics g, String text, float x, float y, float maxW, float lineHeight) {
    String line = "";
    for (int i = 0; i < text.length(); i++) {
      String ch = text.substring(i, i + 1);
      boolean punctuation = "\uff0c\u3002\u3001\uff1b\uff1a\uff09\u300b\uff01\uff1f".indexOf(ch) >= 0;
      if (line.length() > 0 && !punctuation && g.textWidth(line + ch) > maxW) {
        g.text(line, x, y);
        y += lineHeight;
        line = ch;
      } else {
        line = line + ch;
      }
    }
    if (line.length() > 0) {
      g.text(line, x, y);
      y += lineHeight;
    }
    return y;
  }

  // Word wrap (AP CSA Unit 2 String methods): take one word at a time with
  // indexOf / substring; when the line would get wider than maxW, print it
  // and start a new one. Returns the y just below the last line.
  private float drawWrapped(PGraphics g, String text, float x, float y, float maxW, float lineHeight) {
    String rest = text.trim();
    String line = "";
    while (rest.length() > 0) {
      String word;
      int space = rest.indexOf(" ");
      if (space < 0) {
        word = rest;
        rest = "";
      } else {
        word = rest.substring(0, space);
        rest = rest.substring(space + 1).trim();
      }
      String longer = word;
      if (line.length() > 0) {
        longer = line + " " + word;
      }
      if (line.length() > 0 && g.textWidth(longer) > maxW) {
        g.text(line, x, y);
        y += lineHeight;
        line = word;
      } else {
        line = longer;
      }
    }
    if (line.length() > 0) {
      g.text(line, x, y);
      y += lineHeight;
    }
    return y;
  }

  // Copy a 4:3 picture from data/ into the sculpture's card thumbnail.
  // If the file is missing, the engine's own drawing simply stays.
  private void usePreviewPicture(Statue statue, String fileName) {
    if (statue == null || statue.getPreviewImage() == null) {
      return;
    }
    PImage picture = loadImage(fileName);
    if (picture == null) {
      return;
    }
    PImage thumb = statue.getPreviewImage();
    thumb.copy(picture, 0, 0, picture.width, picture.height, 0, 0, thumb.width, thumb.height);
  }

  // ---- Size and height of each painting: ONE place for these numbers ------
  // The constructor, display() and [V] viewing all ask these three methods,
  // so a frame can never be drawn at a different size than its painting.
  // (Widths/heights follow each image's pixel ratio: 1639x2048, 2048x1253,
  // 1678x2048 and the 11:5 dragon illustration, so nothing is stretched.)
  private float paintingY(int work) {
    if (work == WORK_I || work == WORK_II) {
      return -60.0f;
    } else {
      return -50.0f;
    }
  }

  private float paintingWidth(int work) {
    if (work == WORK_I) {
      return 160.0f;
    } else if (work == WORK_II) {
      return 320.0f;
    } else if (work == WORK_III) {
      return 164.0f;
    } else {
      return 290.0f;
    }
  }

  private float paintingHeight(int work) {
    if (work == WORK_I || work == WORK_III) {
      return 200.0f;
    } else if (work == WORK_II) {
      return 196.0f;
    } else {
      return paintingWidth(work) * 5.0f / 11.0f;
    }
  }

  // The Painting object for a work number, and the other way round
  private Painting paintingFor(int work) {
    if (work == WORK_I) {
      return this.westSouthPainting;
    } else if (work == WORK_II) {
      return this.westPainting;
    } else if (work == WORK_III) {
      return this.northLeftPainting;
    } else {
      return this.eastPainting;
    }
  }

  private int workNumberFor(Painting p) {
    if (p == this.westSouthPainting) {
      return WORK_I;
    } else if (p == this.westPainting) {
      return WORK_II;
    } else if (p == this.northLeftPainting) {
      return WORK_III;
    } else {
      return QXY_PAINTING;
    }
  }

  public void displayInPortal(GalleryEngine engine) {
    this.portalRenderMode = true;
    display(engine);
    this.portalRenderMode = false;
  }

  // === STUDENT TODO 3 (AP CSA Unit 2: Loops & Unit 3: Method Calls) ===
  public void display(GalleryEngine engine) {
    // 0. One-key viewing: reads the [V] key and steers the camera (next frame)
    updateViewing(engine);

    // 1. Daylight on, then the landscape (sky, mountains, valley, meadow, grass)
    if (this.roomLight != null) {
      this.roomLight.display(engine);
    }
    updateTimeOfDay();
    drawScenery(engine, this.shaderReady);

    // TODO 3A (AP CSA Unit 2: for-loop): 28 stepping stones around the oval
    // ring path that circles the two sculptures (one stone every 360/28 degrees)
    for (int i = 0; i < RING_STONES; i++) {
      float angle = TWO_PI * i / RING_STONES;
      drawSteppingStone(ringStoneX(i), ringStoneZ(i), angle + HALF_PI, i);
    }

    // TODO 3B (AP CSA Unit 2: for-loop): 4 stones from the South gate up to the
    // ring, and 4 from the ring up to the North gate (entry and exit of the path)
    for (int k = 0; k < 4; k++) {
      drawSteppingStone(0.0f, GATE_START_Z + GATE_STEP_Z * k, 0.0f, 40 + k);
      drawSteppingStone(0.0f, -GATE_START_Z - GATE_STEP_Z * k, 0.0f, 50 + k);
    }

    // TODO 3C (AP CSA Unit 2: for-loop): a row of ruined pillar stumps in the
    // empty North-East corner ("nature swallowing what humans built")
    for (int xPos = 180; xPos <= 420; xPos += 80) {
      drawRuinedStump(xPos, -572.0f, xPos);
    }

    // Three freestanding white gallery walls (art team sketch): the West wall
    // carries works 1 + 2, the short North-West wall carries work 3 beside
    // the exit door; the East wall holds qxy's dragon illustration.
    drawWhiteWall(WEST_WALL_X, WEST_WALL_Z, WALL_THICKNESS, WEST_WALL_LENGTH);
    drawWhiteWall(NW_WALL_X, NW_WALL_Z, NW_WALL_LENGTH, WALL_THICKNESS);
    drawWhiteWall(EAST_WALL_X, EAST_WALL_Z, WALL_THICKNESS, EAST_WALL_LENGTH);

    // Display all 4 Paintings, each in the frame the art team asked for
    // (the engine's standard gold frame is replaced by these)
    drawBranchFrame(engine, this.westSouthPainting, this.westSouthPlaque,
                    paintingY(WORK_I), paintingWidth(WORK_I), paintingHeight(WORK_I));
    drawMuseumFrame(engine, this.westPainting, this.westPlaque,
                    paintingY(WORK_II), paintingWidth(WORK_II), paintingHeight(WORK_II));
    drawAcrylicFrame(engine, this.northLeftPainting, this.northLeftPlaque,
                     paintingY(WORK_III), paintingWidth(WORK_III), paintingHeight(WORK_III));
    drawMuseumFrame(engine, this.eastPainting, this.eastPlaque,
                    paintingY(QXY_PAINTING), paintingWidth(QXY_PAINTING), paintingHeight(QXY_PAINTING));

    // cy's intro labels, to the right of each of her works (her request)
    drawWallIntro(engine, this.introWorkI, this.westSouthPainting, 213.0f, paintingY(WORK_I) + 20.0f);
    drawWallIntro(engine, this.introWorkII, this.westPainting, 285.0f, paintingY(WORK_II) + 20.0f);
    drawWallIntro(engine, this.introWorkIII, this.northLeftPainting, 186.0f, paintingY(WORK_III) + 20.0f);
    drawWallIntro(engine, this.introQxyPainting, this.eastPainting, -262.0f, paintingY(QXY_PAINTING) + 20.0f);
    drawIntroStand(engine, this.introSculpture, STAND_X);
    drawIntroStand(engine, this.introQxyStatue, -STAND_X);   // mirror image, for qxy's cabinet

    // Display both 3D Floor Statues: cy's on its water stone (drawn by this
    // Room), qxy's cabinet on the engine's standard block pedestal
    drawCyStatue(engine);
    if (this.eastFloorStatue != null) {
      this.eastFloorStatue.display(engine);
    }

    // The freestanding exit door (see drawExitDoor)
    drawExitDoor(engine);
  }

  // Our room is a middle room (Eason, 2026-12-12): when the teacher joins
  // Room 3, a teacher Doorway replaces this method. So the closed North wall
  // is just open meadow, and our door is drawn by display() instead, where
  // it stays in both the 2-room and the joined gallery.
  public void drawNorthClosedWall(GalleryEngine engine) {
    // Nothing: the freestanding door is part of display()
  }

  // Draws Room 2's exact weathered white door frame & threshold at targetZ
  // (used on Room 3's South wall so both sides share the identical white door).
  public void displayDoorFrameAt(GalleryEngine engine, float targetZ) {
    pushMatrix();
    pushStyle();
    translate(0.0f, 0.0f, targetZ - DOOR_Z);
    noStroke();
    drawDoorFrame();
    emissive(0, 0, 0);
    drawDoorFrameWear();
    popStyle();
    popMatrix();
    // (no light changes here, so this file still compiles with the teacher's
    // original GalleryEngine, which has no restoreRoomLighting())
  }

  // The exit is a freestanding door: just a frame and the door itself
  // standing in the meadow, with no wall around it (art team request). Style
  // from the art team's reference picture: an old white six-panel door with
  // peeling paint, ivy hanging from the frame and pieces of a broken white
  // brick wall at its foot. It stands at z = -560, in front of where a
  // teacher North archway would go (z = -600), and opens South, into our
  // room, so it never reaches into Room 3.
  private void drawExitDoor(GalleryEngine engine) {
    noStroke();
    float swing = updateDoorSwing(engine);
    drawDoorFrame();
    drawDoorLeaf(swing);
    drawDoorFrameWear();
    drawDoorIvyAndRubble(engine);
  }

  // Opens or closes the door a little each frame and returns its angle
  // (in radians) for drawDoorLeaf.
  private float updateDoorSwing(GalleryEngine engine) {
    // The door opens by itself when the visitor comes near (art team,
    // 2026-12-10): within 230 units of the door it swings open on its
    // right-hand hinges, South into our room (Eason, 2026-12-12: never into
    // Room 3), and it closes again when they walk away.
    // The visitor's position is measured in OUR room's coordinates, so it
    // also opens for a visitor coming from Room 3: modelX/modelZ say where our
    // (0, 0, 0) is in the visitor's room, so we subtract it.
    float visitorX = engine.camX - modelX(0, 0, 0);
    float visitorZ = engine.camZ - modelZ(0, 0, 0);
    boolean visitorNear = dist(visitorX, visitorZ, 0.0f, DOOR_Z) < 230.0f;
    this.visitorLastX = visitorX;
    this.visitorLastZ = visitorZ;
    if (visitorNear) {
      this.doorOpen = Math.min(1.0f, this.doorOpen + 0.025f);
    } else {
      this.doorOpen = Math.max(0.0f, this.doorOpen - 0.025f);
    }
    // Ease in and out (slow start, slow finish), up to about 80 degrees
    // (the leaf then stays clear of the ivy hanging on the right post)
    this.doorSwing = 1.4f * this.doorOpen * this.doorOpen * (3.0f - 2.0f * this.doorOpen);
    return this.doorSwing;
  }

  // Stone threshold, the two white posts and the head piece
  private void drawDoorFrame() {
    // Worn stone threshold
    fill(170, 166, 156);
    boxAt(0, 128.0f, DOOR_Z, 150, 4, 22);

    // White frame: two posts and a head piece (self-glow like the walls)
    emissive(104, 102, 98);
    fill(236, 234, 226);
    for (int side = -1; side <= 1; side += 2) {
      boxAt(side * 62.0f, 8.0f, DOOR_Z, 12, 244, 12);
    }
    boxAt(0, -110.0f, DOOR_Z, 140, 12, 14);
  }

  // The door leaf with its panels, hinges, knob and peeling paint, turned
  // by `swing` radians around the hinge line
  private void drawDoorLeaf(float swing) {
    // Everything on the leaf turns around the hinge line (x = 56, at the door)
    emissive(104, 102, 98);
    pushMatrix();
    translate(56.0f, 0, DOOR_Z);
    rotateY(swing);   // positive = the free edge moves South
    translate(-56.0f, 0, -DOOR_Z);

    // Door leaf
    fill(238, 236, 228);
    boxAt(0, 14.0f, DOOR_Z, 112, 232, 4);

    // Six raised panels on each face (2 columns x 3 rows): a slightly darker
    // sunken border with a brighter raised field inside it.
    for (int face = -1; face <= 1; face += 2) {
      for (int col = -1; col <= 1; col += 2) {
        for (int row = 0; row < 3; row++) {
          float panelY;
          float panelH;
          if (row == 0) {
            panelY = -70.0f;
            panelH = 40.0f;
          } else if (row == 1) {
            panelY = 6.0f;
            panelH = 92.0f;
          } else {
            panelY = 89.0f;
            panelH = 50.0f;
          }
          fill(214, 212, 204);
          boxAt(col * 24.5f, panelY, DOOR_Z + face * 2.5f, 39, panelH, 1.0f);
          fill(242, 240, 234);
          boxAt(col * 24.5f, panelY, DOOR_Z + face * 3.3f, 31, panelH - 8.0f, 1.0f);
        }
      }
    }
    emissive(0, 0, 0);

    // Three dark iron hinges on the right edge
    fill(70, 64, 58);
    for (int h = 0; h < 3; h++) {
      boxAt(56.5f, -80.0f + 90.0f * h, DOOR_Z, 4, 14, 6);
    }

    // Round brass knob on the left, on both faces
    fill(196, 160, 82);
    sphereDetail(10);
    for (int face = -1; face <= 1; face += 2) {
      boxAt(-44.0f, 18.0f, DOOR_Z + face * 2.7f, 8, 20, 1.4f);
      pushMatrix();
      translate(-44.0f, 18.0f, DOOR_Z + face * 7.0f);
      sphere(4.2f);
      popMatrix();
      boxAt(-44.0f, 18.0f, DOOR_Z + face * 4.6f, 2.4f, 2.4f, 3.6f);
    }

    // Peeling paint on the leaf (unlit overlay, turns with the leaf)
    noLights();
    tint(236, 232, 224);
    for (int face = -1; face <= 1; face += 2) {
      drawWearQuad(0.0f, 14.0f, DOOR_Z + face * 3.95f, 112.0f, 232.0f, 0.0f, 1.0f, 0.0f, 1.0f);
    }
    noTint();
    popMatrix();
  }

  // Peeling paint on the posts and the head piece (unlit overlay)
  private void drawDoorFrameWear() {
    // Peeling paint, rust streaks and grime: a transparent painted overlay
    // laid over the frame (unlit, so the worn colors stay true)
    noLights();
    tint(236, 232, 224);
    for (int face = -1; face <= 1; face += 2) {
      drawWearQuad(-62.0f, 8.0f, DOOR_Z + face * 6.05f, 12.0f, 244.0f, 0.02f, 0.13f, 0.0f, 1.0f);
      drawWearQuad(62.0f, 8.0f, DOOR_Z + face * 6.05f, 12.0f, 244.0f, 0.86f, 0.97f, 0.0f, 1.0f);
      drawWearQuad(0.0f, -110.0f, DOOR_Z + face * 7.05f, 140.0f, 12.0f, 0.0f, 1.0f, 0.30f, 0.36f);
    }
    noTint();
  }

  // Ivy hanging from the frame, and the broken bricks at the door's foot
  private void drawDoorIvyAndRubble(GalleryEngine engine) {
    // Ivy (flat painted leaves, same look as the grass) and the rubble
    if (this.shaderReady) {
      this.roomLight.display(engine);
      shader(this.toonShader);
      this.toonShader.set("uMode", 0);
      shape(this.doorIvy);
      resetShader();
    } else {
      shape(this.doorIvy);
      this.roomLight.display(engine);
    }
    shape(this.doorRubble);
  }

  // === STUDENT TODO 4 (AP CSA Unit 2: Selection if / else if / else) ===
  // A painting counts only from the side it hangs on (not from behind its
  // white wall), and while [V] shows a painting its card stays on screen even
  // though the camera stands a little farther back than the 250-unit zone.
  public Painting getActivePainting(float visitorX, float visitorZ) {
    boolean inFrontOfWestWall = visitorX > WEST_WALL_X + WALL_THICKNESS * 0.5f;
    boolean inFrontOfEastWall = visitorX < EAST_WALL_X - WALL_THICKNESS * 0.5f;
    if (viewingPainting()) {
      return paintingFor(this.viewWork);
    } else if (this.westPainting != null && inFrontOfWestWall && this.westPainting.isVisitorNear(visitorX, visitorZ)) {
      return this.westPainting;
    } else if (this.eastPainting != null && inFrontOfEastWall && this.eastPainting.isVisitorNear(visitorX, visitorZ)) {
      return this.eastPainting;
    } else if (this.northLeftPainting != null && this.northLeftPainting.isVisitorNear(visitorX, visitorZ)) {
      return this.northLeftPainting;
    } else if (this.westSouthPainting != null && inFrontOfWestWall && this.westSouthPainting.isVisitorNear(visitorX, visitorZ)) {
      return this.westSouthPainting;
    } else {
      return null;
    }
  }

  public Statue getActiveStatue(float visitorX, float visitorZ) {
    // While [V] shows a painting, its card wins over any sculpture nearby
    // (work II's and the dragon's viewing points are inside a sculpture's zone)
    if (viewingPainting()) {
      return null;
    }
    boolean nearWest = this.westFloorStatue != null && this.westFloorStatue.isVisitorNear(visitorX, visitorZ);
    boolean nearEast = this.eastFloorStatue != null && this.eastFloorStatue.isVisitorNear(visitorX, visitorZ);
    // The engine shows a sculpture's card before a painting's. qxy's cabinet
    // stands only about 290 units from the dragon painting, so in front of the
    // painting both are "near": then the cabinet keeps its card only if it is
    // the closer of the two, so the painting's card can show.
    boolean paintingCloser = nearEast && this.eastPainting != null && this.eastPainting.isVisitorNear(visitorX, visitorZ)
        && this.eastPainting.distanceToVisitor(visitorX, visitorZ) < this.eastFloorStatue.distanceToVisitor(visitorX, visitorZ);
    nearEast = nearEast && !paintingCloser;
    // Same on the West side: work II (THE OVERGROWN) is about 314 units from
    // cy's sculpture (agy review 2026-12-15: the teacher's engine showed the
    // sculpture's card while the visitor stood in front of work II)
    boolean westPaintingCloser = nearWest && this.westPainting != null && this.westPainting.isVisitorNear(visitorX, visitorZ)
        && this.westPainting.distanceToVisitor(visitorX, visitorZ) < this.westFloorStatue.distanceToVisitor(visitorX, visitorZ);
    nearWest = nearWest && !westPaintingCloser;
    // Standing between both: show the card of the closer sculpture
    if (nearWest && (!nearEast || this.westFloorStatue.distanceToVisitor(visitorX, visitorZ)
                                  <= this.eastFloorStatue.distanceToVisitor(visitorX, visitorZ))) {
      return this.westFloorStatue;
    } else if (nearEast) {
      return this.eastFloorStatue;
    } else {
      return null;
    }
  }

  // === STUDENT TODO 5 (AP CSA Unit 2: Compound Booleans + Collision) ===
  // The meadow has no walls, so the invisible edge is pushed out (art team,
  // 2026-12-10: "remove the air walls"): besides the room itself, visitors may
  // walk out East and West onto the meadow, up to 680 units from the centre,
  // where the land is still flat (farther out it drops into the valley, and
  // North/South are the neighbour rooms). The white gallery walls and the
  // meadow rocks are now solid instead.
  public boolean canMoveTo(float nextX, float nextZ) {
    boolean insideEastWestWalls = (nextX > -445.0f && nextX < 445.0f);
    boolean insideNorthSouthWalls = (nextZ > -545.0f && nextZ < 545.0f);
    boolean inSouthDoorwayRecess = (nextX > -80.0f && nextX < 80.0f && nextZ >= 545.0f && nextZ < 625.0f);
    // North recess, so a visitor can reach z <= -562 (isEnteringNorthDoor) if
    // the teacher joins a Room 3 here. Kept to |x| < 50: inside our door frame.
    boolean inNorthDoorwayRecess = (nextX > -50.0f && nextX < 50.0f && nextZ <= -545.0f && nextZ > -585.0f);
    // The open meadow beside the walls only exists with the open landscape on
    boolean onMeadowEdge = this.showDistantLandscape && Math.abs(nextX) >= 445.0f && Math.abs(nextX) < 640.0f
                        && nextX * nextX + nextZ * nextZ < 680.0f * 680.0f;

    boolean insideRoomOrDoor = (insideEastWestWalls && insideNorthSouthWalls) || inSouthDoorwayRecess
                             || inNorthDoorwayRecess || onMeadowEdge;
    boolean hitsWall = insideBox(nextX, nextZ, WEST_WALL_X, WEST_WALL_Z, WALL_THICKNESS, WEST_WALL_LENGTH)
                    || insideBox(nextX, nextZ, EAST_WALL_X, EAST_WALL_Z, WALL_THICKNESS, EAST_WALL_LENGTH);
    boolean hitsRock = dist(nextX, nextZ, rockX(0), rockZ(0)) < 34.0f
                    || dist(nextX, nextZ, rockX(1), rockZ(1)) < 34.0f
                    || dist(nextX, nextZ, rockX(2), rockZ(2)) < 34.0f;
    // The door leaf and the broken bricks at its foot. Someone already
    // standing in them (the door swung onto them, or they arrived from
    // Room 3 right there) may walk out, so nobody can get stuck.
    boolean hitsDoor = blockedByDoor(nextX, nextZ) && !blockedByDoor(this.visitorLastX, this.visitorLastZ);
    boolean hitsStand = insideBox(nextX, nextZ, STAND_X, STAND_Z, 120.0f, 90.0f)
                     || insideBox(nextX, nextZ, -STAND_X, STAND_Z, 120.0f, 90.0f);
    boolean hitsStatue = (this.westFloorStatue != null && this.westFloorStatue.collidesWithVisitor(nextX, nextZ))
                      || (this.eastFloorStatue != null && this.eastFloorStatue.collidesWithVisitor(nextX, nextZ));

    return insideRoomOrDoor && !hitsWall && !hitsRock && !hitsDoor && !hitsStand && !hitsStatue;
  }

  // Is (x, z) on the door leaf (at its angle right now) or on the brick
  // rubble beside the door?
  private boolean blockedByDoor(float x, float z) {
    // The leaf runs from its hinge (x = 56) to its free edge; find the point
    // of the leaf nearest to (x, z), then check the distance to it
    float hingeX = 56.0f;
    float edgeX = hingeX - 112.0f * (float) Math.cos(this.doorSwing);
    float edgeZ = DOOR_Z + 112.0f * (float) Math.sin(this.doorSwing);
    float alongX = edgeX - hingeX;
    float alongZ = edgeZ - DOOR_Z;
    float t = ((x - hingeX) * alongX + (z - DOOR_Z) * alongZ) / (alongX * alongX + alongZ * alongZ);
    t = constrain(t, 0.0f, 1.0f);
    boolean onLeaf = dist(x, z, hingeX + t * alongX, DOOR_Z + t * alongZ) < 17.0f;
    // Bricks: a pile left of the door, a smaller one right of it
    boolean onRubble = insideBox(x, z, -96.0f, DOOR_Z + 24.0f, 54.0f, 30.0f)
                    || insideBox(x, z, 87.0f, DOOR_Z + 20.0f, 28.0f, 24.0f);
    return onLeaf || onRubble;
  }

  // Is (x, z) on a wall of the given centre and size, plus 15 units so the
  // camera never gets close enough to see through it?
  private boolean insideBox(float x, float z, float centerX, float centerZ, float sizeX, float sizeZ) {
    return Math.abs(x - centerX) < sizeX * 0.5f + 15.0f && Math.abs(z - centerZ) < sizeZ * 0.5f + 15.0f;
  }

  // ---- One-key viewing ([V]) -------------------------------------------------
  // Is [V] showing one of the four paintings right now?
  private boolean viewingPainting() {
    return this.viewWork >= WORK_I && this.viewWork <= QXY_PAINTING;
  }

  // display() runs after the engine has placed the camera, so changes made here
  // show from the next frame on (1/60 s later, not visible).
  private void updateViewing(GalleryEngine engine) {
    // Only in the visitor's own room (not when drawn as a neighbour)
    boolean myRoom = isMyRoom();
    boolean vDown = keyPressed && (key == 'v' || key == 'V');
    boolean vTapped = vDown && !this.vKeyWasDown;
    this.vKeyWasDown = vDown;
    boolean walking = keyPressed && (key == 'w' || key == 'W' || key == 's' || key == 'S'
                                     || key == 'a' || key == 'A' || key == 'd' || key == 'D'
                                     || (key == CODED && (keyCode == UP || keyCode == DOWN)));
    int now = millis();
    float seconds = constrain((now - this.lastViewMillis) / 1000.0f, 0.0f, 0.1f);
    // Not drawn for a while = the visitor was in a room that does not draw
    // ours (e.g. teleported with [1]/[2]): forget any view still running
    // A jump of more than 150 units in one frame is a teleport, too
    boolean jumped = dist(engine.camX, engine.camZ, this.visitorLastX, this.visitorLastZ) > 150.0f;
    boolean wasAway = now - this.lastViewMillis > 250 || jumped;
    this.lastViewMillis = now;

    if (!myRoom || wasAway) {
      this.viewWork = VIEW_NONE;
      this.lastViewHint = "";
      return;
    }
    Statue nearStatue = getActiveStatue(engine.camX, engine.camZ);
    Painting nearPainting = getActivePainting(engine.camX, engine.camZ);

    if (this.viewWork != VIEW_NONE) {
      // Stop on [V] or a walk key, but only where walking on is allowed
      // (never inside a pedestal half-way through the glide)
      if ((vTapped || walking) && canMoveTo(engine.camX, engine.camZ)) {
        this.viewWork = VIEW_NONE;
        engine.showToast("View ended", 60);
      } else if (this.viewWork == CY_STATUE) {
        orbitStatue(engine, this.westFloorStatue, seconds);
      } else if (this.viewWork == QXY_STATUE) {
        orbitStatue(engine, this.eastFloorStatue, seconds);
      } else {
        glideToPainting(engine, this.viewWork);
      }
    } else if (vTapped && nearStatue != null) {
      if (nearStatue == this.westFloorStatue) {
        this.viewWork = CY_STATUE;
      } else {
        this.viewWork = QXY_STATUE;
      }
      this.orbitAngle = (float) Math.atan2(engine.camZ - nearStatue.getZ(), engine.camX - nearStatue.getX());
      engine.showToast("Viewing " + nearStatue.getTitle() + " - [V] or walk to stop", 150);
    } else if (vTapped && nearPainting != null) {
      this.viewWork = workNumberFor(nearPainting);
      engine.showToast("Viewing " + nearPainting.getTitle() + " - [V] or walk to stop", 150);
    } else {
      // A short hint the first time the visitor comes near each work
      String near = "";
      if (nearStatue != null) {
        near = nearStatue.getTitle();
      } else if (nearPainting != null) {
        near = nearPainting.getTitle();
      }
      if (near.length() > 0 && !near.equals(this.lastViewHint)) {
        engine.showToast("Press [V] to view " + near, 110);
      }
      this.lastViewHint = near;
    }
  }

  // Straight-on view of a painting: the camera stands in front of the centre
  // of the work, far enough back that the whole frame fits the screen
  // (the engine's lens shows 60 degrees from top to bottom).
  private void glideToPainting(GalleryEngine engine, int work) {
    Painting p = paintingFor(work);
    float y = paintingY(work);
    float w = paintingWidth(work);
    float h = paintingHeight(work);
    float halfLens = (float) Math.tan(PI / 6.0f);
    float aspect = (float) width / (float) height;
    float back = Math.max(h * 0.8f / halfLens, w * 0.75f / (halfLens * aspect));
    if (work == QXY_PAINTING) {
      // Keep the straight-on view between the wall and the cabinet's pedestal.
      float clearDistance = p.getX() - this.eastFloorStatue.getX()
                         - this.eastFloorStatue.getCollisionRadius() - 8.0f;
      back = Math.min(back, clearDistance);
    }
    float outX = 0.0f;
    float outZ = 0.0f;
    if (p.getWallSide().equals("WEST")) {
      outX = 1.0f;
    } else if (p.getWallSide().equals("EAST")) {
      outX = -1.0f;
    } else if (p.getWallSide().equals("NORTH")) {
      outZ = 1.0f;
    } else {
      outZ = -1.0f;
    }
    float targetYaw = (float) Math.atan2(-outZ, -outX);
    float targetPitch = (float) Math.atan2(y - engine.camY, back);
    easeCamera(engine, p.getX() + outX * back, p.getZ() + outZ * back, targetYaw, targetPitch);
  }

  // 360-degree view of a sculpture: the camera circles it once every 24
  // seconds, 175 units out (inside its 195-unit card zone, outside the
  // 72-unit pedestal), always looking at the sculpture.
  private void orbitStatue(GalleryEngine engine, Statue st, float seconds) {
    this.orbitAngle = this.orbitAngle + TWO_PI * seconds / 24.0f;
    float radius = 175.0f;
    float targetX = st.getX() + radius * (float) Math.cos(this.orbitAngle);
    float targetZ = st.getZ() + radius * (float) Math.sin(this.orbitAngle);
    // cy's sculpture rises out of the water on its stone; others sit lower
    float lookY = 0.0f;
    if (st == this.westFloorStatue) {
      lookY = this.cyStoneTop - 12.0f;
    }
    float targetYaw = (float) Math.atan2(st.getZ() - targetZ, st.getX() - targetX);
    float targetPitch = (float) Math.atan2(lookY - engine.camY, radius);
    easeCamera(engine, targetX, targetZ, targetYaw, targetPitch);
  }

  // Move the camera a small step (8%) toward the target every frame, so it
  // glides there smoothly. Angles turn the short way round.
  private void easeCamera(GalleryEngine engine, float x, float z, float yaw, float pitch) {
    engine.camX = engine.camX + (x - engine.camX) * 0.08f;
    engine.camZ = engine.camZ + (z - engine.camZ) * 0.08f;
    float turn = (float) Math.atan2(Math.sin(yaw - engine.yaw), Math.cos(yaw - engine.yaw));
    engine.yaw = engine.yaw + turn * 0.08f;
    engine.pitch = engine.pitch + (pitch - engine.pitch) * 0.08f;
  }

  // ==========================================================================
  // PRIVATE HELPERS (L1 decor) — all inside this class, no globals for the merge
  // ==========================================================================

  // Repeatable pseudo-random number in [0, 1) from two grid indices (Unit 1 Math).
  // Same inputs -> same output, so the meadow looks identical every run, and we
  // never touch the shared random()/noise() seeds that other rooms might use.
  private float hash01(int i, int j) {
    double v = Math.sin(i * 127.1 + j * 311.7) * 43758.5453;
    return (float) (v - Math.floor(v));
  }

  // 0 below edge0, 1 above edge1, smooth S-curve in between.
  private float smooth01(float edge0, float edge1, float v) {
    float t = constrain((v - edge0) / (edge1 - edge0), 0.0f, 1.0f);
    return t * t * (3.0f - 2.0f * t);
  }

  // ==========================================================================
  // ANIME-STYLE LANDSCAPE (reference video): soft olive meadow -> valley with
  // patchwork fields -> grassy olive hills -> snowy
  // peaks, under a blue sky with big cumulus clouds. No trees (art team).
  // The meadow rocks are drawn through a small toon shader
  // (data/new_gallery/toon_*.glsl): hard light/shadow edges.
  // Clouds and the two mountain ranges are painted textures generated at start-up
  // (data/new_gallery/paint_*.glsl recolors them for sunset).
  // ==========================================================================

  private boolean inHalf(float z, int half) {
    if (half > 0) {
      return z >= 0.0f;
    } else {
      return z < 0.0f;
    }
  }

  // ---- Stone ring path (from the art team's top-view sketch) -----------------
  // An oval ring (radius 320 east-west, 360 north-south) around the two
  // sculptures, joined to the South gate (entrance) and the North gate (exit).
  // Grass grows on the path too, just shorter, with stones laid along it.

  private float ringStoneX(int i) {
    return RING_RADIUS_X * (float) Math.cos(TWO_PI * i / RING_STONES);
  }

  private float ringStoneZ(int i) {
    return RING_RADIUS_Z * (float) Math.sin(TWO_PI * i / RING_STONES);
  }

  // Distance (roughly, in units) from (x, z) to the middle of the path.
  private float pathDistance(float x, float z) {
    float oval = (float) Math.sqrt((x / RING_RADIUS_X) * (x / RING_RADIUS_X) + (z / RING_RADIUS_Z) * (z / RING_RADIUS_Z));
    float toRing = Math.abs(oval - 1.0f) * 340.0f;
    float toGateLink = (Math.abs(z) > 300.0f) ? Math.abs(x) : 9999.0f;
    return Math.min(toRing, toGateLink);
  }

  // Is (x, z) under one of the stepping stones? (no grass grows there)
  private boolean onSteppingStone(float x, float z) {
    float angle = (float) Math.atan2(z / RING_RADIUS_Z, x / RING_RADIUS_X);
    int i = Math.round(angle / (TWO_PI / RING_STONES));
    boolean onRingStone = dist(x, z, ringStoneX(i), ringStoneZ(i)) < 21.0f;
    float side = (z > 0) ? 1.0f : -1.0f;
    int k = constrain(Math.round((Math.abs(z) - GATE_START_Z) / GATE_STEP_Z), 0, 3);
    boolean onGateStone = dist(x, z, 0.0f, side * (GATE_START_Z + GATE_STEP_Z * k)) < 21.0f;
    return onRingStone || onGateStone;
  }

  // Distance from (x, z) to the strip in front of the nearest gallery wall
  // (West wall for works 1-2, North-West wall for work 3, East wall). Used for
  // smooth fades (short, flat grass under the works) instead of hard boxes.
  private float screenDistance(float x, float z) {
    // (uses the wall constants, so it follows the walls if they change again)
    float west = dist(0.0f, 0.0f, Math.max(0.0f, x + 466.0f), Math.max(0.0f, Math.abs(z - WEST_WALL_Z) - WEST_WALL_LENGTH * 0.5f));
    float east = dist(0.0f, 0.0f, Math.max(0.0f, 466.0f - x), Math.max(0.0f, Math.abs(z - EAST_WALL_Z) - EAST_WALL_LENGTH * 0.5f));
    float northWest = dist(0.0f, 0.0f, Math.max(0.0f, Math.abs(x - NW_WALL_X) - NW_WALL_LENGTH * 0.5f), Math.max(0.0f, z + 566.0f));
    return Math.min(west, Math.min(east, northWest));
  }

  // ---- One shared meadow color field -----------------------------------------
  // Ground, grass and the nearby land all take their color from here, so every
  // grass tuft grows out of ground of the same hue (no visible two-layer look).
  // Big soft patches of muted, painted greens (art team reference photos):
  // deep olive, olive green, sunny yellow-olive, dry straw. Kept low in
  // saturation so the meadow reads as painted grass, not bright lawn green.
  private int meadowColor(float x, float z) {
    // Wide, gentle blends (soft transitions between the color patches)
    float big = valueNoise(x / 220.0f + 3.0f, z / 220.0f + 3.0f, 91);
    float sunny = valueNoise(x / 120.0f + 5.0f, z / 120.0f + 5.0f, 92);
    int c = lerpColor(color(84, 108, 44), color(112, 134, 54), big);
    c = lerpColor(c, color(146, 150, 74), smooth01(0.3f, 1.0f, sunny) * 0.5f);
    return lerpColor(c, color(160, 150, 92), meadowDry(x, z) * 0.45f);
  }

  // 0..1: how dry / straw-colored the meadow is around (x, z).
  private float meadowDry(float x, float z) {
    return smooth01(0.45f, 1.0f, valueNoise(x / 160.0f + 7.0f, z / 160.0f + 7.0f, 93));
  }

  private int scaleColor(int c, float f) {
    return color(red(c) * f, green(c) * f, blue(c) * f);
  }

  // Ground = meadow color a bit darker (it sits in the grass's shade).
  private int groundColor(float x, float z) {
    return scaleColor(meadowColor(x, z), 0.82f);
  }

  // Gentle mounds in the meadow (units UP from the floor). Flat on the path,
  // at the doorways, under pedestals and screens, and toward the room edge,
  // so nothing sinks or floats and the far land meets the meadow cleanly.
  private float meadowBump(float x, float z) {
    float mound = valueNoise(x / 70.0f + 11.0f, z / 70.0f + 11.0f, 94) * 0.7f
                + valueNoise(x / 28.0f + 13.0f, z / 28.0f + 13.0f, 95) * 0.3f;
    float edgeFade = (1.0f - smooth01(430.0f, 490.0f, Math.abs(x))) * (1.0f - smooth01(530.0f, 590.0f, Math.abs(z)));
    float pathFlat = smooth01(25.0f, 60.0f, pathDistance(x, z));
    float pedestalFlat = smooth01(55.0f, 90.0f, Math.min(dist(x, z, -STATUE_X, 0.0f), dist(x, z, STATUE_X, 0.0f)));
    float screenFlat = smooth01(10.0f, 70.0f, screenDistance(x, z));
    return 9.0f * mound * edgeFade * pathFlat * pedestalFlat * screenFlat;
  }

  // True when a compass angle points at one of the snowy peaks, so big clouds
  // can stay out of the way and the peaks rise clear into the blue sky.
  private boolean nearSnowPeak(float angle) {
    return snowPeak(angle, -1.85f) > 0.0f || snowPeak(angle, -1.2f) > 0.0f
        || snowPeak(angle, 0.35f) > 0.0f || snowPeak(angle, 2.6f) > 0.0f;
  }

  // One pointed snowy peak centred on a compass angle (radians).
  private float snowPeak(float angle, float centre) {
    float diff = (float) Math.atan2(Math.sin(angle - centre), Math.cos(angle - centre));
    float t = Math.max(0.0f, 1.0f - Math.abs(diff) / 0.15f);
    return 430.0f * (float) Math.pow(t, 1.5);
  }

  // Height of the land around the room (positive = up, negative = valley).
  // Real 3D hills (they replaced the painted near range): a shallow valley
  // around the meadow, a front row of low hills around r = 1450, then taller
  // grassy ridges rising toward the rim (r = 2050). Only the snowy peaks
  // behind them are still a painting (far enough that it never shows).
  // Neighbour rooms sit in the North/South corridor (|x| < 510) up to |z| = 1812,
  // so inside the corridor the land stays flat until r > 1900 (|z| > 1830).
  private float landHeight(float x, float z) {
    float r = (float) Math.sqrt(x * x + z * z);
    // At the far end of the corridor the hills only rise to about 60% and
    // over a longer run (1960 -> 2120), so that slope is not a steep wall.
    // (It starts at 1960, well past Room 3's far corners at r = 1876: the
    // land triangles that reach under Room 3 stay flat, under its floor.)
    float corridorSafe = Math.max(smooth01(560.0f, 1200.0f, Math.abs(x)), 0.6f * smooth01(1960.0f, 2120.0f, r));
    float angle = (float) Math.atan2(z, x);

    float nearZone = smooth01(650.0f, 1100.0f, r);
    float footZone = smooth01(1250.0f, 1750.0f, r);
    float rolling = (float) (0.55 + 0.22 * Math.sin(x * 0.0024 + 1.3)
                                  + 0.18 * Math.sin(z * 0.0019 + 0.4)
                                  + 0.12 * Math.sin((x + z) * 0.0041 + 2.1));
    float valleyDrop = 170.0f * nearZone * (1.0f - footZone);
    float undulation = 45.0f * rolling * nearZone;

    // Front row of low, rounded hills (a dip behind them separates the rows)
    float rowShape = (float) Math.exp(-Math.pow((r - 1450.0f) / 170.0f, 2.0));
    float frontRow = 170.0f * rowShape * (0.35f + 0.65f * ringNoise(angle, 5.0f, 64));

    // Back ridges: tall and uneven along the circle, with bumps across it
    float ridges = 0.45f * ringNoise(angle, 3.0f, 61) + 0.25f * ringNoise(angle, 8.0f, 62)
                 + 0.3f * valueNoise(x / 300.0f + 40.0f, z / 300.0f + 40.0f, 63);
    float backHills = (60.0f + 420.0f * ridges) * smooth01(1550.0f, 2000.0f, r);

    return (undulation - valleyDrop + frontRow + backHills) * corridorSafe;
  }

  // Land color: meadow near the room, soft patchwork fields in the valley,
  // olive grassy hills (soft darker and lighter patches), lit by the sun
  // according to the slope, then a warm gray evening haze that grows with distance
  // (aerial perspective: farther hills look paler, which reads as depth).
  private int landColor(float x, float z, float h, float r) {
    int c = groundColor(x, z);

    float valley = smooth01(650.0f, 900.0f, r) * (1.0f - smooth01(1350.0f, 1600.0f, r));
    // Soft patchwork: two smooth noises blend four field colors, so the
    // patches fade into each other (no hard-edged squares; the hill grass
    // takes its color from here, so hard edges showed as a mosaic)
    float tone = valueNoise((x + z * 0.35f) / 220.0f + 11.0f, (z - x * 0.35f) / 190.0f + 11.0f, 66);
    float warmth = valueNoise((x - z * 0.3f) / 300.0f + 23.0f, (z + x * 0.3f) / 260.0f + 23.0f, 67);
    int greens = lerpColor(color(88, 110, 48), color(120, 138, 58), tone);
    int golds = lerpColor(color(146, 150, 74), color(162, 152, 92), tone);
    int field = lerpColor(greens, golds, smooth01(0.3f, 0.8f, warmth));
    c = lerpColor(c, field, valley * 0.55f);

    // Grassy hills: big soft patches between deep olive and sunny olive
    float hillAmount = smooth01(30.0f, 220.0f, h);
    float hillPatch = valueNoise(x / 260.0f + 31.0f, z / 260.0f + 31.0f, 65);
    int hillC = lerpColor(color(82, 102, 46), color(150, 150, 80), hillPatch);
    c = lerpColor(c, hillC, hillAmount * 0.85f);

    c = scaleColor(c, landLight(x, z));

    float haze = (float) Math.pow(smooth01(700.0f, 2050.0f, r), 1.2) * 0.5f;
    return lerpColor(c, color(192, 168, 150), haze);   // warm evening haze (dusk sky)
  }

  // Sunlight on the land from its slope: 1 on flat ground, brighter on slopes
  // that face the sun (south-west), darker on slopes facing away. The sun
  // direction is the same one the toon shader uses for the daytime sky.
  private float landLight(float x, float z) {
    float slopeX = (landHeight(x + 25.0f, z) - landHeight(x - 25.0f, z)) / 50.0f;
    float slopeZ = (landHeight(x, z + 25.0f) - landHeight(x, z - 25.0f)) / 50.0f;
    // Surface normal with y pointing UP: (-slopeX, 1, -slopeZ), normalised
    float len = (float) Math.sqrt(slopeX * slopeX + 1.0f + slopeZ * slopeZ);
    float sunDot = (-slopeX * -0.46f + 1.0f * 0.53f + -slopeZ * 0.71f) / len;
    float lit = (0.5f + 0.9f * Math.max(sunDot, -0.2f)) / (0.5f + 0.9f * 0.53f);
    return constrain(lit, 0.55f, 1.3f);
  }

  // Half of a saturated blue sky dome (radius 2300): half = +1 is the South half
  // (z >= 0), half = -1 the North half.
  private PShape buildSkyDome(int half) {
    float radius = 2300.0f;
    int rings = 18;
    int slices = 24;
    float startAngle = (half > 0) ? 0.0f : PI;

    PShape s = createShape();
    s.beginShape(QUADS);
    s.noStroke();
    for (int k = 0; k < rings; k++) {
      float e0 = elevationAt(k, rings);
      float e1 = elevationAt(k + 1, rings);
      int c0 = skyColorAt(e0);
      int c1 = skyColorAt(e1);
      for (int j = 0; j < slices; j++) {
        float a0 = startAngle + PI * j / slices;
        float a1 = startAngle + PI * (j + 1) / slices;
        s.fill(c0);
        s.vertex(domeX(radius, e0, a0), domeY(radius, e0), domeZ(radius, e0, a0));
        s.vertex(domeX(radius, e0, a1), domeY(radius, e0), domeZ(radius, e0, a1));
        s.fill(c1);
        s.vertex(domeX(radius, e1, a1), domeY(radius, e1), domeZ(radius, e1, a1));
        s.vertex(domeX(radius, e1, a0), domeY(radius, e1), domeZ(radius, e1, a0));
      }
    }
    s.endShape();
    return s;
  }

  // Ring elevations from 0.3 rad below the horizon up to straight overhead,
  // packed more tightly near the horizon where the colors change fastest.
  private float elevationAt(int k, int rings) {
    float t = (float) k / rings;
    return -0.3f + (HALF_PI + 0.3f) * (float) Math.pow(t, 1.6);
  }

  // The same dusk sky as Room 3 (art team 2026-12-15: one style for both
  // rooms): peach at the horizon, gray-blue higher up, deep blue overhead.
  // Same colors and the same rule as Room 3's DuskCourtyard sky, so the sky
  // matches when a visitor looks from one room into the other.
  private int skyColorAt(float elevation) {
    float up = (float) Math.sin(elevation);
    int horizon = color(234, 170, 127);
    int blue = color(101, 126, 151);
    int zenith = color(35, 60, 84);
    if (up < 0.0f) {
      return lerpColor(horizon, color(76, 89, 101), constrain(-up * 3.0f, 0.0f, 1.0f));
    } else if (up < 0.25f) {
      return lerpColor(horizon, blue, up * 4.0f);
    } else {
      return lerpColor(blue, zenith, (up - 0.25f) / 0.75f);
    }
  }

  private float domeX(float radius, float elevation, float angle) {
    return radius * (float) (Math.cos(elevation) * Math.cos(angle));
  }

  private float domeY(float radius, float elevation) {
    return 130.0f - radius * (float) Math.sin(elevation);
  }

  private float domeZ(float radius, float elevation, float angle) {
    return radius * (float) (Math.cos(elevation) * Math.sin(angle));
  }

  // Half of the land disc (radius 2050): meadow, valley, 3D grassy hills.
  // Flat parts sit at y = 130.5 so they hide under a neighbour room's floor.
  // The land carries a brush texture (paintLandDetail) on top of its vertex
  // colors, so the hills show small strokes and dabs instead of flat paint.
  private PShape buildDistantLand(int half, PImage detail) {
    int rings = 72;
    int slices = 160;
    float maxRadius = 2050.0f;
    float startAngle = (half > 0) ? 0.0f : PI;

    PShape s = createShape();
    s.beginShape(QUADS);
    s.textureMode(NORMAL);   // texture coordinates 0..1 (not left to a global setting)
    s.texture(detail);
    s.noStroke();
    for (int i = 0; i < rings; i++) {
      float r0 = maxRadius * (float) Math.pow((float) i / rings, 1.4);
      float r1 = maxRadius * (float) Math.pow((float) (i + 1) / rings, 1.4);
      for (int j = 0; j < slices; j++) {
        float a0 = startAngle + PI * j / slices;
        float a1 = startAngle + PI * (j + 1) / slices;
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
    float x = r * (float) Math.cos(angle);
    float z = r * (float) Math.sin(angle);
    float h = landHeight(x, z);
    // On a textured shape Processing colors each point with its TINT
    int c = landColor(x, z, h, r);
    s.fill(c);
    s.tint(c);
    // Texture position: the point is pushed outward by its height, which is
    // roughly how far you walk up the slope. Hills rise toward the rim, so a
    // steep slope gets more texture instead of one row of pixels stretched
    // into tall streaks (which a straight top-down projection gave).
    float unrolled = (r + 0.9f * Math.max(h, 0.0f)) / Math.max(r, 1.0f);
    float u = (x * unrolled + 2600.0f) / 5200.0f;
    float v = (z * unrolled + 2600.0f) / 5200.0f;
    s.vertex(x, 130.5f - h, z, u, v);
  }

  // Brush texture for the land (1792 x 1792 pixels for a 5200 x 5200 area:
  // the land disc plus room for the slopes, about 2.9 units per pixel). It is almost white:
  // it only darkens or lightens the land's own color a little (dark dabs like
  // shadowed grass clumps, light yellowish flecks like sunny blade tips).
  private PImage paintLandDetail() {
    int size = 1792;
    PImage img = createImage(size, size, RGB);
    for (int py = 0; py < size; py++) {
      for (int px = 0; px < size; px++) {
        float x = -2600.0f + (px + 0.5f) * 5200.0f / size;
        float z = -2600.0f + (py + 0.5f) * 5200.0f / size;
        float f = 0.86f + 0.08f * valueNoise(x / 11.0f, z / 11.0f, 120)
                        + 0.06f * valueNoise(x / 45.0f, z / 45.0f, 121);
        float r = f;
        float g = f;
        float b = f;
        if (valueNoise(x / 8.0f + 3.0f, z / 8.0f + 3.0f, 122) > 0.72f) {
          r = r * 0.84f;
          g = g * 0.87f;
          b = b * 0.86f;
        } else if (valueNoise(x / 7.0f + 9.0f, z / 7.0f + 9.0f, 123) > 0.78f) {
          r = Math.min(r * 1.12f, 1.0f);
          g = Math.min(g * 1.1f, 1.0f);
          b = b * 0.96f;
        }
        img.set(px, py, color(r * 255.0f, g * 255.0f, b * 255.0f));
      }
    }
    return img;
  }

  // Grass on the hills (outside the room, never in the North/South corridor
  // where neighbour rooms stand). Tufts sit on rings around the room; the
  // farther out, the bigger and farther apart they are, so on screen they look
  // about as dense as the meadow grass (art team, 2026-12-10: "at least as
  // dense as inside"), without costing millions of blades.
  private PShape buildHillGrass(int half) {
    float startAngle = (half > 0) ? 0.0f : PI;
    int slices = 300;
    PShape s = createShape();
    s.beginShape(QUADS);
    s.noStroke();
    float ringR = 650.0f;
    int ring = 0;
    while (ringR < 2020.0f) {
      for (int j = 0; j < slices; j++) {
        float angle = startAngle + PI * (j + hash01(ring * 7 + half * 500, j + 40)) / slices;
        float r = ringR * (1.0f + 0.02f * hash01(j + 900, ring * 5 + half * 300));
        float x = r * (float) Math.cos(angle);
        float z = r * (float) Math.sin(angle);
        // (beyond r = 1960 the corridor is past the neighbour rooms: hills again)
        boolean inCorridor = Math.abs(x) < 580.0f && r < 1960.0f;
        // Near the room the meadow's own fading grass is already there
        boolean kept = hash01(j * 3 + 77, ring * 11 + half * 900) > outerGrassFade(x, z);
        if (!inCorridor && kept) {
          addHillTuft(s, x, z, r, ring * 1000 + j + half * 70000);
        }
      }
      ringR = ringR * 1.013f;
      ring++;
    }
    s.endShape();
    return s;
  }

  // One hill tuft: 3 short blades sized to the distance, colored from the land under
  // them (so the haze and the slope light match), lighter and warmer at the tips.
  private void addHillTuft(PShape s, float x, float z, float r, int id) {
    float h = landHeight(x, z);
    int landC = landColor(x, z, h, r);
    float haze = (float) Math.pow(smooth01(700.0f, 2050.0f, r), 1.2);
    int rootC = scaleColor(landC, 0.86f);
    int tipC = lerpColor(scaleColor(landC, 1.12f), color(196, 186, 118), 0.16f * (1.0f - haze));
    int midC = lerpColor(rootC, tipC, 0.45f);
    float baseY = 130.5f - h + 0.5f;
    float growth = valueNoise(x / 140.0f + 5.0f, z / 140.0f + 5.0f, 124);
    float startAngle = TWO_PI * hash01(id, 17);
    for (int b = 0; b < 3; b++) {
      float h1 = hash01(id + b * 31, 23);
      float h2 = hash01(id + b * 47, 29);
      float height = r * 0.013f * (0.6f + 0.5f * h1) * (0.6f + 0.7f * growth);
      float width = r * 0.0055f * (0.8f + 0.4f * h2);
      float out = startAngle + TWO_PI * b / 3 + (h2 - 0.5f) * 1.0f;
      float lean = height * (0.25f + 0.3f * h1);
      float leanX = (float) Math.cos(out) * lean;
      float leanZ = (float) Math.sin(out) * lean;
      float bx = x + (float) Math.cos(out) * width * 0.4f;
      float bz = z + (float) Math.sin(out) * width * 0.4f;
      addBladeParts(s, bx, bz, baseY, height, width, out + HALF_PI, leanX, leanZ, rootC, midC, tipC, 2);
    }
  }

  // Land + hill grass, unlit. With the shader: the paint shader multiplies the
  // brush texture into the land colors and warms them at sunset; the hill grass
  // goes through the toon shader like the meadow grass.
  private void drawLand(boolean north, boolean south, boolean useShader) {
    noLights();
    if (useShader) {
      shader(this.paintShader);
      this.paintShader.set("uMode", 2);
      this.paintShader.set("uSunset", this.sunsetAmount);
    }
    if (north) {
      shape(this.landNorth);
    }
    if (south) {
      shape(this.landSouth);
    }
    if (useShader) {
      // The toon shader is a light shader: with noLights() Processing would
      // silently swap in its default shader, and the hill grass would skip the
      // sunset colors and glow in daytime green (bug found 2026-12-10). Mode 0
      // ignores the lights anyway, so switch them on just for this draw.
      lights();
      shader(this.toonShader);
      this.toonShader.set("uMode", 0);
    }
    // Hill grass in our own room or when rendered inside a doorway portal
    boolean myRoom = isMyRoom() || this.portalRenderMode;
    if (north && myRoom) {
      shape(this.hillGrassNorth);
    }
    if (south && myRoom) {
      shape(this.hillGrassSouth);
    }
    if (useShader) {
      resetShader();
    }
  }

  // ---- Comic-style objects (clouds, rocks) ----------------------------------
  // These shapes store a plain base color plus a NORMAL (the direction each
  // point of the surface faces). The toon shader turns that into a hard
  // light/shadow edge with an ink outline. Without the shader file, Processing's
  // normal lighting still shades them smoothly (graceful fallback).

  // A squashed sphere. Its normals are "bent" toward (bendX, bendY, bendZ) by
  // `bend` (0..1), so many small lumps light up like ONE big round mass, which
  // is how painted anime trees and clouds read.
  private void addToonBlob(PShape s, float cx, float cy, float cz, float rx, float ry, float rz, int baseC,
                           float bendX, float bendY, float bendZ, float bend, boolean flatBottom, int rings, int slices) {
    s.fill(baseC);
    for (int i = 0; i < rings; i++) {
      float u0 = -HALF_PI + PI * i / rings;
      float u1 = -HALF_PI + PI * (i + 1) / rings;
      for (int j = 0; j < slices; j++) {
        float v0 = TWO_PI * j / slices;
        float v1 = TWO_PI * (j + 1) / slices;
        addToonBlobVertex(s, cx, cy, cz, rx, ry, rz, u0, v0, bendX, bendY, bendZ, bend, flatBottom);
        addToonBlobVertex(s, cx, cy, cz, rx, ry, rz, u0, v1, bendX, bendY, bendZ, bend, flatBottom);
        addToonBlobVertex(s, cx, cy, cz, rx, ry, rz, u1, v1, bendX, bendY, bendZ, bend, flatBottom);
        addToonBlobVertex(s, cx, cy, cz, rx, ry, rz, u1, v0, bendX, bendY, bendZ, bend, flatBottom);
      }
    }
  }

  private void addToonBlobVertex(PShape s, float cx, float cy, float cz, float rx, float ry, float rz,
                                 float u, float v, float bendX, float bendY, float bendZ, float bend,
                                 boolean flatBottom) {
    float up = (float) Math.sin(u);
    float ring = (float) Math.cos(u);
    float nx = ring * (float) Math.cos(v);
    float ny = -up;
    float nz = ring * (float) Math.sin(v);
    if (flatBottom && up < -0.3f) {
      up = -0.3f;
      nx = nx * 0.3f;
      ny = 1.0f;
      nz = nz * 0.3f;
    }
    float px = cx + ring * (float) Math.cos(v) * rx;
    float py = cy - up * ry;
    float pz = cz + ring * (float) Math.sin(v) * rz;

    // Bend the normal toward "away from the bend centre"
    float ox = px - bendX;
    float oy = py - bendY;
    float oz = pz - bendZ;
    float oLen = Math.max(0.001f, (float) Math.sqrt(ox * ox + oy * oy + oz * oz));
    nx = nx * (1.0f - bend) + (ox / oLen) * bend;
    ny = ny * (1.0f - bend) + (oy / oLen) * bend;
    nz = nz * (1.0f - bend) + (oz / oLen) * bend;
    float nLen = Math.max(0.001f, (float) Math.sqrt(nx * nx + ny * ny + nz * nz));

    s.normal(nx / nLen, ny / nLen, nz / nLen);
    s.vertex(px, py, pz);
  }

  // ---- Painted mountain ranges ----------------------------------------------
  // Like the layered background boards of an anime film, a painted panorama
  // circles the gallery: a far range of sharp snowy peaks (r = 2150, 3 ridge
  // layers). It is painted pixel by pixel at start-up into a 4096-pixel-wide
  // texture covering 360 degrees; nearer layers are clearer, farther ones
  // hazier. (The near hills are real 3D land now, see landHeight.)

  // Seamless noise around the circle: sample 2D noise on a circle of radius k,
  // so angle 0 and angle 2*PI give the same value (no seam in the panorama).
  private float ringNoise(float angle, float k, int seed) {
    return valueNoise((float) Math.cos(angle) * k + 50.0f, (float) Math.sin(angle) * k + 50.0f, seed);
  }

  // Ridge altitude (units above the meadow floor) of one layer of the range:
  // layer 0 = tallest back ridge with the snowy peaks, 1 and 2 = lower ridges
  // in front.
  private float rangeHeight(float angle, int layer) {
    if (layer == 0) {
      float ridge = 400.0f + 220.0f * ringNoise(angle, 1.0f, 51) + 110.0f * ringNoise(angle, 2.6f, 52)
                  + 45.0f * ringNoise(angle, 7.0f, 53);
      float peaks = snowPeak(angle, -1.85f) + snowPeak(angle, -1.2f) + snowPeak(angle, 0.35f) + snowPeak(angle, 2.6f);
      return ridge + peaks * (1.05f + 0.2f * ringNoise(angle, 16.0f, 54));
    } else if (layer == 1) {
      return 300.0f + 180.0f * ringNoise(angle, 1.3f, 55) + 90.0f * ringNoise(angle, 3.1f, 56)
           + 35.0f * ringNoise(angle, 8.0f, 57);
    } else {
      return 170.0f + 150.0f * ringNoise(angle, 1.6f, 58) + 70.0f * ringNoise(angle, 3.7f, 59)
           + 30.0f * ringNoise(angle, 9.0f, 60);
    }
  }

  // Ridge slope (height change per unit of distance along the ring), measured
  // over a window of +/- delta radians: a wide window follows the big mountain
  // mass, a narrow one follows small ridges near the top.
  private float rangeSlope(float angle, int layer, float delta, float radius) {
    return (rangeHeight(angle + delta, layer) - rangeHeight(angle - delta, layer)) / (2.0f * delta * radius);
  }

  // Paint a whole range, back layer first; each nearer layer paints over it.
  private PImage paintMountainRange() {
    int w = 4096;
    int h = 416;
    float topY = -1350.0f;
    float bottomY = 400.0f;
    float radius = 2150.0f;
    float unitsPerPx = (bottomY - topY) / h;
    float sunAx = (float) Math.cos(PI * 0.68f);
    float sunAz = (float) Math.sin(PI * 0.68f);
    int haze = color(198, 172, 152);   // warm evening haze (dusk sky)
    int layers = 3;

    PImage img = createImage(w, h, ARGB);
    for (int y = 0; y < h; y++) {
      for (int x = 0; x < w; x++) {
        img.set(x, y, color(red(haze), green(haze), blue(haze), 0));
      }
    }

    for (int layer = 0; layer < layers; layer++) {
      float layerHaze = 0.46f - 0.1f * layer;
      for (int x = 0; x < w; x++) {
        float a = TWO_PI * x / w;
        float ridge = rangeHeight(a, layer);
        float slopeTop = rangeSlope(a, layer, 0.004f, radius);
        float slopeMid = rangeSlope(a, layer, 0.02f, radius);
        float slopeLow = rangeSlope(a, layer, 0.06f, radius);
        float radialDotSun = (float) Math.cos(a) * sunAx + (float) Math.sin(a) * sunAz;
        float tangentDotSun = -(float) Math.sin(a) * sunAx + (float) Math.cos(a) * sunAz;

        for (int y = 0; y < h; y++) {
          float alt = 130.0f - (topY + (y + 0.5f) * unitsPerPx);
          float edgeWobble = (valueNoise(x / 3.0f, y / 3.0f, 11 + layer) - 0.5f) * 4.0f;
          float below = ridge - alt;
          float cover = smooth01(-unitsPerPx * 0.7f, unitsPerPx * 0.7f, below + edgeWobble);
          if (cover > 0.0f) {
            // Ridges near the top, whole mountain masses lower down
            float slope;
            if (below < 60.0f) {
              slope = lerp(slopeTop, slopeMid, below / 60.0f);
            } else {
              slope = lerp(slopeMid, slopeLow, constrain((below - 60.0f) / 300.0f, 0.0f, 1.0f));
            }
            float facing = -0.5f * radialDotSun - 1.6f * slope * tangentDotSun;
            float brush = (valueNoise(x / 10.0f, below / 26.0f, 21 + layer) * 0.65f
                         + valueNoise(x / 4.0f, below / 9.0f, 31 + layer) * 0.35f) - 0.5f;
            float v = facing + brush * 0.3f + ((below < 10.0f) ? 0.08f : 0.0f);
            float lit = 0.7f * smooth01(-0.05f, 0.05f, v) + 0.3f * smooth01(-0.45f, 0.45f, v);

            // Snow on top, bare rock below it, grassy slopes at the foot
            int c;
            float snowLine = 640.0f + (ringNoise(a, 9.0f, 41) - 0.5f) * 160.0f;
            float rockLine = 450.0f + (ringNoise(a, 5.0f, 42) - 0.5f) * 120.0f;
            if (alt > snowLine) {
              c = lerpColor(color(170, 182, 224), color(252, 252, 255), lit);
              float crack = valueNoise(x / 2.2f, below / 40.0f, 43);
              if (crack > 0.78f) {
                c = lerpColor(c, color(120, 120, 156), 0.6f);
              }
            } else if (alt > rockLine) {
              c = lerpColor(color(102, 104, 142), color(176, 170, 184), lit);
            } else {
              c = lerpColor(color(80, 98, 62), color(150, 154, 88), lit);
            }
            float fog = 0.8f * (layerHaze + 0.32f * (1.0f - smooth01(0.0f, 500.0f, alt)));
            c = lerpColor(c, haze, constrain(fog, 0.0f, 0.85f));

            // Blend over whatever farther layer is already painted here
            int under = img.get(x, y);
            float underAlpha = alpha(under) / 255.0f;
            int mixed = (underAlpha > 0.0f) ? lerpColor(under, c, cover) : c;
            float outAlpha = Math.max(underAlpha, cover);
            img.set(x, y, color(red(mixed), green(mixed), blue(mixed), outAlpha * 255.0f));
          }
        }
      }
    }
    return img;
  }

  // Half of a painted range as a ring of flat panels (u = angle / 2*PI).
  private PShape buildRangeBand(int half, PImage tex, float radius, float topY, float bottomY) {
    PShape s = createShape();
    s.beginShape(QUADS);
    s.textureMode(NORMAL);   // texture coordinates 0..1 (not left to a global setting)
    s.texture(tex);
    s.noStroke();
    int segments = 96;
    float start = (half > 0) ? 0.0f : PI;
    for (int j = 0; j < segments; j++) {
      float a0 = start + PI * j / segments;
      float a1 = start + PI * (j + 1) / segments;
      float u0 = a0 / TWO_PI;
      float u1 = a1 / TWO_PI;
      float x0 = radius * (float) Math.cos(a0);
      float z0 = radius * (float) Math.sin(a0);
      float x1 = radius * (float) Math.cos(a1);
      float z1 = radius * (float) Math.sin(a1);
      s.vertex(x0, topY, z0, u0, 0.0f);
      s.vertex(x1, topY, z1, u1, 0.0f);
      s.vertex(x1, bottomY, z1, u1, 1.0f);
      s.vertex(x0, bottomY, z0, u0, 1.0f);
    }
    s.endShape();
    return s;
  }

  // Draw the painted far mountain range, unlit, through the paint shader.
  private void drawMountainRanges(boolean north, boolean south, boolean useShader) {
    noLights();
    if (useShader) {
      shader(this.paintShader);
      this.paintShader.set("uMode", 0);
      this.paintShader.set("uSunset", this.sunsetAmount);
    }
    if (north) {
      shape(this.farRangeNorth);
    }
    if (south) {
      shape(this.farRangeSouth);
    }
    if (useShader) {
      resetShader();
    }
  }

  // ---- Painted clouds --------------------------------------------------------
  // Anime background clouds are PAINTINGS, not 3D balls. So at start-up we paint
  // 8 cloud pictures into one 1024 x 1024 texture ("atlas", 2 columns x 4 rows
  // of 512 x 256 cells) and show them on big flat cards that face the gallery.
  // Clouds are ~1900 units away, so walking around never reveals that they are
  // flat. Steps for each cloud picture:
  //   1. stamp soft round "puffs" into a density image (they melt into one shape)
  //   2. alpha = density above a threshold, with noise so the edge looks brushed
  //   3. light = brighter where there is empty sky above, darker toward the flat
  //      bottom, softly blended from lavender shadow to white.
  // Cells: 0-3 towering cumulus, 4-5 wide cumulus, 6 low cloud bank, 7 small cloud.

  // Smooth value noise in [0, 1] (bilinear blend of hashed grid corners).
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

  // Layered noise (4 octaves): big wobbles plus fine brush grain.
  private float brushNoise(float x, float y, int seed) {
    float sum = 0.0f;
    float amp = 0.5f;
    float freq = 1.0f;
    for (int o = 0; o < 4; o++) {
      sum += amp * valueNoise(x * freq, y * freq, seed + o * 7);
      amp *= 0.5f;
      freq *= 2.0f;
    }
    return sum / 0.9375f;
  }

  // Add one soft puff into the density image (gray value 0..255 in red).
  private void stampPuff(PImage dens, float cx, float cy, float r, float strength) {
    int x0 = Math.max(0, (int) Math.floor(cx - r * 1.6f));
    int x1 = Math.min(dens.width - 1, (int) Math.ceil(cx + r * 1.6f));
    int y0 = Math.max(0, (int) Math.floor(cy - r * 1.6f));
    int y1 = Math.min(dens.height - 1, (int) Math.ceil(cy + r * 1.6f));
    for (int y = y0; y <= y1; y++) {
      for (int x = x0; x <= x1; x++) {
        float dx = (x - cx) / r;
        float dy = (y - cy) / (r * 0.9f);
        float d2 = dx * dx + dy * dy;
        if (d2 < 2.56f) {
          float add = strength * (float) Math.exp(-d2 * 0.6f);
          float now = Math.min(255.0f, red(dens.get(x, y)) + add);
          dens.set(x, y, color(now));
        }
      }
    }
  }

  // A puff plus 2 small bumps on its upper rim ("cauliflower" outline).
  private void stampPuffWithBumps(PImage dens, float cx, float cy, float r, int seed) {
    stampPuff(dens, cx, cy, r, 110.0f);
    for (int b = 0; b < 2; b++) {
      float ang = radians(35.0f + 110.0f * hash01(seed, b));
      float br = r * (0.32f + 0.13f * hash01(seed + 5, b));
      stampPuff(dens, cx + r * 0.85f * (float) Math.cos(ang), cy - r * 0.85f * (float) Math.sin(ang), br, 95.0f);
    }
  }

  // Lay out the puffs of cloud picture k inside its atlas cell.
  private void stampCloudShape(PImage dens, int k) {
    float ox = (k % 2) * 512.0f;
    float oy = (k / 2) * 256.0f;
    if (k < 4) {
      int base = 5 + (int) (2.0f * hash01(k, 201));
      for (int i = 0; i < base; i++) {
        float fromMiddle = Math.abs(i - (base - 1) * 0.5f) / base;
        float x = 95.0f + i * 322.0f / (base - 1) + (hash01(k, i + 210) - 0.5f) * 20.0f;
        float r = (38.0f + 14.0f * hash01(k, i + 220)) * (1.0f - 0.3f * fromMiddle);
        stampPuffWithBumps(dens, ox + x, oy + 172.0f, r, k * 50 + i);
      }
      for (int i = 0; i < 3; i++) {
        float x = 170.0f + i * 85.0f + (hash01(k, i + 230) - 0.5f) * 24.0f;
        float r = 40.0f + 12.0f * hash01(k, i + 240);
        stampPuffWithBumps(dens, ox + x, oy + 128.0f, r, k * 50 + 20 + i);
      }
      if (k % 2 == 0) {
        stampPuffWithBumps(dens, ox + 230.0f, oy + 90.0f, 44.0f, k * 50 + 30);
        stampPuffWithBumps(dens, ox + 292.0f, oy + 94.0f, 40.0f, k * 50 + 31);
      } else {
        stampPuffWithBumps(dens, ox + 262.0f, oy + 92.0f, 46.0f, k * 50 + 32);
      }
    } else if (k < 6) {
      for (int i = 0; i < 7; i++) {
        float x = 70.0f + i * 62.0f + (hash01(k, i + 250) - 0.5f) * 16.0f;
        float r = 32.0f + 10.0f * hash01(k, i + 260);
        stampPuffWithBumps(dens, ox + x, oy + 175.0f, r, k * 50 + i);
      }
      for (int i = 0; i < 4; i++) {
        float x = 130.0f + i * 84.0f + (hash01(k, i + 270) - 0.5f) * 20.0f;
        float r = 34.0f + 10.0f * hash01(k, i + 280);
        stampPuffWithBumps(dens, ox + x, oy + 140.0f, r, k * 50 + 20 + i);
      }
    } else if (k == 6) {
      for (int i = 0; i < 10; i++) {
        float x = 45.0f + i * 47.0f + (hash01(k, i + 290) - 0.5f) * 12.0f;
        float r = 22.0f + 8.0f * hash01(k, i + 300);
        stampPuff(dens, ox + x, oy + 172.0f, r, 120.0f);
        stampPuff(dens, ox + x + 18.0f, oy + 160.0f - 10.0f * hash01(k, i + 310), r * 0.6f, 95.0f);
      }
    } else {
      for (int i = 0; i < 4; i++) {
        float x = 175.0f + i * 54.0f;
        stampPuffWithBumps(dens, ox + x, oy + 160.0f, 28.0f + 6.0f * hash01(k, i + 320), k * 50 + i);
      }
      stampPuffWithBumps(dens, ox + 255.0f, oy + 134.0f, 30.0f, k * 50 + 10);
    }
  }

  // Bottom line and vertical middle of each picture (used for flat bottoms
  // and the top-lit / bottom-shaded gradient).
  private float cloudBottom(int k) {
    if (k < 4) {
      return 205.0f;
    } else if (k < 6) {
      return 200.0f;
    } else if (k == 6) {
      return 190.0f;
    } else {
      return 185.0f;
    }
  }

  private float cloudMiddle(int k) {
    if (k < 4) {
      return 140.0f;
    } else if (k < 6) {
      return 160.0f;
    } else if (k == 6) {
      return 172.0f;
    } else {
      return 155.0f;
    }
  }

  private PImage buildCloudAtlas() {
    int size = 1024;
    PImage dens = createImage(size, size, RGB);
    for (int k = 0; k < 8; k++) {
      stampCloudShape(dens, k);
    }

    PImage atlas = createImage(size, size, ARGB);
    int shadow = color(176, 180, 222);
    int lit = color(255, 255, 253);
    float threshold = 0.235f;
    for (int y = 0; y < size; y++) {
      int k0 = (y / 256) * 2;
      float ly = y % 256;
      for (int x = 0; x < size; x++) {
        int k = k0 + x / 512;
        float density = red(dens.get(x, y)) / 255.0f;
        float bottom = cloudBottom(k);
        density = density * (1.0f - smooth01(bottom - 14.0f, bottom + 2.0f, ly));

        if (density < threshold - 0.12f) {
          atlas.set(x, y, color(176, 180, 222, 0));
        } else {
          // Brushed edge: wobbly outline + horizontal dry-brush streaks + grain
          float wobble = brushNoise(x / 14.0f, y / 14.0f, 1) - 0.5f;
          float streak = valueNoise(x / 38.0f, y / 5.0f, 2) - 0.5f;
          float grain = valueNoise(x / 3.5f, y / 3.5f, 3) - 0.5f;
          float alpha = smooth01(threshold - 0.035f, threshold + 0.035f,
                                 density + wobble * 0.12f + streak * 0.06f + grain * 0.03f);

          // Soft lighting: empty sky above -> lit, density below -> shaded
          float above = red(dens.get(x, Math.max(0, y - 10))) / 255.0f;
          float below = red(dens.get(x, Math.min(size - 1, y + 10))) / 255.0f;
          float light = 0.5f + (below - above) * 1.15f
                      + (cloudMiddle(k) - ly) / 256.0f * 0.9f
                      - smooth01(bottom - 40.0f, bottom, ly) * 0.35f
                      + (brushNoise(x / 22.0f, y / 22.0f, 4) - 0.5f) * 0.35f;
          int c = lerpColor(shadow, lit, smooth01(0.3f, 0.7f, light));
          atlas.set(x, y, color(red(c), green(c), blue(c), alpha * 255.0f));
        }
      }
    }
    return atlas;
  }

  // Cloud cards in one half of the sky, drawn far-to-near: low bank, big
  // cumulus (kept off the snowy peaks), small high clouds. Every card stays
  // above y = -258 (higher than any room) and inside the sky dome.
  private PShape buildCloudCards(int half, PImage atlas) {
    PShape s = createShape();
    s.beginShape(QUADS);
    s.textureMode(NORMAL);   // texture coordinates 0..1 (not left to a global setting)
    s.texture(atlas);
    s.noStroke();

    for (int i = 0; i < 10; i++) {
      float a = TWO_PI * i / 10 + 0.2f;
      boolean gap = hash01(i, 401) < 0.3f;
      if (!gap && inHalf((float) Math.sin(a), half)) {
        addCloudCard(s, a, radians(13.6f), 2040.0f, 800.0f, 6, i);
      }
    }
    for (int i = 0; i < 12; i++) {
      float a = TWO_PI * (i + 0.6f * hash01(i, 403)) / 12;
      if (inHalf((float) Math.sin(a), half) && !nearSnowPeak(a)) {
        int k = (int) (6.0f * hash01(i, 405));
        float w = 760.0f + 240.0f * hash01(i, 407);
        addCloudCard(s, a, radians(13.5f + 3.5f * hash01(i, 409)), 1800.0f, w, k, i + 20);
      }
    }
    for (int i = 0; i < 8; i++) {
      float a = TWO_PI * (i + 0.5f) / 8 + 0.35f;
      if (inHalf((float) Math.sin(a), half)) {
        float w = 300.0f + 80.0f * hash01(i, 411);
        addCloudCard(s, a, radians(26.0f + 14.0f * hash01(i, 413)), 1650.0f, w, 7, i + 40);
      }
    }
    s.endShape();
    return s;
  }

  // One card: bottom edge at elevation e, distance d, width w (height w / 2),
  // facing the gallery centre. Some cards are mirrored for variety.
  private void addCloudCard(PShape s, float a, float e, float d, float w, int k, int seed) {
    float horizontal = d * (float) Math.cos(e);
    float cx = horizontal * (float) Math.cos(a);
    float cz = horizontal * (float) Math.sin(a);
    float bottomY = 130.0f - d * (float) Math.sin(e);
    float topY = bottomY - w * 0.5f;
    float tx = -(float) Math.sin(a) * w * 0.5f;
    float tz = (float) Math.cos(a) * w * 0.5f;

    float u0 = (k % 2) * 0.5f + 0.002f;
    float u1 = u0 + 0.496f;
    float v0 = (k / 2) * 0.25f + 0.002f;
    float v1 = v0 + 0.246f;
    if (hash01(seed, 415) < 0.5f) {
      float swap = u0;
      u0 = u1;
      u1 = swap;
    }
    s.vertex(cx - tx, topY, cz - tz, u0, v0);
    s.vertex(cx + tx, topY, cz + tz, u1, v0);
    s.vertex(cx + tx, bottomY, cz + tz, u1, v1);
    s.vertex(cx - tx, bottomY, cz - tz, u0, v1);
  }

  // Draw the cloud cards unlit. Depth writing is paused so the soft transparent
  // edges blend over each other instead of cutting holes; depth TESTING stays
  // on, so mountains and hills in front still hide them.
  private void drawCloudCards(boolean north, boolean south, boolean useShader) {
    noLights();
    if (useShader) {
      shader(this.paintShader);
      this.paintShader.set("uMode", 1);
      this.paintShader.set("uSunset", this.sunsetAmount);
    }
    hint(DISABLE_DEPTH_MASK);
    if (north) {
      shape(this.cloudsNorth);
    }
    if (south) {
      shape(this.cloudsSouth);
    }
    hint(ENABLE_DEPTH_MASK);
    if (useShader) {
      resetShader();
    }
  }

  // Sun: low in the North, in the same direction as Room 3's sun (175, -770,
  // -2750 in Room 3 = -3910 in our room), with the same warm disc and halos,
  // so both rooms share one evening sun. It sinks a little lower and turns
  // more orange with the sunset amount ([L]).
  private void drawSun() {
    float a = (float) Math.atan2(-3910.0f, 175.0f);
    float e = radians(20.0f - 8.0f * this.sunsetAmount);   // just above our snowy peaks
    float d = 2050.0f;
    noStroke();
    // Drawn right after the sky without writing depth, so the mountains and
    // clouds drawn later always cover it. Depth TESTING stays on, so walls of
    // a neighbour room that were drawn before it still hide it.
    hint(DISABLE_DEPTH_MASK);
    sphereDetail(10);   // set our own detail (another room may have changed it)
    pushMatrix();
    translate(d * (float) (Math.cos(e) * Math.cos(a)), 130.0f - d * (float) Math.sin(e), d * (float) (Math.cos(e) * Math.sin(a)));
    fill(lerpColor(color(255, 224, 171), color(255, 172, 96), this.sunsetAmount));
    sphere(80);
    fill(lerpColor(color(255, 203, 151), color(255, 150, 90), this.sunsetAmount), 42);
    sphere(105);
    fill(247, 184, 131, 32);
    sphere(132);
    popMatrix();
    hint(ENABLE_DEPTH_MASK);
  }

  private float groundY(float x, float z) {
    return 130.5f - landHeight(x, z);
  }

  // Rounded gray boulders in the meadow (edge band and beside the path).
  private PShape buildMeadowProps() {
    PShape s = createShape();
    s.beginShape(QUADS);
    s.noStroke();
    addRock(s, rockX(0), 126.0f, rockZ(0), 24.0f, 16.0f, 22.0f);
    addRock(s, rockX(1), 126.0f, rockZ(1), 22.0f, 15.0f, 26.0f);
    addRock(s, rockX(2), 126.0f, rockZ(2), 26.0f, 18.0f, 22.0f);
    addRock(s, 120.0f, 127.0f, -566.0f, 18.0f, 12.0f, 16.0f);
    addRock(s, -256.0f, 128.0f, -288.0f, 12.0f, 7.0f, 10.0f);
    addRock(s, 314.0f, 128.0f, 204.0f, 10.0f, 6.0f, 12.0f);
    s.endShape();
    return s;
  }

  // Centres of the three big meadow rocks (k = 0, 1, 2). Used both to draw
  // them and in canMoveTo, so the solid spot is always where the rock is.
  private float rockX(int k) {
    if (k == 0) {
      return -436.0f;   // at the foot of the West wall, clear of it (was half inside it)
    } else if (k == 1) {
      return 476.0f;
    } else {
      return 470.0f;
    }
  }

  private float rockZ(int k) {
    if (k == 0) {
      return 40.0f;
    } else if (k == 1) {
      return 270.0f;
    } else {
      return -420.0f;
    }
  }

  private void addRock(PShape s, float x, float y, float z, float rx, float ry, float rz) {
    addToonBlob(s, x, y, z, rx, ry, rz, color(158, 158, 166), x, y + ry, z, 0.3f, true, 8, 12);
  }

  // Meadow ground inside our footprint: a mesh that follows the gentle mounds,
  // covered with a painted ground texture (meadow color + diagonal brush
  // strokes + dark grass-shadow dabs). Flat parts sit at y = 129.5, 0.5 above
  // the standard floor plane.
  private PShape buildMeadowGround(PImage tex) {
    float step = 10.0f;
    PShape s = createShape();
    s.beginShape(QUADS);
    s.textureMode(NORMAL);   // texture coordinates 0..1 (not left to a global setting)
    s.texture(tex);
    s.noStroke();
    // 100 x 120 squares of 10 x 10 units cover the room's 1000 x 1200 floor
    for (int gx = 0; gx < 100; gx++) {
      float x = -500.0f + gx * step;
      for (int gz = 0; gz < 120; gz++) {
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

  // 800 x 960 pixels for the 1000 x 1200 floor (about 1.25 units per pixel).
  private PImage paintMeadowGround() {
    int w = 800;
    int h = 960;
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

  // The painted ground color at (x, z): meadow color in the grass's shade,
  // long diagonal brush strokes, small dark dabs, and the light of the mounds.
  // Grass roots use exactly this color, so blades grow out of the ground with
  // no visible seam.
  private int groundPaint(float x, float z) {
    float along = (x * 0.8f + z * 0.6f) / 14.0f;
    float across = (-x * 0.6f + z * 0.8f) / 3.5f;
    float f = 0.92f + 0.16f * valueNoise(along, across, 96);
    if (valueNoise(x / 7.0f, z / 7.0f, 97) > 0.7f) {
      f = f * 0.9f;
    }
    return scaleColor(groundColor(x, z), f * meadowLight(x, z));
  }

  // Light on the gentle mounds: slopes that face the sun (south-west) are a
  // little brighter, slopes facing away a little darker. Ground AND grass use
  // this same value, so a patch of grass is lit like one soft mass (the trick
  // anime-style grass uses) instead of every blade having its own shading.
  private float meadowLight(float x, float z) {
    // Slope measured over 36 units (not just next door): the noise behind the
    // mounds is flat exactly on its grid lines, and a short measurement
    // turned those grid lines into visible light/dark stripes.
    float slopeX = (meadowBump(x + 18.0f, z) - meadowBump(x - 18.0f, z)) / 36.0f;
    float slopeZ = (meadowBump(x, z + 18.0f) - meadowBump(x, z - 18.0f)) / 36.0f;
    float facing = -slopeX * 0.46f + slopeZ * 0.71f;
    return constrain(1.0f + 1.6f * facing, 0.86f, 1.14f);
  }

  // Draw the painted ground unlit (paint shader warms it at sunset).
  private void drawMeadowGround(boolean useShader) {
    noLights();
    if (useShader) {
      shader(this.paintShader);
      this.paintShader.set("uMode", 0);
      this.paintShader.set("uSunset", this.sunsetAmount);
    }
    shape(this.meadowGround);
    if (useShader) {
      resetShader();
    }
  }

  // Which wind band a tuft belongs to: diagonal stripes 160 units wide, numbered
  // 0, 1, 2, 3, 2, 1, 0, 1, ... (back and forth), so two neighbouring stripes
  // always differ by just one step. Each step sways an eighth of a swing later,
  // so the gust rolls across the meadow without a visible seam between stripes.
  private int windBand(float x, float z) {
    int stripe = (int) Math.floor((x + z + 2400.0f) / 160.0f) % 6;
    if (stripe > 3) {
      return 6 - stripe;
    } else {
      return stripe;
    }
  }

  // ---- Meadow grass (art team 2026-12-15: back to the fine 12-02 grass) ----
  // Tufts of 3 long, thin blades on a jittered 10-unit grid (about 12,000
  // tufts), with small wildflowers here and there. The colors follow 3 rules:
  //   1. Each blade's root color IS the ground color under it (groundPaint),
  //      so grass and ground melt together.
  //   2. Color comes from big soft patches (meadowColor + meadowLight), shared
  //      by neighbouring tufts, not from random per-tuft shading.
  //   3. Blades get lighter and warmer toward the tip.
  // Only tufts in the given wind band are added to this shape.
  private PShape buildGrassField(int band) {
    PShape s = createShape();
    s.beginShape(QUADS);
    s.noStroke();
    // cy's stone is turned by cyTurn; work out its cos/sin once, not 12,000 times
    float turnCos = (float) Math.cos(this.cyTurn);
    float turnSin = (float) Math.sin(this.cyTurn);
    for (int gx = 0; gx < 100; gx++) {
      for (int gz = 0; gz < 120; gz++) {
        float x = constrain(-495.0f + gx * 10.0f + (hash01(gx, gz) - 0.5f) * 9.0f, -498.0f, 498.0f);
        float z = constrain(-595.0f + gz * 10.0f + (hash01(gz + 71, gx + 13) - 0.5f) * 9.0f, -598.0f, 598.0f);
        // Only this wind band's spots (cheap test first: 3 of 4 spots stop here)
        if (windBand(x, z) == band) {
          boolean onStone = onSteppingStone(x, z);
          // the stone's foot is an oval 36 x 28 in its own frame (turned by cyTurn)
          float footX = (x + STATUE_X) * turnCos - z * turnSin;
          float footZ = (x + STATUE_X) * turnSin + z * turnCos;
          float stoneDx = footX / 36.0f;
          float stoneDz = footZ / 28.0f;
          boolean onPedestal = stoneDx * stoneDx + stoneDz * stoneDz < 1.0f || dist(x, z, STATUE_X, 0.0f) < 46.0f;
          boolean onDoorSill = Math.abs(x) < 100.0f && (z < DOOR_Z + 14.0f || z > 560.0f);
          // Tall blades lean up to ~18 units: stop 18 short of the room's
          // edges (z = +-600 and x = +-500) so no blade pokes into a
          // neighbour room; beyond x = +-500 the outer grass takes over
          boolean nearNeighbourWall = Math.abs(z) > 582.0f || Math.abs(x) > 480.0f;
          if (!onStone && !onPedestal && !onDoorSill && !nearNeighbourWall) {
            addTuft(s, x, z, gx, gz);
          }
        }
      }
    }

    s.endShape();
    return s;
  }

  // Beyond the East and West edges the meadow carries on and thins out over
  // about 300 units, so it fades into the land instead of stopping at a line.
  // Never in the North/South corridor (|x| < 560 beyond |z| = 600), where
  // the neighbouring rooms stand. Drawn only in our own room (drawAllGrass).
  private PShape buildOuterGrass(int band) {
    PShape s = createShape();
    s.beginShape(QUADS);
    s.noStroke();
    for (int side = -1; side <= 1; side += 2) {
      for (int gx = 0; gx < 32; gx++) {
        for (int gz = 0; gz < 180; gz++) {
          float x = side * (487.0f + gx * 10.0f + hash01(gx + 600, gz + 5) * 8.0f);
          float z = -895.0f + gz * 10.0f + (hash01(gz + 700, gx + 9) - 0.5f) * 8.0f;
          boolean inCorridor = Math.abs(x) < 560.0f && Math.abs(z) > 582.0f;
          float keep = outerGrassFade(x, z);
          boolean kept = hash01(gx * 7 + side * 300 + 1000, gz * 3 + 1) < keep;
          if (windBand(x, z) == band && kept && !inCorridor) {
            addTuft(s, x, z, gx + 250 + side * 60, gz + 400);
          }
        }
      }
    }
    s.endShape();
    return s;
  }

  // 1 inside the room, falling smoothly to 0 about 300 units outside the
  // East/West edges (and toward the far North/South ends of that strip).
  private float outerGrassFade(float x, float z) {
    return (1.0f - smooth01(560.0f, 820.0f, Math.abs(x))) * (1.0f - smooth01(600.0f, 880.0f, Math.abs(z)));
  }

  // One tuft: 3 long thin blades leaning out in different directions,
  // combed a little toward the local wind direction.
  private void addTuft(PShape s, float x, float z, int gx, int gz) {
    // How much this spot belongs to the wild edge band (0..1, smooth): near the
    // room edge, but fading out toward the walls and the two gates.
    float edge = Math.max(smooth01(425.0f, 465.0f, Math.abs(x)), smooth01(525.0f, 565.0f, Math.abs(z)));
    float tallness = edge * smooth01(40.0f, 140.0f, screenDistance(x, z)) * smooth01(110.0f, 170.0f, Math.abs(x));
    // Short beside the stepping stones and in front of the walls (labels)
    float onPath = 1.0f - smooth01(20.0f, 50.0f, pathDistance(x, z));
    float nearWall = 1.0f - smooth01(20.0f, 90.0f, screenDistance(x, z));
    float shortness = Math.max(onPath, nearWall);
    float growth = valueNoise(x / 45.0f + 17.0f, z / 45.0f + 17.0f, 98);

    int rootC = groundPaint(x, z);
    float light = meadowLight(x, z);
    float patch = valueNoise(x / 30.0f + 23.0f, z / 30.0f + 23.0f, 100);
    int tipC = lerpColor(scaleColor(meadowColor(x, z), (1.12f + 0.08f * patch) * light), color(204, 198, 128),
                         0.12f + 0.25f * meadowDry(x, z));
    // Outside the room the grass takes on the color of the land it grows from
    float outside = Math.max(smooth01(500.0f, 700.0f, Math.abs(x)), smooth01(600.0f, 800.0f, Math.abs(z)));
    if (outside > 0.0f) {
      float r = (float) Math.sqrt(x * x + z * z);
      int landC = landColor(x, z, landHeight(x, z), r);
      rootC = lerpColor(rootC, landC, outside);
      tipC = lerpColor(tipC, scaleColor(landC, 1.12f), outside * 0.7f);
    }
    int midC = lerpColor(rootC, tipC, 0.45f);

    float combAngle = 0.8f + 1.2f * valueNoise(x / 200.0f + 19.0f, z / 200.0f + 19.0f, 99);
    // Stand on the ground: the meadow mounds inside the room, the land outside
    float baseY = groundY(x, z) - 0.7f - meadowBump(x, z);
    float outerFade = outerGrassFade(x, z);
    float tallest = 0.0f;

    for (int b = 0; b < 3; b++) {
      float h1 = hash01(gx * 13 + b, gz * 17 + 3);
      float h2 = hash01(gz * 11 + b * 5, gx * 19 + 7);
      float h3 = hash01(gx * 23 + b * 9, gz * 29 + 11);
      float normalHeight = (16.0f + 16.0f * h1) * (0.8f + 0.4f * growth);
      float shortHeight = 6.0f + 8.0f * h1;
      float height = lerp(normalHeight, shortHeight, shortness);
      height = lerp(height, 42.0f + 30.0f * h1, tallness) * (0.45f + 0.55f * outerFade);
      tallest = Math.max(tallest, height);
      float out = TWO_PI * h2 + 0.8f;
      float lean = height * (0.2f + 0.3f * h1);
      float leanX = (float) Math.cos(out) * lean * 0.7f + (float) Math.cos(combAngle) * lean * 0.3f;
      float leanZ = (float) Math.sin(out) * lean * 0.7f + (float) Math.sin(combAngle) * lean * 0.3f;
      float width = 1.1f + 0.8f * h2;
      float bx = x + (h1 - 0.5f) * 5.0f;
      float bz = z + (h3 - 0.5f) * 5.0f;
      addBlade(s, bx, bz, baseY, height, width, TWO_PI * h3, leanX, leanZ, rootC, midC, tipC);
    }

    // About 1 tuft in 20 carries a tiny white, yellow or pink wildflower
    // (not in the tall edge grass, not outside the room)
    float flowerPick = hash01(gx * 37 + 3, gz * 41 + 5);
    if (flowerPick < 0.05f && tallness < 0.5f && outside < 0.01f) {
      int petal;
      float kind = hash01(gx * 43, gz * 47);
      if (kind < 0.65f) {
        petal = color(250, 248, 238);
      } else if (kind < 0.95f) {
        petal = color(246, 222, 112);
      } else {
        petal = color(238, 188, 206);
      }
      addFlower(s, x, baseY - tallest * 0.8f, z, 1.5f, petal);
    }
  }

  // Wildflower: two small crossed diamonds (visible from every direction).
  private void addFlower(PShape s, float x, float y, float z, float r, int petal) {
    s.fill(petal);
    s.vertex(x, y - r, z);
    s.vertex(x + r, y, z);
    s.vertex(x, y + r, z);
    s.vertex(x - r, y, z);
    s.vertex(x, y - r, z);
    s.vertex(x, y, z + r);
    s.vertex(x, y + r, z);
    s.vertex(x, y, z - r);
  }

  // One blade = a long thin strip of 4 segments that bends more toward the
  // top (lean grows with t * t) and narrows toward the tip.
  private void addBlade(PShape s, float bx, float bz, float baseY, float height, float width, float faceAngle,
                        float leanX, float leanZ, int rootC, int midC, int tipC) {
    addBladeParts(s, bx, bz, baseY, height, width, faceAngle, leanX, leanZ, rootC, midC, tipC, 4);
  }

  // The same blade in `parts` pieces: 4 for the grass around the visitor,
  // 2 for the far hills (2026-12-15, agy review: the hill grass alone was
  // 1.46 million vertices; at that distance the bend of 4 pieces is not seen)
  private void addBladeParts(PShape s, float bx, float bz, float baseY, float height, float width, float faceAngle,
                             float leanX, float leanZ, int rootC, int midC, int tipC, int parts) {
    float px = (float) Math.cos(faceAngle) * width * 0.5f;
    float pz = (float) Math.sin(faceAngle) * width * 0.5f;
    for (int k = 0; k < parts; k++) {
      float t0 = (float) k / parts;
      float t1 = (float) (k + 1) / parts;
      float w0 = 1.0f - 0.75f * (float) Math.pow(t0, 1.5);
      float w1 = 1.0f - 0.75f * (float) Math.pow(t1, 1.5);
      float x0 = bx + leanX * t0 * t0;
      float z0 = bz + leanZ * t0 * t0;
      float x1 = bx + leanX * t1 * t1;
      float z1 = bz + leanZ * t1 * t1;
      float y0 = baseY - height * t0;
      float y1 = baseY - height * t1;
      s.fill(bladeColor(t0, rootC, midC, tipC));
      s.vertex(x0 - px * w0, y0, z0 - pz * w0);
      s.vertex(x0 + px * w0, y0, z0 + pz * w0);
      s.fill(bladeColor(t1, rootC, midC, tipC));
      s.vertex(x1 + px * w1, y1, z1 + pz * w1);
      s.vertex(x1 - px * w1, y1, z1 - pz * w1);
    }
  }

  // Smooth color along a blade: root -> middle -> light tip.
  private int bladeColor(float t, int rootC, int midC, int tipC) {
    if (t < 0.5f) {
      return lerpColor(rootC, midC, t / 0.5f);
    } else {
      return lerpColor(midC, tipC, (t - 0.5f) / 0.5f);
    }
  }

  // Wind: lean one band of grass sideways a little, more at the tips than at
  // the roots (a shear anchored at the ground). Band k swings an eighth of a
  // cycle after band k - 1, so the gust travels across the field.
  // The grass shape of wind band 0-3 (four separate fields, no array)
  private PShape grassBand(int band) {
    if (band == 0) {
      return this.grassBand0;
    } else if (band == 1) {
      return this.grassBand1;
    } else if (band == 2) {
      return this.grassBand2;
    } else {
      return this.grassBand3;
    }
  }

  // The meadow inside the room always; the grass beyond the East and West
  // edges only in our own room (or seen through a portal) with the open
  // landscape on
  private void drawAllGrass() {
    boolean outside = this.showDistantLandscape && (isMyRoom() || this.portalRenderMode);
    for (int band = 0; band < 4; band++) {
      drawGrassInWind(grassBand(band), band);
      if (outside) {
        drawGrassInWind(outerGrass(band), band);
      }
    }
  }

  private PShape outerGrass(int band) {
    if (band == 0) {
      return this.outerGrass0;
    } else if (band == 1) {
      return this.outerGrass1;
    } else if (band == 2) {
      return this.outerGrass2;
    } else {
      return this.outerGrass3;
    }
  }

  private void drawGrassInWind(PShape grass, int band) {
    float sway = 0.06f * (float) Math.sin(frameCount * 0.04 - band * QUARTER_PI);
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

  // ---- Time of day ----------------------------------------------------------
  // Pressing [L] cycles the GalleryLight presets (teacher code). We read the
  // current preset and slide the whole landscape toward its time of day:
  // CUSTOM (our own light) / WARM_MUSEUM = evening, NATURAL_DAYLIGHT = brighter,
  // DRAMATIC_CHIAROSCURO = sunset, SOFT_CONSERVATION = late dusk.
  private void updateTimeOfDay() {
    String preset = "CUSTOM";
    if (this.roomLight != null) {
      preset = this.roomLight.getPresetStyle();
    }
    // Our own light (CUSTOM) = Room 3's evening: a soft warm grade under the
    // dusk sky
    float target;
    if ("DRAMATIC_CHIAROSCURO".equals(preset)) {
      target = 1.0f;
    } else if ("SOFT_CONSERVATION".equals(preset)) {
      target = 0.8f;
    } else if ("NATURAL_DAYLIGHT".equals(preset)) {
      target = 0.15f;
    } else {
      target = 0.4f;
    }
    // Ease toward the target a little every frame (a ~2 second fade)
    this.sunsetAmount = this.sunsetAmount + (target - this.sunsetAmount) * 0.03f;
  }

  // Is this the room the visitor is standing in? (Not a neighbour drawn
  // beyond a doorway.) modelX/modelZ say where our (0, 0, 0) ends up after
  // the matrix the main sketch set: exactly (0, 0) for the visitor's room.
  private boolean isMyRoom() {
    return Math.abs(modelX(0, 0, 0)) < 1.0f && Math.abs(modelZ(0, 0, 0)) < 1.0f;
  }

  // Is our room the visitor's room, or a neighbour drawn beyond a doorway?
  // modelX/modelZ give (0, 0) for the visitor's room, z = -1208 for the
  // neighbour beyond its North doorway, z = +1208 beyond its South doorway.
  private boolean wantNorthHalf() {
    float offsetX = modelX(0, 0, 0);
    float offsetZ = modelZ(0, 0, 0);
    return Math.abs(offsetX) < 1.0f && offsetZ < 1.0f;
  }

  private boolean wantSouthHalf() {
    float offsetX = modelX(0, 0, 0);
    float offsetZ = modelZ(0, 0, 0);
    return Math.abs(offsetX) < 1.0f && offsetZ > -1.0f;
  }

  // The open landscape. With the shader files (useShader): comic shading and
  // sunset colors. Without them: painted parts and clouds unlit, rocks lit by
  // Processing's normal lights, no sunset colors, but nothing breaks.
  // Order matters: sky, sun, land and objects first; the soft cloud cards
  // last (they do not write depth, see drawCloudCards).
  private void drawScenery(GalleryEngine engine, boolean useShader) {
    boolean myRoom = isMyRoom() || this.portalRenderMode;
    boolean north = this.showDistantLandscape && wantNorthHalf();
    boolean south = this.showDistantLandscape && wantSouthHalf();
    if (useShader) {
      setShaderSun();
    }

    // Sky. In our own room: both halves. Seen as a neighbour from the South
    // (Room 1 looking North): only the North half, so the doorway does not
    // show black above our hills. Seen from the North (Room 3): no sky at
    // all, so we never paint over Room 3's own sky.
    boolean northSky = north && (myRoom || !south);
    boolean southSky = south && myRoom;
    if (useShader) {
      shader(this.toonShader);
      this.toonShader.set("uMode", 2);
    } else {
      noLights();
    }
    hint(DISABLE_DEPTH_MASK);   // pure background: anything later paints over it
    if (northSky) {
      shape(this.skyNorth);
    }
    if (southSky) {
      shape(this.skySouth);
    }
    hint(ENABLE_DEPTH_MASK);
    if (useShader) {
      resetShader();
    }

    // Sun, far mountains and clouds only in our own room; the land always
    noLights();
    if (north && myRoom) {
      drawSun();
    }
    if (myRoom) {
      drawMountainRanges(north, south, useShader);
    }
    drawMeadowGround(useShader);
    drawLand(north, south, useShader);

    // Grass: painted colors (with the shader: only the sunset tint applies)
    if (useShader) {
      this.roomLight.display(engine);
      shader(this.toonShader);
      this.toonShader.set("uMode", 0);
    } else {
      noLights();
    }
    drawAllGrass();

    // Meadow rocks: lit (with the shader: comic shading, no outline)
    if (useShader) {
      this.toonShader.set("uMode", 1);
      this.toonShader.set("uLitBias", 0.0f);
      this.toonShader.set("uUpWeight", 0.1f);
      this.toonShader.set("uInkWidth", 0.0f);
    } else {
      this.roomLight.display(engine);
    }
    shape(this.meadowProps);
    if (useShader) {
      resetShader();
    }

    if (myRoom) {
      drawCloudCards(north, south, useShader);
    }
    this.roomLight.display(engine);
  }

  // The toon shader's sun direction and light colors, sliding from day to
  // sunset with sunsetAmount
  private void setShaderSun() {
    float t = this.sunsetAmount;
    // toward the evening sun in the North (same direction as drawSun)
    float sx = 0.04f;
    float sy = lerp(-0.22f, -0.11f, t);
    float sz = -0.97f;
    float sLen = (float) Math.sqrt(sx * sx + sy * sy + sz * sz);
    this.toonShader.set("uSun", sx / sLen, sy / sLen, sz / sLen);
    this.toonShader.set("uSunset", t);
    // (light stays nearly neutral at sunset so the rocks stay gray, not orange)
    this.toonShader.set("uLightTint", lerp(1.12f, 1.02f, t), lerp(1.10f, 0.98f, t), lerp(1.0f, 0.94f, t));
    this.toonShader.set("uShadowTint", lerp(0.66f, 0.62f, t), lerp(0.70f, 0.62f, t), lerp(0.88f, 0.74f, t));
  }

  // A box of size w x h x d centred at (x, y, z). Same as pushMatrix /
  // translate / box / popMatrix, written once instead of 30 times.
  private void boxAt(float x, float y, float z, float w, float h, float d) {
    pushMatrix();
    translate(x, y, z);
    box(w, h, d);
    popMatrix();
  }

  // Flat stepping stone at (x, z), turned to follow the path.
  private void drawSteppingStone(float x, float z, float turn, int seed) {
    noStroke();
    fill(152, 148, 138);
    pushMatrix();
    translate(x, 128.2f, z);
    rotateY(turn + 0.25f * (hash01(seed, 7) - 0.5f));
    box(42 + 8 * hash01(seed, 9), 3, 32);
    popMatrix();
  }

  // A broken concrete pillar being swallowed by the meadow (man-made ruin + moss).
  private void drawRuinedStump(float x, float z, int seed) {
    float height = 40.0f + 70.0f * hash01(seed, 3);
    noStroke();
    fill(176, 172, 160);
    pushMatrix();
    translate(x, 130.0f - height * 0.5f, z);
    rotateY(0.3f * hash01(seed, 5));
    box(30, height, 30);
    popMatrix();

    fill(78, 112, 52);
    boxAt(x, 123.0f, z, 36, 14, 36);
  }

  // ---- Gallery walls and frames (art team sketch, 2026-12-09) ---------------

  // A plain white gallery wall with some thickness, standing on the meadow
  // from the ground (y = 130) up to y = -250 (the old ceiling height), with
  // a slightly darker base strip.
  // The sun light comes from high above, so it barely reaches upright walls;
  // a little self-glow (emissive) keeps them reading as white, not gray.
  private void drawWhiteWall(float centerX, float centerZ, float sizeX, float sizeZ) {
    noStroke();
    emissive(110, 108, 104);
    fill(238, 236, 230);
    boxAt(centerX, -60.0f, centerZ, sizeX, 380, sizeZ);
    emissive(70, 68, 64);
    fill(206, 202, 194);
    boxAt(centerX, 125.0f, centerZ, sizeX + 2, 10, sizeZ + 2);
    emissive(0, 0, 0);
  }

  // Turn angle for a work on a given wall: its front then faces into the room.
  private float wallTurn(Painting p) {
    String side = p.getWallSide();
    if (side.equals("WEST")) {
      return HALF_PI;
    } else if (side.equals("EAST")) {
      return -HALF_PI;
    } else if (side.equals("SOUTH")) {
      return PI;
    } else {
      return 0.0f;
    }
  }

  // The artwork image `offset` units in front of the wall, plus its label
  // centered at labelY. Uses the engine's own textured-quad method, so the
  // image gets the same room-light tint as every other painting.
  private void drawArtworkImage(GalleryEngine engine, Painting p, PImage plaque, float y,
                                float w, float h, float offset, float labelY) {
    float turn = wallTurn(p);
    float nx = (float) Math.sin(turn);
    float nz = (float) Math.cos(turn);
    engine.drawTexturedQuad(p.getCanvasImage(), p.getX() + nx * offset, y, p.getZ() + nz * offset, w, h, turn);
    engine.drawTexturedQuad(plaque, p.getX() + nx * 0.6f, labelY, p.getZ() + nz * 0.6f, 128, 30, turn);
  }

  // Frame 1 (reference: cat picture): the work on a sheet of handmade paper,
  // laced with thick twine to four crooked branches that cross at the
  // corners, where they are lashed with several turns of rope plus an X wrap.
  // Hangs from a twine loop on a nail.
  private void drawBranchFrame(GalleryEngine engine, Painting p, PImage plaque, float y, float w, float h) {
    if (p == null) {
      return;
    }
    float pad = 10.0f;
    float radius = 5.5f;
    float stickX = w * 0.5f + pad + 9.0f + radius;
    float stickY = h * 0.5f + pad + 9.0f + radius;
    float backZ = radius;
    float frontZ = radius * 3.0f;
    // Branch ends: uprights at the back, cross pieces in front (overhanging)
    float leftTop = -stickY - 18.0f;
    float leftBottom = stickY + 18.0f;
    float rightTop = -stickY - 15.0f;
    float rightBottom = stickY + 21.0f;
    float topLeft = -stickX - 20.0f;
    float topRight = stickX + 16.0f;
    float bottomLeft = -stickX - 14.0f;
    float bottomRight = stickX + 22.0f;

    pushMatrix();
    translate(p.getX(), y, p.getZ());
    rotateY(wallTurn(p));
    noStroke();

    // Handmade paper sheet behind the image
    emissive(90, 88, 80);
    fill(234, 228, 210);
    boxAt(0, 0, 0.4f, w + pad * 2.0f, h + pad * 2.0f, 0.8f);
    emissive(0, 0, 0);

    // Four crooked branches (seed 11-14 makes each one bend differently).
    // A little self-glow: the high sun barely lights their sides.
    emissive(52, 40, 28);
    drawBranch(-stickX, leftTop, -stickX, leftBottom, backZ, radius, 11, -1.0f, 0.0f);
    drawBranch(stickX, rightTop, stickX, rightBottom, backZ, radius, 12, 1.0f, 0.0f);
    drawBranch(topLeft, -stickY, topRight, -stickY, frontZ, radius, 13, 0.0f, -1.0f);
    drawBranch(bottomLeft, stickY, bottomRight, stickY, frontZ, radius, 14, 0.0f, 1.0f);

    // Rope lashing at each crossing (for-loop over the 4 corners)
    emissive(84, 74, 54);
    for (int corner = 0; corner < 4; corner++) {
      float cx = stickX;
      int upright = 12;
      float uTop = rightTop;
      float uBottom = rightBottom;
      if (corner % 2 == 0) {
        cx = -stickX;
        upright = 11;
        uTop = leftTop;
        uBottom = leftBottom;
      }
      float cy = stickY;
      int cross = 14;
      float cLeft = bottomLeft;
      float cRight = bottomRight;
      if (corner < 2) {
        cy = -stickY;
        cross = 13;
        cLeft = topLeft;
        cRight = topRight;
      }
      // Where the two (bent) branches really are at this corner
      float crossY = cy + branchBend(cross, (cx - cLeft) / (cRight - cLeft));
      float uprightX = cx - branchBend(upright, (cy - uTop) / (uBottom - uTop));
      drawLashing(uprightX, crossY, backZ, frontZ, radius, corner);
    }

    // Thick twine lacing from the paper's edge around the branches
    for (float t = -w * 0.5f - pad + 8.0f; t < w * 0.5f + pad - 4.0f; t += 16.0f) {
      float topY = -stickY + branchBend(13, (t + 4.0f - topLeft) / (topRight - topLeft));
      float bottomY = stickY + branchBend(14, (t + 4.0f - bottomLeft) / (bottomRight - bottomLeft));
      drawLace(t, -h * 0.5f - pad + 1.5f, t + 4.0f, topY, frontZ, radius, 0.0f, -1.0f);
      drawLace(t, h * 0.5f + pad - 1.5f, t + 4.0f, bottomY, frontZ, radius, 0.0f, 1.0f);
    }
    for (float t = -h * 0.5f - pad + 8.0f; t < h * 0.5f + pad - 4.0f; t += 16.0f) {
      float leftX = -stickX - branchBend(11, (t + 4.0f - leftTop) / (leftBottom - leftTop));
      float rightX = stickX - branchBend(12, (t + 4.0f - rightTop) / (rightBottom - rightTop));
      drawLace(-w * 0.5f - pad + 1.5f, t, leftX, t + 4.0f, backZ, radius, -1.0f, 0.0f);
      drawLace(w * 0.5f + pad - 1.5f, t, rightX, t + 4.0f, backZ, radius, 1.0f, 0.0f);
    }

    // Hanging twine up to a nail
    float nailY = -stickY - 46.0f;
    drawRope(-stickX + 6.0f, -stickY - radius, frontZ, 0, nailY, 1.5f, 1.1f);
    drawRope(stickX - 6.0f, -stickY - radius, frontZ, 0, nailY, 1.5f, 1.1f);
    noStroke();
    emissive(0, 0, 0);
    fill(90, 88, 84);
    boxAt(0, nailY, 2.0f, 3.5f, 3.5f, 4);
    popMatrix();

    drawArtworkImage(engine, p, plaque, y, w, h, 1.2f, y + stickY + radius + 24.0f);
  }

  // How far a branch bows sideways at position t (0 = start, 1 = end): one
  // gentle overall bend plus two smaller kinks, different for every seed.
  private float branchBend(int seed, float t) {
    float bow = (hash01(seed, 1) - 0.5f) * 9.0f * (float) Math.sin(PI * t);
    float kink = 1.8f * (float) Math.sin(TWO_PI * 1.6f * t + hash01(seed, 2) * 6.0f);
    float jitter = 0.9f * (float) Math.sin(TWO_PI * 4.3f * t + hash01(seed, 3) * 6.0f);
    return bow + kink + jitter;
  }

  // One crooked branch from (x1, y1) to (x2, y2), `z` in front of the wall.
  // Built from 12 short tubes that follow branchBend, get thinner toward the
  // tip, wobble in and out a little, change bark color, and swell at 2 knots.
  // Two short twig stubs point outward (outX, outY), and both ends show a
  // pale sawn cut.
  private void drawBranch(float x1, float y1, float x2, float y2, float z, float radius, int seed,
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
      float b0 = branchBend(seed, t0);
      float b1 = branchBend(seed, t1);
      float z0 = z + (hash01(seed + 30, k) - 0.5f) * 1.4f;
      float z1 = z + (hash01(seed + 30, k + 1) - 0.5f) * 1.4f;
      float r0 = radius * (1.12f - 0.25f * t0) * (0.9f + 0.2f * hash01(seed + 50, k));
      float r1 = radius * (1.12f - 0.25f * t1) * (0.9f + 0.2f * hash01(seed + 50, k + 1));
      // Bark: dark brown with lighter, grayer patches
      int bark = lerpColor(color(78, 54, 34), color(122, 96, 70), hash01(seed + 90, k));
      if (hash01(seed + 70, k) > 0.75f) {
        bark = lerpColor(bark, color(132, 124, 108), 0.5f);
      }
      fill(bark);
      drawTube(x1 + ux * len * t0 + px * b0, y1 + uy * len * t0 + py * b0, z0,
               x1 + ux * len * t1 + px * b1, y1 + uy * len * t1 + py * b1, z1, r0, r1, 7);
      // Knots: a small dark bump growing out of the bark at two joints
      if (k == 3 || k == 8) {
        float side = 1.0f;
        if (hash01(seed + 20, k) > 0.5f) {
          side = -1.0f;
        }
        float kx = x1 + ux * len * t1 + px * b1;
        float ky = y1 + uy * len * t1 + py * b1;
        fill(70, 50, 32);
        drawTube(kx, ky, z1 + r1 * 0.3f, kx + px * side * r1 * 1.05f, ky + py * side * r1 * 1.05f, z1 + r1 * 0.75f,
                 r1 * 0.55f, r1 * 0.25f, 6);
      }
    }

    // Two twig stubs pointing away from the picture
    for (int twig = 0; twig < 2; twig++) {
      float t = 0.28f + 0.42f * twig + 0.08f * hash01(seed, 40 + twig);
      float b = branchBend(seed, t);
      float sx = x1 + ux * len * t + px * b;
      float sy = y1 + uy * len * t + py * b;
      float lean = (hash01(seed, 50 + twig) - 0.5f) * 1.2f;
      float twigLen = 9.0f + 6.0f * hash01(seed, 60 + twig);
      float dx = outX * 0.8f + ux * lean;
      float dy = outY * 0.8f + uy * lean;
      float dLen = (float) Math.sqrt(dx * dx + dy * dy);
      fill(96, 70, 46);
      drawTube(sx, sy, z, sx + dx / dLen * twigLen, sy + dy / dLen * twigLen, z + 1.5f, radius * 0.38f, radius * 0.16f, 5);
    }

    // Pale sawn ends
    fill(196, 160, 112);
    float bStart = branchBend(seed, 0.0f);
    float bEnd = branchBend(seed, 1.0f);
    drawDisc(x1 + px * bStart, y1 + py * bStart, z, -ux, -uy, 0.0f, radius * 1.1f);
    drawDisc(x2 + px * bEnd, y2 + py * bEnd, z, ux, uy, 0.0f, radius * 0.86f);
  }

  // Rope lashing where an upright branch (at x = ux, behind) meets a cross
  // branch (at y = cy, in front): 5 turns around each branch next to the
  // crossing, an X wrap over the joint, and a loose tail on the lower corners.
  private void drawLashing(float ux, float cy, float backZ, float frontZ, float radius, int corner) {
    float turnR = radius * 1.15f + 1.0f;
    for (int turn = -2; turn <= 2; turn++) {
      float off = turn * 2.5f + 0.4f * (hash01(corner, turn + 10) - 0.5f);
      // Turns around the cross branch (axis along x), on both sides of the joint
      drawRopeRing(ux - radius - 5.0f + off * 0.6f, cy, frontZ, turnR, true);
      drawRopeRing(ux + radius + 5.0f + off * 0.6f, cy, frontZ, turnR, true);
      // Turns around the upright branch (axis along y)
      drawRopeRing(ux, cy - radius - 8.0f + off * 0.6f, backZ, turnR, false);
      drawRopeRing(ux, cy + radius + 8.0f + off * 0.6f, backZ, turnR, false);
    }
    // X wrap over the crossing
    float frontFace = frontZ + turnR;
    drawRope(ux - 9.0f, cy - 9.0f, frontFace - 1.0f, ux + 9.0f, cy + 9.0f, frontFace - 1.0f, 1.3f);
    drawRope(ux + 9.0f, cy - 9.0f, frontFace - 0.6f, ux - 9.0f, cy + 9.0f, frontFace - 0.6f, 1.3f);
    // Knot and loose tail
    fill(176, 150, 104);
    boxAt(ux + 2.0f, cy + 3.0f, frontFace, 4.5f, 4.0f, 3.0f);
    if (corner >= 2) {
      float side = 1.0f;
      if (corner % 2 == 0) {
        side = -1.0f;
      }
      drawRope(ux + 2.0f, cy + 4.0f, frontFace, ux + 2.0f + side * 4.0f, cy + 14.0f, frontFace - 1.5f, 1.1f);
      drawRope(ux + 2.0f + side * 4.0f, cy + 14.0f, frontFace - 1.5f, ux + side * 3.0f, cy + 22.0f, frontFace - 3.0f, 1.0f);
    }
  }

  // One stitch of lacing: from the paper's edge (px, py) up over the front of
  // the branch whose centre is at (bx, by, bz), then down its outer side
  // (outX, outY points away from the picture) toward the wall.
  private void drawLace(float px, float py, float bx, float by, float bz, float radius, float outX, float outY) {
    float wrapR = radius + 0.9f;
    float frontX = bx - outX * wrapR * 0.35f;
    float frontY = by - outY * wrapR * 0.35f;
    float topX = bx + outX * wrapR * 0.55f;
    float topY = by + outY * wrapR * 0.55f;
    drawRope(px, py, 1.2f, frontX, frontY, bz + wrapR * 0.92f, 0.85f);
    drawRope(frontX, frontY, bz + wrapR * 0.92f, topX, topY, bz + wrapR * 0.8f, 0.85f);
    drawRope(topX, topY, bz + wrapR * 0.8f, bx + outX * wrapR, by + outY * wrapR, bz - wrapR * 0.2f, 0.85f);
  }

  // One turn of rope around a branch: a ring of 10 short rope pieces, around
  // the x axis (alongX = true, for a cross branch) or the y axis (upright).
  private void drawRopeRing(float cx, float cy, float cz, float ringR, boolean alongX) {
    for (int k = 0; k < 10; k++) {
      float a0 = TWO_PI * k / 10.0f;
      float a1 = TWO_PI * (k + 1) / 10.0f;
      if (alongX) {
        drawRope(cx, cy + (float) Math.cos(a0) * ringR, cz + (float) Math.sin(a0) * ringR,
                 cx, cy + (float) Math.cos(a1) * ringR, cz + (float) Math.sin(a1) * ringR, 1.15f);
      } else {
        drawRope(cx + (float) Math.cos(a0) * ringR, cy, cz + (float) Math.sin(a0) * ringR,
                 cx + (float) Math.cos(a1) * ringR, cy, cz + (float) Math.sin(a1) * ringR, 1.15f);
      }
    }
  }

  // A piece of twisted rope: short tube pieces in alternating light/dark
  // twine colors, so it reads as twisted strands.
  private void drawRope(float x1, float y1, float z1, float x2, float y2, float z2, float r) {
    float len = (float) Math.sqrt((x2 - x1) * (x2 - x1) + (y2 - y1) * (y2 - y1) + (z2 - z1) * (z2 - z1));
    int pieces = Math.max(1, Math.round(len / 2.4f));
    noStroke();
    for (int k = 0; k < pieces; k++) {
      float t0 = (float) k / pieces;
      float t1 = (float) (k + 1) / pieces;
      if (k % 2 == 0) {
        fill(218, 194, 144);
      } else {
        fill(178, 150, 104);
      }
      drawTube(lerp(x1, x2, t0), lerp(y1, y2, t0), lerp(z1, z2, t0),
               lerp(x1, x2, t1), lerp(y1, y2, t1), lerp(z1, z2, t1), r, r, 5);
    }
  }

  // A tube (open cylinder) from point 1 (radius r1) to point 2 (radius r2)
  // with `sides` flat sides and smooth normals, in the current fill color.
  private void drawTube(float x1, float y1, float z1, float x2, float y2, float z2, float r1, float r2, int sides) {
    float ax = x2 - x1;
    float ay = y2 - y1;
    float az = z2 - z1;
    float len = (float) Math.sqrt(ax * ax + ay * ay + az * az);
    if (len < 0.001f) {
      return;
    }
    ax = ax / len;
    ay = ay / len;
    az = az / len;
    // Helper direction: wall normal (0,0,1), unless the axis points along it
    float hx = 0.0f;
    float hy = 0.0f;
    float hz = 1.0f;
    if (Math.abs(az) > 0.9f) {
      hy = 1.0f;
      hz = 0.0f;
    }
    // side = axis x helper, other = axis x side
    float sx = ay * hz - az * hy;
    float sy = az * hx - ax * hz;
    float sz = ax * hy - ay * hx;
    float sLen = (float) Math.sqrt(sx * sx + sy * sy + sz * sz);
    sx = sx / sLen;
    sy = sy / sLen;
    sz = sz / sLen;
    float ox = ay * sz - az * sy;
    float oy = az * sx - ax * sz;
    float oz = ax * sy - ay * sx;

    beginShape(QUADS);
    for (int k = 0; k < sides; k++) {
      float c0 = (float) Math.cos(TWO_PI * k / sides);
      float s0 = (float) Math.sin(TWO_PI * k / sides);
      float c1 = (float) Math.cos(TWO_PI * (k + 1) / sides);
      float s1 = (float) Math.sin(TWO_PI * (k + 1) / sides);
      float n0x = sx * c0 + ox * s0;
      float n0y = sy * c0 + oy * s0;
      float n0z = sz * c0 + oz * s0;
      float n1x = sx * c1 + ox * s1;
      float n1y = sy * c1 + oy * s1;
      float n1z = sz * c1 + oz * s1;
      normal(n0x, n0y, n0z);
      vertex(x1 + n0x * r1, y1 + n0y * r1, z1 + n0z * r1);
      vertex(x2 + n0x * r2, y2 + n0y * r2, z2 + n0z * r2);
      normal(n1x, n1y, n1z);
      vertex(x2 + n1x * r2, y2 + n1y * r2, z2 + n1z * r2);
      vertex(x1 + n1x * r1, y1 + n1y * r1, z1 + n1z * r1);
    }
    endShape();
  }

  // A flat round cap (sawn branch end) centred at (cx, cy, cz), facing the
  // direction (dx, dy, dz) in the wall plane.
  private void drawDisc(float cx, float cy, float cz, float dx, float dy, float dz, float r) {
    // In-plane side direction (perpendicular to the facing) and the wall normal
    float sx = -dy;
    float sy = dx;
    beginShape(TRIANGLES);
    normal(dx, dy, dz);
    for (int k = 0; k < 8; k++) {
      float c0 = (float) Math.cos(TWO_PI * k / 8);
      float s0 = (float) Math.sin(TWO_PI * k / 8);
      float c1 = (float) Math.cos(TWO_PI * (k + 1) / 8);
      float s1 = (float) Math.sin(TWO_PI * (k + 1) / 8);
      vertex(cx, cy, cz);
      vertex(cx + sx * c0 * r, cy + sy * c0 * r, cz + s0 * r);
      vertex(cx + sx * c1 * r, cy + sy * c1 * r, cz + s1 * r);
    }
    endShape();
    // Growth rings: a darker inner circle
    fill(160, 124, 82);
    beginShape(TRIANGLES);
    normal(dx, dy, dz);
    for (int k = 0; k < 8; k++) {
      float c0 = (float) Math.cos(TWO_PI * k / 8);
      float s0 = (float) Math.sin(TWO_PI * k / 8);
      float c1 = (float) Math.cos(TWO_PI * (k + 1) / 8);
      float s1 = (float) Math.sin(TWO_PI * (k + 1) / 8);
      vertex(cx + dx * 0.05f, cy + dy * 0.05f, cz);
      vertex(cx + dx * 0.05f + sx * c0 * r * 0.45f, cy + dy * 0.05f + sy * c0 * r * 0.45f, cz + s0 * r * 0.45f);
      vertex(cx + dx * 0.05f + sx * c1 * r * 0.45f, cy + dy * 0.05f + sy * c1 * r * 0.45f, cz + s1 * r * 0.45f);
    }
    endShape();
  }

  // Frame 2 (reference: museum painting): a wide white mat standing out from
  // the wall around a slightly recessed image, a thin dark gap around the
  // image, and a narrow metal frame on the outside.
  private void drawMuseumFrame(GalleryEngine engine, Painting p, PImage plaque, float y, float w, float h) {
    if (p == null) {
      return;
    }
    float gap = 3.0f;
    float mat = 24.0f;
    float metal = 6.0f;
    float innerW = w + gap * 2.0f;
    float innerH = h + gap * 2.0f;
    float matW = innerW + mat * 2.0f;
    float matH = innerH + mat * 2.0f;

    pushMatrix();
    translate(p.getX(), y, p.getZ());
    rotateY(wallTurn(p));
    noStroke();

    // Dark gap board behind the image
    fill(62, 60, 56);
    boxAt(0, 0, 0.3f, innerW, innerH, 0.6f);

    // White mat: 4 raised strips around the image (6 units deep).
    // Some self-glow, like the walls, so it reads white under the high sun.
    emissive(100, 98, 94);
    fill(238, 233, 222);
    drawFrameBorder(innerW, innerH, mat, 6.0f);

    // Metal outer frame (9 units deep, so it stands out past the mat)
    emissive(30, 31, 31);
    fill(110, 114, 112);
    drawFrameBorder(matW, matH, metal, 9.0f);
    emissive(0, 0, 0);
    popMatrix();

    drawArtworkImage(engine, p, plaque, y, w, h, 1.0f, y + matH * 0.5f + metal + 26.0f);
  }

  // Four boxes forming a border of `band` width around a holeW x holeH hole,
  // `depth` units out from the wall (in the frame's own coordinates).
  private void drawFrameBorder(float holeW, float holeH, float band, float depth) {
    float outerW = holeW + band * 2.0f;
    boxAt(0, -(holeH + band) * 0.5f, depth * 0.5f, outerW, band, depth);
    boxAt(0, (holeH + band) * 0.5f, depth * 0.5f, outerW, band, depth);
    boxAt(-(holeW + band) * 0.5f, 0, depth * 0.5f, band, holeH, depth);
    boxAt((holeW + band) * 0.5f, 0, depth * 0.5f, band, holeH, depth);
  }

  // Frame 3 (reference: blue exhibition): the work floats between two clear
  // acrylic plates with blue-tinted edges, held off the wall by 4 metal
  // standoffs, casting a soft shadow on the wall. Transparent parts are drawn
  // after the image so the image shows through them.
  private void drawAcrylicFrame(GalleryEngine engine, Painting p, PImage plaque, float y, float w, float h) {
    if (p == null) {
      return;
    }
    float margin = 14.0f;
    float plateW = w + margin * 2.0f;
    float plateH = h + margin * 2.0f;
    float turn = wallTurn(p);

    pushMatrix();
    translate(p.getX(), y, p.getZ());
    rotateY(turn);
    noStroke();

    // Soft shadow on the wall, a little below and to the right
    fill(60, 62, 66, 55);
    boxAt(5.0f, 7.0f, 0.3f, plateW, plateH, 0.2f);

    // 4 metal standoffs (for-loop over the corners)
    fill(206, 208, 212);
    for (int corner = 0; corner < 4; corner++) {
      float cx = plateW * 0.5f - 9.0f;
      if (corner % 2 == 0) {
        cx = -cx;
      }
      float cy = plateH * 0.5f - 9.0f;
      if (corner < 2) {
        cy = -cy;
      }
      boxAt(cx, cy, 4.2f, 5, 5, 8.4f);
      boxAt(cx, cy, 8.0f, 7.5f, 7.5f, 1.2f);
    }

    // Back plate (clear)
    fill(205, 228, 240, 28);
    boxAt(0, 0, 4.6f, plateW, plateH, 1.2f);
    popMatrix();

    drawArtworkImage(engine, p, plaque, y, w, h, 5.6f, y + plateH * 0.5f + 30.0f);

    pushMatrix();
    translate(p.getX(), y, p.getZ());
    rotateY(turn);
    noStroke();
    // Front plate (clear) and its blue edges
    fill(215, 235, 246, 32);
    boxAt(0, 0, 6.6f, plateW, plateH, 1.6f);
    fill(110, 165, 212, 200);
    float edgeZ = 5.7f;
    float edgeDepth = 3.4f;
    boxAt(0, -plateH * 0.5f, edgeZ, plateW, 1.6f, edgeDepth);
    boxAt(0, plateH * 0.5f, edgeZ, plateW, 1.6f, edgeDepth);
    boxAt(-plateW * 0.5f, 0, edgeZ, 1.6f, plateH, edgeDepth);
    boxAt(plateW * 0.5f, 0, edgeZ, 1.6f, plateH, edgeDepth);
    popMatrix();
  }

  // ---- cy's sculpture on a water stone (cy's sketch, 2026-12-10) ---------

  // cy's sculpture stands on a rough dark stone whose flat top holds still
  // water with rain-drop ripples (reference photos), with grass at its foot.
  // The Room draws it itself, like the paintings, so the engine's block
  // pedestal and gold plate are not used. If the model file is missing,
  // the engine's default statue and pedestal are drawn instead.
  // A clear acrylic wall label (reference: museum photo from cy): the text
  // sits on a clear plate held off the wall by 4 metal standoffs.
  // `along` = how far to the visitor's right of the painting's centre.
  private void drawWallIntro(GalleryEngine engine, PImage label, Painting p, float along, float y) {
    if (p == null || label == null) {
      return;
    }
    float turn = wallTurn(p);
    // to the visitor's right along the wall, and out of the wall
    float rightX = (float) Math.cos(turn);
    float rightZ = -(float) Math.sin(turn);
    float outX = (float) Math.sin(turn);
    float outZ = (float) Math.cos(turn);
    float x = p.getX() + rightX * along;
    float z = p.getZ() + rightZ * along;

    pushMatrix();
    translate(x, y, z);
    rotateY(turn);
    noStroke();
    // height from the image's shape (qxy's longer texts get a taller plate)
    float h = INTRO_W * label.height / label.width;
    drawStandoffs(INTRO_W, h, 0.0f);
    popMatrix();

    engine.drawTexturedQuad(label, x + outX * 3.4f, y, z + outZ * 3.4f, INTRO_W, h, turn);

    pushMatrix();
    translate(x, y, z);
    rotateY(turn);
    noStroke();
    drawAcrylicPlate(INTRO_W, h, 4.0f);
    popMatrix();
  }

  // 4 metal standoffs at the corners (for loop), from `backZ` out to the plate
  private void drawStandoffs(float w, float h, float backZ) {
    fill(196, 198, 202);
    for (int corner = 0; corner < 4; corner++) {
      float cx = w * 0.5f - 5.0f;
      if (corner % 2 == 0) {
        cx = -cx;
      }
      float cy = h * 0.5f - 5.0f;
      if (corner < 2) {
        cy = -cy;
      }
      boxAt(cx, cy, backZ + 2.0f, 2.4f, 2.4f, 4.0f);
    }
  }

  // The clear plate (drawn after the text so the text shows through), its
  // pale edges and the 4 round screw caps on its front
  private void drawAcrylicPlate(float w, float h, float z) {
    // self-lit like the white walls, so the clear plate does not turn gray
    emissive(110, 112, 110);
    fill(240, 246, 244, 10);
    boxAt(0, 0, z, w, h, 1.0f);
    fill(214, 228, 224, 150);
    boxAt(0, -h * 0.5f, z, w, 0.8f, 1.2f);
    boxAt(0, h * 0.5f, z, w, 0.8f, 1.2f);
    boxAt(-w * 0.5f, 0, z, 0.8f, h, 1.2f);
    boxAt(w * 0.5f, 0, z, 0.8f, h, 1.2f);
    fill(170, 172, 176);
    for (int corner = 0; corner < 4; corner++) {
      float cx = w * 0.5f - 5.0f;
      if (corner % 2 == 0) {
        cx = -cx;
      }
      float cy = h * 0.5f - 5.0f;
      if (corner < 2) {
        cy = -cy;
      }
      boxAt(cx, cy, z + 0.8f, 3.2f, 3.2f, 0.8f);
    }
    emissive(0, 0, 0);
  }

  // cy's sculpture stands in the open, so its label is on a low slanted
  // stand South of it (facing visitors coming in), below eye level so it
  // does not hide the sculpture, and outside the [V] orbit (radius 175).
  private void drawIntroStand(GalleryEngine engine, PImage label, float standX) {
    if (label == null) {
      return;
    }
    float w = 150.0f;                   // bilingual: English left, Chinese right
    float h = w * label.height / label.width;
    float topY = 58.0f;                 // centre of the slanted plate
    pushMatrix();
    translate(standX, 0.0f, STAND_Z);
    noStroke();
    fill(70, 72, 74);
    boxAt(0, 128.0f, 0, 120, 4, 36);    // base plate on the grass
    // the 2 legs stop just under the plate, so they never poke through it
    float legTop = topY + 10.0f;
    boxAt(-56.0f, (legTop + 128.0f) * 0.5f, 0, 4, 128.0f - legTop, 4);
    boxAt(56.0f, (legTop + 128.0f) * 0.5f, 0, 4, 128.0f - legTop, 4);
    translate(0, topY, 0);
    rotateX(radians(58.0f));            // top edge leans away from the reader
    emissive(90, 88, 84);
    fill(236, 234, 228);
    boxAt(0, 0, -2.0f, w + 6.0f, h + 6.0f, 3.0f);   // white backing board
    emissive(0, 0, 0);
    drawStandoffs(w, h, -0.5f);
    engine.drawTexturedQuad(label, 0, 0, 2.2f, w, h, 0.0f);
    noStroke();
    drawAcrylicPlate(w, h, 2.8f);
    popMatrix();
    // drawTexturedQuad switched the lights on again inside the tilted
    // matrix, so they point the wrong way: set them again in room space
    // (otherwise cy's stone and sculpture, drawn next, are lit crooked)
    this.roomLight.display(engine);
  }

  private void drawCyStatue(GalleryEngine engine) {
    Statue cy = this.westFloorStatue;
    if (cy == null) {
      return;
    }
    PShape model = cy.getObjModel();
    if (model == null) {
      cy.display(engine);
      return;
    }
    float time = millis() / 1000.0f;

    pushMatrix();
    translate(cy.getX(), 0, cy.getZ());
    rotateY(this.cyTurn);
    noStroke();
    shape(this.cyStone);
    drawStoneDrops();

    // The sculpture, 22% larger than the engine's standard 115-unit size
    // ("make it a bit bigger"); still at 139 units wide its ends stay inside
    // the pedestal collision circle (radius 72). Its base sits 3 units under
    // the water, so the forms rise out of it.
    float grow = 1.22f;
    float sc = cy.getModelScale() * grow;
    float spin = radians((time * cy.getRotatingSpeed()) % 360.0f);
    pushMatrix();
    translate(0, this.cyStoneTop + 3.0f - cy.getModelHalfHeight() * grow, 0);
    rotateY(spin);
    scale(sc, -sc, sc);
    translate(-cy.getModelCenterX(), -cy.getModelCenterY(), -cy.getModelCenterZ());
    // The scan texture is dark blue; a soft glow keeps it readable under the high sun
    fill(255);
    emissive(42, 48, 56);
    shape(model);
    emissive(0, 0, 0);
    popMatrix();

    // One small slanted label on a dark metal stake, on the sculpture's front
    // (West side, toward work II); the East side toward the ring path is left
    // clear (art team, 2026-12-10)
    pushMatrix();
    translate(0, 0, 56.0f);
    fill(52, 50, 48);
    boxAt(0, 121.0f, 0, 4, 18, 4);
    translate(0, 108.0f, 0);
    rotateX(0.6f);
    fill(46, 44, 42);
    box(54, 18, 2);
    engine.drawTexturedQuad(cy.getPlaqueImage(), 0, 0, 1.2f, 48, 13, 0);
    popMatrix();
    // The water is unlit, so it goes last; the lights are switched back on
    // only after leaving the stone's turned frame (lights placed inside a
    // turned frame would be turned too)
    drawStoneWater(time);
    popMatrix();
    this.roomLight.display(engine);

    // Grass at the foot of the stone (world coordinates)
    if (this.shaderReady) {
      shader(this.toonShader);
      this.toonShader.set("uMode", 0);
      shape(this.cyStoneGrass);
      resetShader();
    } else {
      noLights();
      shape(this.cyStoneGrass);
      this.roomLight.display(engine);
    }
  }

  // Outline of the stone seen from above (1 = average): a lumpy oval.
  private float stoneOutline(float angle) {
    return 1.0f + 0.07f * (float) Math.sin(3.0f * angle + 1.3f)
                + 0.04f * (float) Math.sin(5.0f * angle + 0.4f)
                + 0.02f * (float) Math.sin(7.0f * angle + 2.1f);
  }

  // Width from the foot (t = 0) to the top (t = 1): wider at the top
  // ("upper wide, lower narrow" in cy's sketch).
  private float stoneTaper(float t) {
    return 0.62f + 0.38f * (float) Math.pow(t, 0.8);
  }

  // Corner (level j, step k) of the stone. The top ring is smooth so the
  // water meets it cleanly; the other rings are chiselled (hash) and each
  // level is pushed a little sideways, so the body is lumpy, not a barrel.
  private float stoneRadius(int j, int k, int levels, int segs) {
    float chisel = 0.0f;
    if (j < levels) {
      chisel = 0.08f * (hash01(j * 37 + (k % segs), 311) - 0.5f);
    }
    return stoneOutline(stoneAngle(j, k, levels, segs)) * stoneTaper((float) j / levels) * (1.0f + chisel);
  }

  private float stoneAngle(int j, int k, int levels, int segs) {
    float angle = TWO_PI * k / segs;
    if (j > 0 && j < levels) {
      angle = angle + 0.09f * (hash01(j * 53 + (k % segs), 313) - 0.5f);
    }
    return angle;
  }

  private float stoneShift(int j, int levels) {
    return 4.0f * (float) Math.sin(j * 1.9f + 0.5f) * (1.0f - (float) j / levels);
  }

  private float stoneX(int j, int k, int levels, int segs) {
    return stoneRadius(j, k, levels, segs) * 58.0f * (float) Math.cos(stoneAngle(j, k, levels, segs))
         + stoneShift(j, levels);
  }

  private float stoneZ(int j, int k, int levels, int segs) {
    return stoneRadius(j, k, levels, segs) * 46.0f * (float) Math.sin(stoneAngle(j, k, levels, segs))
         + stoneShift(j + 3, levels + 3) * 0.7f;
  }

  // Rough granite skin for the stone's sides, painted once (768 x 192 px,
  // wraps once around the stone). A bumpy "height" made of noise at three
  // sizes plus vertical chisel marks is lit from the upper left, so the
  // surface looks rough; light and dark mineral specks and a little lichen
  // on top of that.
  private PImage paintStoneTexture() {
    int w = 768;
    int h = 192;
    PImage img = createImage(w, h, RGB);
    for (int py = 0; py < h; py++) {
      for (int px = 0; px < w; px++) {
        float relief = stoneRelief(px, py, w);
        float slopeU = stoneRelief(px + 1, py, w) - stoneRelief(px - 1, py, w);
        float slopeV = stoneRelief(px, py + 1, w) - stoneRelief(px, py - 1, w);
        float light = 0.78f + 0.5f * relief - 2.6f * slopeU - 2.0f * slopeV;
        float patch = stoneSeamless(px, py, w, 40.0f, 30.0f, 335);
        float g = (54.0f + 26.0f * patch) * constrain(light, 0.45f, 1.35f);
        int c = color(g, g + 2, g + 5);
        float lichen = smooth01(0.7f, 0.9f, stoneSeamless(px, py, w, 22.0f, 16.0f, 336));
        c = lerpColor(c, color(g * 1.05f + 6, g * 1.15f + 10, g * 0.9f), lichen * 0.6f);
        float speck = hash01(px * 7 + 3, py * 13 + 5);
        if (speck > 0.985f) {
          c = lerpColor(c, color(168, 168, 162), 0.6f);
        } else if (speck < 0.02f) {
          c = lerpColor(c, color(18, 18, 20), 0.6f);
        }
        img.set(px, py, c);
      }
    }
    return img;
  }

  // Bumpy height (0..1) of the stone skin at texture pixel (px, py).
  private float stoneRelief(int px, int py, int w) {
    return 0.45f * stoneSeamless(px, py, w, 26.0f, 20.0f, 337)
         + 0.25f * stoneSeamless(px, py, w, 9.0f, 7.0f, 338)
         + 0.15f * stoneSeamless(px, py, w, 3.0f, 2.6f, 339)
         + 0.15f * stoneSeamless(px, py, w, 4.0f, 34.0f, 340);
  }

  // Value noise that joins up where the texture wraps around (px = 0 and
  // px = w): blend the noise at px with the noise one full turn earlier.
  private float stoneSeamless(int px, int py, int w, float sizeU, float sizeV, int seed) {
    float t = (float) px / w;
    float here = valueNoise(px / sizeU, py / sizeV, seed);
    float turn = valueNoise((px - w) / sizeU, py / sizeV, seed);
    return lerp(here, turn, t);
  }

  // One corner of the stone with its smooth normal: (up the stone) x (around
  // the stone), measured between the neighbouring corners, turned outward.
  private void addStoneVertex(PShape s, int j, int k, int levels, int segs) {
    int below = Math.max(j - 1, 0);
    int above = Math.min(j + 1, levels);
    float ax = stoneX(above, k, levels, segs) - stoneX(below, k, levels, segs);
    float ay = stoneY(above, k, levels, segs) - stoneY(below, k, levels, segs);
    float az = stoneZ(above, k, levels, segs) - stoneZ(below, k, levels, segs);
    float bx = stoneX(j, k + 1, levels, segs) - stoneX(j, k + segs - 1, levels, segs);
    float by = stoneY(j, k + 1, levels, segs) - stoneY(j, k + segs - 1, levels, segs);
    float bz = stoneZ(j, k + 1, levels, segs) - stoneZ(j, k + segs - 1, levels, segs);
    float nx = ay * bz - az * by;
    float ny = az * bx - ax * bz;
    float nz = ax * by - ay * bx;
    float x = stoneX(j, k, levels, segs);
    float y = stoneY(j, k, levels, segs);
    float z = stoneZ(j, k, levels, segs);
    if (nx * x + nz * z < 0.0f) {
      nx = -nx;
      ny = -ny;
      nz = -nz;
    }
    float len = (float) Math.sqrt(nx * nx + ny * ny + nz * nz);
    if (len > 0.0f) {
      s.normal(nx / len, ny / len, nz / len);
    }
    // texture: once around the stone (u) and from top (v = 0) to foot (v = 1);
    // the tint only darkens the damp foot a little
    float damp = 0.8f + 0.2f * smooth01(133.0f, this.cyStoneTop, y);
    s.tint(color(255 * damp, 255 * damp, 255 * damp));
    s.vertex(x, y, z, (float) k / segs, 1.0f - (float) j / levels);
  }

  // From y = 133 (just under the ground) up to the top rim, with uneven steps.
  private float stoneY(int j, int k, int levels, int segs) {
    float y = 133.0f - (133.0f - this.cyStoneTop) * j / levels;
    if (j > 0 && j < levels) {
      y = y + 2.5f * (hash01(j * 41 + (k % segs), 312) - 0.5f);
    }
    return y;
  }

  // The stone body: 9 rings of 28 faces in dark granite, smooth-shaded
  // (each corner gets the average direction of the faces around it, so the
  // facets don't show as a mosaic). Built once.
  private PShape buildCyStone() {
    int levels = 9;
    int segs = 28;
    PShape s = createShape();
    s.beginShape(QUADS);
    s.textureMode(NORMAL);
    s.texture(paintStoneTexture());
    s.noStroke();
    s.emissive(color(38, 39, 40));
    for (int j = 0; j < levels; j++) {
      for (int k = 0; k < segs; k++) {
        addStoneVertex(s, j, k, levels, segs);
        addStoneVertex(s, j + 1, k, levels, segs);
        addStoneVertex(s, j + 1, k + 1, levels, segs);
        addStoneVertex(s, j, k + 1, levels, segs);
      }
    }
    // Stone lid: closes the top so there is no gap between the rim and the
    // water (the water is a little smaller than the rim). Its outer edge uses
    // the rim's own corners, and it dips 1.5 units toward the middle, just
    // under the water surface, so the water still covers it.
    s.normal(0, -1, 0);
    s.tint(color(255));
    for (int k = 0; k < segs; k++) {
      addStoneLidVertex(s, k, 1.0f, levels, segs);
      addStoneLidVertex(s, k, 0.0f, levels, segs);
      addStoneLidVertex(s, k + 1, 0.0f, levels, segs);
      addStoneLidVertex(s, k + 1, 1.0f, levels, segs);
    }
    s.endShape();
    return s;
  }

  // A corner of the lid: `out` = 1 on the rim, 0 in the middle
  private void addStoneLidVertex(PShape s, int k, float out, int levels, int segs) {
    float x = stoneX(levels, k, levels, segs) * out;
    float z = stoneZ(levels, k, levels, segs) * out;
    float y = this.cyStoneTop + 1.5f * (1.0f - out);
    s.vertex(x, y, z, (float) k / segs, 0.02f);
  }

  // A ring of taller tufts leaning out from the stone's foot.
  private PShape buildCyStoneGrass() {
    PShape s = createShape();
    s.beginShape(QUADS);
    s.noStroke();
    for (int i = 0; i < 46; i++) {
      float a = TWO_PI * i / 46 + 0.1f * hash01(i, 301);
      float foot = stoneOutline(a) * stoneTaper(0.0f) * (1.0f + 0.12f * hash01(i, 302));
      // around the stone in its own (unturned) frame, then turned like the stone
      float lx = foot * 58.0f * (float) Math.cos(a);
      float lz = foot * 46.0f * (float) Math.sin(a);
      float x = -STATUE_X + lx * (float) Math.cos(this.cyTurn) + lz * (float) Math.sin(this.cyTurn);
      float z = -lx * (float) Math.sin(this.cyTurn) + lz * (float) Math.cos(this.cyTurn);
      int rootC = groundPaint(x, z);
      int tipC = lerpColor(scaleColor(meadowColor(x, z), 1.05f), color(190, 180, 114), 0.1f + 0.2f * hash01(i, 305));
      int midC = lerpColor(rootC, tipC, 0.45f);
      float baseY = groundY(x, z) - 0.7f - meadowBump(x, z);
      for (int b = 0; b < 3; b++) {
        float height = 12.0f + 12.0f * hash01(i * 3 + b, 303);
        float out = a + (hash01(i * 3 + b, 304) - 0.5f) * 1.2f;
        float lean = height * 0.35f;
        float leanX = (float) Math.cos(out) * lean;
        float leanZ = (float) Math.sin(out) * lean;
        float width = 1.2f + 0.8f * hash01(i * 3 + b, 306);
        addBlade(s, x + (float) Math.cos(out) * 1.5f, z + (float) Math.sin(out) * 1.5f, baseY, height, width,
                 (float) Math.atan2(leanZ, leanX) + HALF_PI, leanX, leanZ, rootC, midC, tipC);
      }
    }
    s.endShape();
    return s;
  }

  // Height of the water surface (units up) at (x, z): three rain drops that
  // fall again and again, each sending a ring out from its spot, plus gentle
  // rings that keep spreading from the same spots.
  private float waterRipple(float x, float z, float time) {
    float sum = 0.0f;
    for (int d = 0; d < 3; d++) {
      float cx;
      float cz;
      float period;
      if (d == 0) {
        cx = -24.0f;
        cz = -10.0f;
        period = 3.4f;
      } else if (d == 1) {
        cx = 18.0f;
        cz = 14.0f;
        period = 4.1f;
      } else {
        cx = 34.0f;
        cz = -18.0f;
        period = 2.9f;
      }
      float distance = dist(x, z, cx, cz);
      float age = (time + d * 1.3f) % period;
      float band = distance - 10.0f * age;
      float fade = 1.0f - age / period;
      sum += fade * (float) Math.exp(-band * band / 80.0f) * (float) Math.cos(band * 0.9f);
      sum += 0.5f * (float) Math.cos(distance * 0.75f - time * 2.0f) * (float) Math.exp(-distance / 24.0f);
    }
    return sum;
  }

  // The water on top of the stone: a round mesh (16 rings x 44 steps) that
  // moves with the ripples. Colors are worked out here (unlit): dark water
  // that reflects the sky on one side, bright glints on ripple slopes that
  // face the light, dark troughs on the other side.
  private void drawStoneWater(float time) {
    noLights();
    noStroke();
    beginShape(QUADS);
    for (int j = 0; j < 16; j++) {
      for (int k = 0; k < 44; k++) {
        addWaterVertex(j, k, time);
        addWaterVertex(j + 1, k, time);
        addWaterVertex(j + 1, k + 1, time);
        addWaterVertex(j, k + 1, time);
      }
    }
    endShape();
  }

  // A few drops resting on the water (lit, drawn before the unlit water)
  private void drawStoneDrops() {
    fill(22, 28, 36);
    sphereDetail(8);
    for (int d = 0; d < 3; d++) {
      pushMatrix();
      translate(-34.0f + 30.0f * d, this.cyStoneTop - 0.8f, 20.0f - 16.0f * d);
      scale(1.0f, 0.45f, 1.0f);
      sphere(2.4f + 0.8f * d);
      popMatrix();
    }
  }

  private void addWaterVertex(int j, int k, float time) {
    float angle = TWO_PI * k / 44;
    float edge = 0.985f * stoneOutline(angle) * stoneTaper(1.0f) * j / 16.0f;
    float x = edge * 58.0f * (float) Math.cos(angle);
    float z = edge * 46.0f * (float) Math.sin(angle);
    float h = waterRipple(x, z, time);
    float slopeX = (waterRipple(x + 1.0f, z, time) - waterRipple(x - 1.0f, z, time)) * 0.5f;
    float slopeZ = (waterRipple(x, z + 1.0f, time) - waterRipple(x, z - 1.0f, time)) * 0.5f;
    // > 0 where the ripple slope faces the light (from the South-West)
    float facing = slopeX * 0.5f - slopeZ * 0.85f;

    float skySide = smooth01(-0.6f, 0.9f, (x / 58.0f) * 0.7f + (z / 46.0f) * 0.5f);
    int c = lerpColor(color(16, 20, 28), color(86, 104, 124), skySide);
    if (facing > 0.0f) {
      c = lerpColor(c, color(222, 232, 240), constrain(facing * 2.2f, 0.0f, 1.0f));
    } else {
      c = lerpColor(c, color(6, 8, 10), constrain(-facing * 1.2f, 0.0f, 1.0f));
    }
    fill(c);
    vertex(x, this.cyStoneTop - 0.3f - h * 0.5f, z);
  }

  // ---- Weathered exit door (art team reference, 2026-12-10) ---------------

  // Transparent overlay for the door: mostly clear (clean white paint), with
  // a few small chips where the paint came off (pale wood, thin darker rim),
  // mostly along the edges and the bottom, plus some fine light scratches.
  // Painted once, 3 pixels per door unit (336 x 696) so edges stay crisp.
  private PImage paintDoorWear() {
    int w = 336;
    int h = 696;
    PImage img = createImage(w, h, ARGB);
    for (int py = 0; py < h; py++) {
      for (int px = 0; px < w; px++) {
        float u = px / 3.0f;
        float v = py / 3.0f;
        float chip = valueNoise(u / 3.0f + 3.0f, v / 3.5f + 5.0f, 201) * 0.7f
                   + valueNoise(u / 1.2f + 1.0f, v / 1.4f + 2.0f, 202) * 0.3f;
        // chips only near the edges and the bottom, where hands and feet hit
        float wear = Math.max(smooth01(44.0f, 55.0f, Math.abs(u - 56.0f)), smooth01(200.0f, 232.0f, v));
        float p = chip * (0.55f + 0.45f * wear);
        int c;
        if (p > 0.80f) {
          c = color(206, 176, 128, 255);
        } else if (p > 0.78f) {
          c = color(150, 128, 98, 200);
        } else {
          c = color(150, 128, 98, 0);
        }
        img.set(px, py, c);
      }
    }

    // Fine scratches: 28 short, thin, slightly slanted light-gray lines
    for (int n = 0; n < 28; n++) {
      float x0 = 6.0f + 324.0f * hash01(n, 211);
      float y0 = 10.0f + 676.0f * hash01(n, 212);
      float len = 12.0f + 40.0f * hash01(n, 213);
      float angle = -0.6f + 1.2f * hash01(n, 214);
      for (int t = 0; t < (int) len; t++) {
        int sx = (int) (x0 + t * (float) Math.cos(angle));
        int sy = (int) (y0 + t * (float) Math.sin(angle));
        if (sx >= 0 && sx < w && sy >= 0 && sy < h) {
          img.set(sx, sy, color(176, 170, 158, 110));
        }
      }
    }
    return img;
  }

  // One flat piece of the wear overlay (part of the texture from u0..u1, v0..v1).
  private void drawWearQuad(float cx, float cy, float z, float w, float h, float u0, float u1, float v0, float v1) {
    beginShape(QUADS);
    texture(this.doorWear);
    normal(0, 0, 1);
    vertex(cx - w * 0.5f, cy - h * 0.5f, z, u0, v0);
    vertex(cx + w * 0.5f, cy - h * 0.5f, z, u1, v0);
    vertex(cx + w * 0.5f, cy + h * 0.5f, z, u1, v1);
    vertex(cx - w * 0.5f, cy + h * 0.5f, z, u0, v1);
    endShape();
  }

  // Ivy on the door frame: a vine along the top that hangs down the right
  // post, a short one hanging from the middle of the top, and one climbing
  // the left post from the ground. Leaves on the front (room side). Built once.
  private PShape buildDoorIvy() {
    PShape s = createShape();
    s.beginShape(QUADS);
    s.noStroke();
    float front = DOOR_Z + 7.0f;
    addVine(s, 4.0f, -117.0f, 66.0f, -117.0f, front + 1.0f, 1, 14);
    addVine(s, 64.0f, -116.0f, 60.0f, 26.0f, front, 2, 30);
    addVine(s, 34.0f, -114.0f, 30.0f, -64.0f, front + 0.5f, 3, 11);
    addVine(s, -64.0f, 130.0f, -60.0f, 44.0f, front, 4, 18);
    addVine(s, -60.0f, 130.0f, -76.0f, 92.0f, front + 1.5f, 5, 8);
    s.endShape();
    return s;
  }

  // A wobbly stem from (x1, y1) to (x2, y2) with `leaves` leaves on
  // alternating sides, getting smaller toward the end.
  private void addVine(PShape s, float x1, float y1, float x2, float y2, float z, int seed, int leaves) {
    float prevX = x1;
    float prevY = y1;
    for (int i = 1; i <= 16; i++) {
      float t = i / 16.0f;
      float x = lerp(x1, x2, t) + 3.0f * (float) Math.sin(t * 9.0f + seed);
      float y = lerp(y1, y2, t) + 2.0f * (float) Math.sin(t * 7.0f + seed * 2.0f);
      float dx = x - prevX;
      float dy = y - prevY;
      float len = Math.max(0.001f, (float) Math.sqrt(dx * dx + dy * dy));
      float px = -dy / len * 0.7f;
      float py = dx / len * 0.7f;
      s.fill(color(86, 92, 50));
      s.normal(0, 0, 1);
      s.vertex(prevX - px, prevY - py, z - 0.2f);
      s.vertex(prevX + px, prevY + py, z - 0.2f);
      s.vertex(x + px, y + py, z - 0.2f);
      s.vertex(x - px, y - py, z - 0.2f);
      prevX = x;
      prevY = y;
    }
    for (int n = 0; n < leaves; n++) {
      float t = (n + 0.5f) / leaves;
      float x = lerp(x1, x2, t) + 3.0f * (float) Math.sin(t * 9.0f + seed);
      float y = lerp(y1, y2, t) + 2.0f * (float) Math.sin(t * 7.0f + seed * 2.0f);
      float side = 1.0f;
      if (n % 2 == 1) {
        side = -1.0f;
      }
      float size = (7.0f - 3.0f * t) * (0.8f + 0.4f * hash01(seed * 50 + n, 401));
      float angle = (float) Math.atan2(y2 - y1, x2 - x1) + side * (0.9f + 0.6f * hash01(seed * 50 + n, 402));
      int dark = lerpColor(color(52, 104, 40), color(92, 140, 54), hash01(seed * 50 + n, 403));
      int light = lerpColor(dark, color(170, 196, 92), 0.35f + 0.3f * hash01(seed * 50 + n, 404));
      addIvyLeaf(s, x, y, z + 0.6f * hash01(seed * 50 + n, 405), size, angle, dark, light);
    }
  }

  // One ivy leaf: a pointed diamond, darker on one half, lighter on the other.
  private void addIvyLeaf(PShape s, float x, float y, float z, float size, float angle, int dark, int light) {
    float ca = (float) Math.cos(angle);
    float sa = (float) Math.sin(angle);
    s.normal(0, 0, 1);
    s.fill(dark);
    s.vertex(x, y, z);
    s.vertex(x + ca * size * 0.45f - sa * size * 0.42f, y + sa * size * 0.45f + ca * size * 0.42f, z);
    s.fill(light);
    s.vertex(x + ca * size, y + sa * size, z);
    s.vertex(x + ca * size * 0.45f + sa * size * 0.42f, y + sa * size * 0.45f - ca * size * 0.42f, z);
  }

  // Broken white wall at the door's foot (reference: bricks beside the lone
  // door, "a few pieces of white wall"): a crumbled stub of brick courses with
  // white plaster still on its front left of the door, and loose bricks and
  // plaster chunks on both sides. Built once.
  private PShape buildDoorRubble() {
    PShape s = createShape();
    s.beginShape(QUADS);
    s.noStroke();
    s.emissive(color(40, 38, 36));
    float doorZ = DOOR_Z;

    // Crumbled stub: 4 courses, fewer bricks higher up (broken top)
    for (int course = 0; course < 4; course++) {
      int count = 3 - course / 2;
      for (int i = 0; i < count; i++) {
        if (hash01(course * 7 + i, 411) > 0.15f) {
          float x = -114.0f + i * 19.0f + (course % 2) * 9.5f;
          float y = 127.0f - course * 6.4f;
          int brick = lerpColor(color(150, 66, 46), color(184, 96, 64), hash01(course * 7 + i, 412));
          addShapeBox(s, x, y, doorZ + 11.0f, 18.0f, 6.0f, 9.0f, 0.06f * (hash01(course, i) - 0.5f), 0.0f, brick);
        }
      }
    }
    // White plaster still stuck to the stub's front, and its broken top piece
    addShapeBox(s, -104.0f, 122.5f, doorZ + 16.4f, 26.0f, 15.0f, 2.0f, 0.0f, 0.04f, color(232, 230, 222));
    addShapeBox(s, -84.0f, 125.0f, doorZ + 16.2f, 12.0f, 9.0f, 1.6f, 0.0f, -0.12f, color(226, 224, 216));

    // Loose pieces on the ground: bricks (reddish) and plaster chunks (white)
    for (int k = 0; k < 12; k++) {
      float x;
      float z;
      if (k < 8) {
        x = -122.0f + 52.0f * hash01(k, 421);
        z = doorZ + 22.0f + 16.0f * hash01(k, 422);
      } else {
        x = 74.0f + 26.0f * hash01(k, 421);
        z = doorZ + 9.0f + 22.0f * hash01(k, 422);
      }
      float yaw = TWO_PI * hash01(k, 423);
      float tilt = 0.16f * (hash01(k, 424) - 0.5f);
      if (k % 3 == 0) {
        float w = 8.0f + 8.0f * hash01(k, 425);
        addShapeBox(s, x, 128.0f, z, w, 3.5f, w * 0.7f, yaw, tilt, color(230, 228, 220));
      } else {
        int brick = lerpColor(color(146, 64, 46), color(180, 94, 62), hash01(k, 426));
        addShapeBox(s, x, 127.0f, z, 18.0f, 6.0f, 9.0f, yaw, tilt, brick);
      }
    }
    s.endShape();
    return s;
  }

  // Adds a box (sizes sx, sy, sz) to a QUADS shape, tilted by `tilt` around
  // its front-back axis, then turned by `yaw` around the vertical axis.
  private void addShapeBox(PShape s, float cx, float cy, float cz, float sx, float sy, float sz,
                           float yaw, float tilt, int c) {
    s.fill(c);
    for (int face = 0; face < 6; face++) {
      float nx = 0.0f;
      float ny = 0.0f;
      float nz = 0.0f;
      if (face == 0) {
        nx = 1.0f;
      } else if (face == 1) {
        nx = -1.0f;
      } else if (face == 2) {
        ny = 1.0f;
      } else if (face == 3) {
        ny = -1.0f;
      } else if (face == 4) {
        nz = 1.0f;
      } else {
        nz = -1.0f;
      }
      // two directions along the face
      float ux = 0.0f;
      float uy = 0.0f;
      float vx = 0.0f;
      float vy = 0.0f;
      float vz = 0.0f;
      if (nx != 0.0f) {
        uy = 1.0f;
        vz = 1.0f;
      } else if (ny != 0.0f) {
        ux = 1.0f;
        vz = 1.0f;
      } else {
        ux = 1.0f;
        vy = 1.0f;
      }
      s.normal(turnX(nx, ny, nz, yaw, tilt), turnY(nx, ny, tilt), turnZ(nx, ny, nz, yaw, tilt));
      for (int corner = 0; corner < 4; corner++) {
        float su = 1.0f;
        if (corner == 0 || corner == 3) {
          su = -1.0f;
        }
        float sv = 1.0f;
        if (corner < 2) {
          sv = -1.0f;
        }
        float lx = (nx + su * ux + sv * vx) * sx * 0.5f;
        float ly = (ny + su * uy + sv * vy) * sy * 0.5f;
        float lz = (nz + sv * vz) * sz * 0.5f;
        s.vertex(cx + turnX(lx, ly, lz, yaw, tilt), cy + turnY(lx, ly, tilt), cz + turnZ(lx, ly, lz, yaw, tilt));
      }
    }
  }

  // Turn a point (lx, ly, lz): first by `tilt` around Z, then by `yaw` around Y.
  private float turnX(float lx, float ly, float lz, float yaw, float tilt) {
    float x1 = lx * (float) Math.cos(tilt) - ly * (float) Math.sin(tilt);
    return x1 * (float) Math.cos(yaw) + lz * (float) Math.sin(yaw);
  }

  private float turnY(float lx, float ly, float tilt) {
    return lx * (float) Math.sin(tilt) + ly * (float) Math.cos(tilt);
  }

  private float turnZ(float lx, float ly, float lz, float yaw, float tilt) {
    float x1 = lx * (float) Math.cos(tilt) - ly * (float) Math.sin(tilt);
    return -x1 * (float) Math.sin(yaw) + lz * (float) Math.cos(yaw);
  }

  // ==========================================================================
  // DO NOT MODIFY BELOW: Required Doorway Interface for Teacher Integration
  // ==========================================================================
  public boolean isEnteringNorthDoor(float visitorX, float visitorZ) {
    return (visitorX > -80.0f && visitorX < 80.0f && visitorZ <= -562.0f);
  }

  public boolean isEnteringSouthDoor(float visitorX, float visitorZ) {
    return (visitorX > -80.0f && visitorX < 80.0f && visitorZ >= 562.0f);
  }

  public String getRoomTitle() { return this.roomTitle; }
  public String getCuratorNames() { return this.curatorNames; }
  public Painting getWestPainting() { return this.westPainting; }
  public Painting getEastPainting() { return this.eastPainting; }
  public Painting getNorthLeftPainting() { return this.northLeftPainting; }
  // Teacher interface name kept; in our layout this 4th slot is cy's southern West screen.
  public Painting getNorthRightPainting() { return this.westSouthPainting; }
  public Statue getWestFloorStatue() { return this.westFloorStatue; }
  public Statue getEastFloorStatue() { return this.eastFloorStatue; }
  public GalleryLight getRoomLight() { return this.roomLight; }
}
