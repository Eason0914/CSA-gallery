# Room2_StudentTemplate 代码讲解（期末复习 / 答辩用）

> 写给 Eason：这份讲解按 AP CSA Unit 1-3 的知识点来讲我们的展厅代码。每一节先说"是什么"，再给我们代码里的真实例子，最后给一道"老师可能怎么问"的题和答法。
> 代码里用方法名定位（行号会随修改变），在 Processing 里用 Cmd+F 搜方法名就能找到。

---

## 0. 先看全局：这个类是干什么的

- 整个展厅是**一个类** `Room2_StudentTemplate`（文件 `Room2_StudentTemplate.pde`）。
- 老师的主程序 `APCSA_GalleryStarter.pde` 在开始时 `new` 出这个对象一次，然后**每一帧**（一秒约 50-60 次）调用它的方法：
  1. `engine.updateCamera(...)` 里调用我们的 `canMoveTo(...)`：判断访客能不能走到下一个位置。
  2. `checkPortalTransitions()` 检查访客坐标有没有穿过门洞并完成房间坐标换算。
  3. `room2.display(engine)`：把整个展厅画一遍。
  4. `getActivePainting(...)` / `getActiveStatue(...)`：决定屏幕下方显示哪件作品的介绍卡。
  5. `drawNorthClosedWall`、`isEnteringNorthDoor`、`isEnteringSouthDoor` 仍保留并完全匹配老师原版接口，供单房间合入老师原版主程序时使用（三房间合展版由 `checkPortalTransitions` 接管过门判断，且门画在 `display` 中）。
- 所以这个类的结构是：**常量（final）+ 数据（instance variables）+ 老师要求的公开方法（public）+ 我们自己的辅助方法（private）**。
- 文件从上到下的顺序：命名常量 → 实例变量 → 两个构造器（以及构造器用到的建场景小方法、画作尺寸方法）→ `display` → 门 → `getActivePainting` / `getActiveStatue` / `canMoveTo` → 一键观赏 → 各种画图辅助方法 → 文件最后是老师的门口接口和 getter。

一句话版本（答辩开场可以用）：
> "我们的展厅是一个类。它用 private 的实例变量保存 4 幅画、2 座雕塑、1 个灯光和场景形状；构造器在开始时把这些对象和形状建好；老师的主程序每一帧调用 display 画展厅、调用 canMoveTo 做碰撞、调用 getActivePainting/getActiveStatue 显示介绍卡。"

---

## 1. Instance Variables（实例变量）—— Unit 3

**是什么**：写在类里面、方法外面的变量。每个对象都有自己的一份，整个对象活着它就一直在，所有方法都能用（用 `this.名字`）。

**我们的规则**：全部是 `private`（封装 encapsulation）。别的类不能直接改，只能通过我们给的 public 方法（比如 getter）拿到。

### 1.0 命名常量（`final`）—— Unit 1

文件最上面有一组 `private final` 变量，例如：

```java
private final float STATUE_X = 180.0f;   // cy 的雕塑在 -180，qxy 的在 +180
private final float DOOR_Z = -560.0f;    // 出口门的位置
private final int RING_STONES = 28;      // 环形小路上的踏脚石数量
private final int WORK_I = 1;            // 作品编号：WORK_I .. QXY_PAINTING、CY_STATUE、QXY_STATUE
```

1. `final` 表示赋值以后**不能再改**；名字全大写是 Java 常量的习惯写法；
2. 同一个数字在好几处用到（比如门的位置在画门、藤蔓、碎砖三处都要用），写成常量后**只改一处**，不会改了一处忘了另一处；
3. 有名字的常量比"魔法数字"（magic number，没有说明的数字）好懂：`drawWhiteWall(WEST_WALL_X, WEST_WALL_Z, WALL_THICKNESS, WEST_WALL_LENGTH)` 一看就知道是西墙。

### 1.1 按用途分组

| 组 | 变量（类型） | 用处 |
| :--- | :--- | :--- |
| 展厅信息 | `roomTitle`、`curatorNames`（String） | 屏幕左上角显示的展厅名和策展人 |
| 4 幅画 | `westSouthPainting`、`westPainting`、`northLeftPainting`、`eastPainting`（Painting） | 作品 I、II、III 和 qxy 的东墙作品。**组合（has-a）关系**：展厅"有"4 幅画 |
| 画的铭牌与双语展板 | `westSouthPlaque` 等 4 个、`introWorkI`..`introQxyStatue`（PImage） | 画下面的铭牌图片与双语亚克力展板贴图，构造器里做一次，之后每帧直接用 |
| 2 座雕塑 | `westFloorStatue`（cy）、`eastFloorStatue`（qxy）（Statue） | 两座雕塑对象 |
| 灯光 | `roomLight`（GalleryLight） | 傍晚光，按 L 切换预设（白天/暖光/晚霞） |
| 场景形状 | `skyNorth/skySouth`、`landNorth/landSouth`、`hillGrassNorth/South`、`farRangeNorth/South`、`cloudsNorth/South`、`meadowGround`、`meadowProps`、`grassBand0~3`、`outerGrass0~3`（PShape） | 天空、山丘、山上的草、远山、云、草地、石头、四组室内与四组外围随风摆的草。**构造器里只建一次**，每帧只画，所以快 |
| 开关 | `showDistantLandscape`、`portalRenderMode`（boolean） | 合展回退开关（改成 false 不画房间外的天空和山）与传送门视图标记 |
| cy 的雕塑底座 | `cyStone`、`cyStoneGrass`（PShape）、`cyStoneTop`、`cyTurn`（float） | 石头底座、石头脚下的草、石头顶面高度、整体转的角度 |
| 门 | `doorWear`（PImage）、`doorIvy`、`doorRubble`（PShape）、`doorOpen`、`doorSwing`（float）、`lastDoorUpdateFrame`（int）、`visitorLastX/Z`（float） | 掉漆贴图、藤蔓、碎砖、门打开程度（0 关 ~ 1 开）、当前角度、每帧只更新一次的帧号与上一帧访客坐标（碰撞与防卡死用） |
| 着色器 | `toonShader`、`paintShader`（PShader）、`shaderReady`（boolean） | 卡通上色的小程序，文件找不到时 `shaderReady = false`，改用普通画法，不会崩 |
| 时间 | `sunsetAmount`（float） | 0 = 白天，1 = 晚霞，每帧慢慢靠近目标值 |
| 一键观赏 | `viewWork`（int）、`orbitAngle`（float）、`lastViewMillis`（int）、`vKeyWasDown`、`suppressViewHint`（boolean）、`lastViewHint`（String） | 正在看哪件作品（0 = 没在看，1-4 画，5-6 雕塑）、绕雕塑转到的角度、上一帧时间、V 键状态、Auto-Tour 静音开关、上次提示过的作品 |

### 1.2 举例说明（考试答法）

**例 1：`private float doorOpen = 0.0f;`**
1. 类型是 `float`（小数，primitive type），初始值 0.0，代表门关着；
2. 它是实例变量，不是局部变量：因为门开到哪里要**跨帧记住**，局部变量每次方法结束就没了；
3. `private`：只有展厅自己能改，外面的代码不能把门"瞬间"设成打开。

**例 2：`private Painting westPainting;`**
1. 类型是一个**类**（引用类型 reference type），存的是对一个 Painting 对象的引用；
2. 构造器里用 `new Painting(...)` 创建并赋值；在那之前它是 `null`；
3. 体现**组合**：Room 有一个 Painting；外界只能通过 `getWestPainting()` 拿到它（accessor）。

**例 3：`private int viewWork = 0;`**
1. 用一个 `int` 编号代替存 Painting/Statue 对象：规则要求展厅正好 4 个 Painting 字段和 2 个 Statue 字段；
2. 编号都有名字（`VIEW_NONE = 0`、`WORK_I = 1` … `QXY_STATUE = 6`），用 `paintingFor(work)` / `workNumberFor(p)` 两个 `if / else if` 方法在"编号"和"作品对象"之间互相翻译；
3. `VIEW_NONE` 表示"没在看"，所以判断 `this.viewWork != VIEW_NONE` 就知道是不是正在观赏。

> 可能的考题："为什么实例变量要 private？" → 封装：保护数据不被外部随意修改，外部只能通过公开方法访问；以后改内部实现，外面的代码不用改。

---

## 2. Constructor（构造器）与 Overloading（重载）—— Unit 3

**是什么**：`new` 一个对象时自动执行的特殊方法，名字和类名一样，没有返回类型，用来给实例变量赋初值。

**我们有两个构造器（重载 overloading：同名，参数列表不同）**：

```java
public Room2_StudentTemplate(GalleryEngine engine) {
  this(engine, 1.15f);          // 调用另一个构造器
}

public Room2_StudentTemplate(GalleryEngine engine, float sunIntensity) {
  this.roomTitle = "...";
  this.roomLight = new GalleryLight("Courtyard Dusk", 112, 114, 118, ..., sunIntensity);   // 和 Room 3 一样的傍晚光
  this.westPainting = new Painting(engine, "THE OVERGROWN", ...
      -466.0f, paintingY(WORK_II), -129.0f,
      paintingWidth(WORK_II), paintingHeight(WORK_II), ...);
  ...                            // 4 幅画、2 座雕塑都在构造器里 new
  createPlaques(engine);         // 画下面的铭牌
  buildScenery();                // 天空、远山、山上的草、云（只建一次）
  loadShaders(engine);           // 着色器文件
  buildMeadow();                 // 草地、石头、四组草
  ...
  buildDoorDecor();              // 门的掉漆、藤蔓、碎砖
}
```

构造器只做"创建作品对象"这件核心的事，其余重复性的建造工作交给名字清楚的 private 方法（`buildScenery`、`buildMeadow` 等），一眼能看出构造器分几步。

说出一二三：
1. **重载**：两个构造器名字相同，参数不同（1 个参数 vs 2 个参数），Java 按调用时给的参数决定用哪个；
2. **`this(...)` 链式调用**：1 参数版本不重复写代码，直接把默认亮度 1.15 交给 2 参数版本；`this(...)` 必须写在构造器第一行；
3. **构造器的工作**：给所有实例变量赋初值，`new` 出 4 幅画、2 座雕塑、1 个灯，并且把天空/山/草这些形状**提前建好**（每帧再建会很慢）。

老师的类里也有同样的例子（可以一起讲）：
- `Statue` 有 11 参数和 9 参数两个构造器，9 参数的用 `this(...)` 补上默认底座 `"BLOCK"` 和转速 `30.0f`。我们的两座雕塑（cy 和 qxy）都用 11 参数版，底座都是 `"BLOCK"`。
- `GalleryLight` 有 3 个构造器：无参数、3 参数（预设名）、11 参数（自定义 RGB）。我们用的是 11 参数版。

> 可能的考题："`this.roomTitle = ...` 里的 this 是什么？" → 指当前这个对象，`this.roomTitle` 是实例变量，用来和同名的参数/局部变量区分。

---

## 3. Methods（方法）—— Unit 1 / Unit 3

### 3.1 public 方法（老师的主程序要调用的"接口"）

| 方法 | 返回 | 用处 |
| :--- | :--- | :--- |
| `display(GalleryEngine engine)` | void | 每帧画整个展厅 |
| `drawNorthClosedWall(GalleryEngine engine)` | void | 空方法（门在 `display` 里画，接上 3 号展厅也不会消失） |
| `getActivePainting(float visitorX, float visitorZ)` | Painting | 访客附近的画，没有就返回 null |
| `getActiveStatue(float visitorX, float visitorZ)` | Statue | 访客附近的雕塑，没有就返回 null |
| `canMoveTo(float nextX, float nextZ)` | boolean | 下一步能不能走 |
| `isEnteringNorthDoor / isEnteringSouthDoor` | boolean | 是否走进门 |
| `getRoomTitle()`、`getWestPainting()` 等 | String / Painting / Statue / GalleryLight | **getter（accessor）**：把 private 数据安全地交出去 |

### 3.2 private 辅助方法（我们自己用，按功能分）

- **构造器的小帮手**：`createPlaques`、`buildScenery`、`loadShaders`、`buildMeadow`、`buildDoorDecor`。
- **每幅画的尺寸（只写在一处）**：`paintingY`、`paintingWidth`、`paintingHeight`（构造器、`display`、一键观赏都问这三个方法，所以画框和画的尺寸永远一致）、`paintingFor`、`workNumberFor`。
- **门与传送门接口**：`display` 最后调用 `drawExitDoor`，它按顺序调用 `updateDoorSwing`（调用 `updateDoorSwingFromCoords` 算门开多大并保存 `visitorLastX/Z` 与 `doorSwing`）、`drawDoorFrame`、`drawDoorLeaf`、`drawDoorFrameWear`、`drawDoorIvyAndRubble`。另外提供 `isExitDoorOpen`、`displayDoorFrameAt`、`displayInPortal` 和 `setSuppressViewHint` 供三房间合展主程序调用（老师原版忽略未调用的 public 方法）。
- **画方块**：`boxAt(x, y, z, w, h, d)`：在 (x, y, z) 画一个 w×h×d 的方块。原来"挪过去—画方块—挪回来"的 4 行代码写了 30 遍，现在每处 1 行。
- **其他小帮手**：`isMyRoom`（这是不是访客所在的房间）、`rockX` / `rockZ`（三块大石头的位置，画石头和碰撞都用它）、`grassBand`（第几组草）。
- **一键观赏**：`updateViewing`（读 V 键、决定开始/结束）、`glideToPainting`（镜头移到画的正前方）、`orbitStatue`（绕雕塑转圈）、`easeCamera`（每帧往目标靠近 8%，所以是平滑移动）。
- **碰撞**：`insideBox`（一个点是不是在墙的长方形里）。
- **工具数学**：`hash01`（固定的"伪随机数"，同样输入永远同样输出，所以每次打开草长得一样）、`smooth01`（0 到 1 的平滑过渡）、`valueNoise`（柔和的起伏）。
- **天空与远景**：`buildSkyDome`、`buildDistantLand`、`landHeight`（地面高度公式）、`landColor`、`paintMountainRange`、`buildCloudAtlas`、`buildCloudCards`、`drawSun`。
- **草地**：`buildGrassField`、`addTuft`（一丛草）、`addBlade`（一片叶子）、`buildHillGrass`、`addHillTuft`、`drawGrassInWind`（风吹）。
- **时间**：`updateTimeOfDay`（按 L 的预设算 `sunsetAmount`）、`drawScenery(engine, useShader)`（一个方法，`useShader` 决定有着色器还是没着色器的画法）。
- **墙和画框**：`drawWhiteWall`、`drawBranchFrame`（作品 I 的树枝框）、`drawMuseumFrame`（作品 II）、`drawAcrylicFrame`（作品 III）、`drawArtworkImage`。
- **cy 的雕塑**：`drawCyStatue`、`buildCyStone`（石头）、`paintStoneTexture`（花岗岩纹理）、`drawStoneWater`、`waterRipple`（水波）。
- **门**：`paintDoorWear`（掉漆）、`buildDoorIvy`（藤蔓）、`buildDoorRubble`（碎砖）。

### 3.3 举例说明

**例 1：`private float hash01(int i, int j)`**
1. **参数**：两个 int；**返回值**：一个 0 到 1 之间的 float；
2. 用到 **Math 类**：`Math.sin`、`Math.floor`，还有**强制类型转换** `(float)`，把 double 转成 float；
3. **为什么是 private**：只是展厅内部画草用的工具，别的类不需要。

```java
private float hash01(int i, int j) {
  double v = Math.sin(i * 127.1 + j * 311.7) * 43758.5453;
  return (float) (v - Math.floor(v));   // 只留小数部分 -> 0 到 1
}
```

**例 2：`private boolean insideBox(float x, float z, float centerX, float centerZ, float sizeX, float sizeZ)`**
1. 返回 boolean，可以直接放进 `canMoveTo` 的复合条件里；
2. 用 `Math.abs` 算点到墙中心的距离；
3. 两个比较用 `&&` 连起来：x 方向和 z 方向**都**在范围内才算撞墙。

**例 3：`private float paintingWidth(int work)`**
1. 参数是作品编号，返回这幅画的宽度；里面是 `if / else if / else`；
2. 构造器创建 Painting、`display` 画画框、一键观赏算镜头距离，三处都调用它——**同一个数字只写一次**；
3. 体现"方法的复用"：把重复的数据/逻辑收进一个方法，改一处全部跟着变。

**例 4：`void` 方法 vs 有返回值的方法**
- `display` 是 `void`：它的工作是"去画"，不需要交回结果；
- `canMoveTo` 返回 `boolean`：老师的引擎要用这个结果决定动不动。

> 可能的考题："方法的参数和局部变量能在别的方法里用吗？" → 不能，作用域（scope）只在这个方法里；要跨方法/跨帧保存就得用实例变量（比如 `doorOpen`、`sunsetAmount`）。

---

## 4. if / else if / else —— Unit 2

**`getActivePainting`**（老师要求的写法）：

```java
boolean inFrontOfWestWall = visitorX > WEST_WALL_X + WALL_THICKNESS * 0.5f;   // x > -466
boolean inFrontOfEastWall = visitorX < EAST_WALL_X - WALL_THICKNESS * 0.5f;   // x < 466
if (viewingStatue()) {                         // 正在按 [V] 绕看雕塑，锁定雕塑卡片
  return null;
} else if (viewingPainting()) {                // 正在按 [V] 看一幅画
  return paintingFor(this.viewWork);
} else if (this.westPainting != null && inFrontOfWestWall && this.westPainting.isVisitorNear(visitorX, visitorZ)) {
  float westDist = this.westPainting.distanceToVisitor(visitorX, visitorZ);
  if (this.northLeftPainting != null && this.northLeftPainting.distanceToVisitor(visitorX, visitorZ) < westDist) {
    return this.northLeftPainting;
  } else if (this.westSouthPainting != null && this.westSouthPainting.distanceToVisitor(visitorX, visitorZ) < westDist) {
    return this.westSouthPainting;
  } else {
    return this.westPainting;
  }
} else if (this.eastPainting != null && inFrontOfEastWall && this.eastPainting.isVisitorNear(visitorX, visitorZ)) {
  return this.eastPainting;
} else if (this.northLeftPainting != null && this.northLeftPainting.isVisitorNear(visitorX, visitorZ)) {
  return this.northLeftPainting;
} else if (this.westSouthPainting != null && inFrontOfWestWall && this.westSouthPainting.isVisitorNear(visitorX, visitorZ)) {
  return this.westSouthPainting;
} else {
  return null;
}
```

说出一二三：
1. 从上往下检查，**第一个成立的分支执行后就结束**。正在 `[V]` 绕看雕塑时先返回 `null`（配合 `getActiveStatue` 锁住雕塑卡，避免环绕到墙边时被画作卡抢占）。正在看画时直接返回正在看的那幅画。
2. `this.westPainting != null && ...`：先检查不是 null 再调用方法。`&&` 是**短路求值**，左边是 false 就不算右边，所以不会出现 NullPointerException。
3. 西墙《蔓》同时和西北墙《合》、西墙南侧《伐》比较距离，谁更近就显示谁。
4. `inFrontOfWestWall` / `inFrontOfEastWall`：人要站在墙的正面才算，站在墙背后的草地上不弹卡。
5. 都不成立走 `else`，返回 `null` 表示"附近没有画"。`getActiveStatue` 开头也用 `if / else if` 锁定 `[V]` 观赏状态，并在东、西两侧同时靠近画与雕塑时让更近的一方显示卡片。

**`updateTimeOfDay`**：按灯光预设名选晚霞程度，用 `"DRAMATIC_CHIAROSCURO".equals(preset)` 比较字符串。

> 必考点：**字符串要用 `.equals` 比较，不能用 `==`**。`==` 比的是"是不是同一个对象"，`.equals` 比的是"内容一样不一样"。
> 反过来，`updateViewing` 里 `nearStatue == this.westFloorStatue` 用 `==` 是对的：我们就是要问"是不是同一座雕塑对象"。

---

## 5. Compound Boolean（复合布尔表达式）—— Unit 2

**`canMoveTo`**（评分重点）：

```java
boolean insideEastWestWalls = (nextX > -445.0f && nextX < 445.0f);
boolean insideNorthSouthWalls = (nextZ > -545.0f && nextZ < 545.0f);
boolean inSouthDoorwayRecess = (nextX > -80.0f && nextX < 80.0f && nextZ >= 545.0f && nextZ < 625.0f);
boolean inNorthDoorwayRecess = (nextX > -50.0f && nextX < 50.0f && nextZ <= -545.0f && nextZ > -585.0f);
boolean onMeadowEdge = this.showDistantLandscape && Math.abs(nextX) >= 445.0f && Math.abs(nextX) < 640.0f
                    && nextX * nextX + nextZ * nextZ < 680.0f * 680.0f;

boolean insideRoomOrDoor = (insideEastWestWalls && insideNorthSouthWalls) || inSouthDoorwayRecess
                         || inNorthDoorwayRecess || onMeadowEdge;
boolean hitsWall = insideBox(nextX, nextZ, WEST_WALL_X, WEST_WALL_Z, WALL_THICKNESS, WEST_WALL_LENGTH)
                || insideBox(nextX, nextZ, EAST_WALL_X, EAST_WALL_Z, WALL_THICKNESS, EAST_WALL_LENGTH);
boolean hitsRock = dist(nextX, nextZ, rockX(0), rockZ(0)) < 34.0f
                || dist(nextX, nextZ, rockX(1), rockZ(1)) < 34.0f
                || dist(nextX, nextZ, rockX(2), rockZ(2)) < 34.0f;
boolean hitsDoor = blockedByDoor(nextX, nextZ) && !blockedByDoor(this.visitorLastX, this.visitorLastZ);
boolean hitsStand = insideBox(nextX, nextZ, STAND_X, STAND_Z, 120.0f, 90.0f)
                 || insideBox(nextX, nextZ, -STAND_X, STAND_Z, 120.0f, 90.0f);   // STAND_Z = 245.0f
boolean hitsStatue = (this.westFloorStatue != null && this.westFloorStatue.collidesWithVisitor(nextX, nextZ))
                  || (this.eastFloorStatue != null && this.eastFloorStatue.collidesWithVisitor(nextX, nextZ));

return insideRoomOrDoor && !hitsWall && !hitsRock && !hitsDoor && !hitsStand && !hitsStatue;
```

大白话：**"在房间里，或在南/北门洞里，或在（开启远景时的）东西两侧草地边缘"，并且"不撞墙、不撞石头、不撞门、不撞展台、不撞雕塑"，才能走。**

说出一二三：
1. 用 `&&`（并且）、`||`（或者）、`!`（不是）组合多个条件。
2. 先把每个小条件存成**有名字的 boolean 变量**，最后一行一目了然。
3. 括号决定先算谁：`(A && B) || C` 和 `A && (B || C)` 意思不一样。

**手算练习（考试常见"trace"题）**：
- `canMoveTo(0, 300)`：在房间里 → true，不撞墙、不撞石头、不撞门与展台，离 cy 雕塑 (-180, 0) 距离约 350 > 72 → **返回 true**。
- `canMoveTo(500, 0)`：`insideEastWestWalls` 是 false，但 `onMeadowEdge` 是 true（|500| 在 445~640 之间，500² = 250000 < 680² = 462400），所以 `insideRoomOrDoor` 为 true。可是东墙 `insideBox(500, 0, 479, -80, 26, 560)` 为 true（|500-479| = 21 < 26/2+15 = 28，|0-(-80)| = 80 < 560/2+15 = 295），撞到东墙 → **返回 false**。
- `canMoveTo(-180, 50)`：在房间里，但离 cy 雕塑只有 50 < 72 → `hitsStatue` 为 true → **返回 false**。

> De Morgan 定律（也可能考）：`!(A || B)` 等于 `!A && !B`。我们的 `!hitsWall` 就等于"不撞西墙 并且 不撞东墙"。

---

## 6. 循环 for / while —— Unit 2

**例 1：28 块踏脚石围成一圈（`display` 里）**
```java
for (int i = 0; i < RING_STONES; i++) {          // RING_STONES = 28
  float angle = TWO_PI * i / RING_STONES;
  drawSteppingStone(ringStoneX(i), ringStoneZ(i), angle + HALF_PI, i);
}
```
1. 执行 28 次，i 从 0 到 27（上限用常量，想改石头数量只改一处）；
2. 每次的角度是 360° × i / 28，所以石头均匀分布在圆环上；
3. 循环变量 `i` 同时用作"种子"，让每块石头的大小和角度略有不同。

**例 2：废墟柱子（步长不是 1）**
```java
for (int xPos = 180; xPos <= 420; xPos += 80) { drawRuinedStump(xPos, -572.0f, xPos); }
```
xPos = 180, 260, 340, 420 → **执行 4 次**（考试常问"循环执行几次"）。

**例 3：嵌套循环铺草（`buildGrassField`）**
```java
for (int gx = 0; gx < 100; gx++) {
  for (int gz = 0; gz < 120; gz++) { ... addTuft(...) ... }
}
```
外层 100 次 × 内层 120 次 = **12,000 个格子**（每格 10 单位，每丛 3 片细草叶），每个格子可能放一丛草（踏脚石、底座上、门槛上的格子用 `if` 跳过）。

**例 3b：四组随风摆的草（`drawAllGrass` 里）**
```java
for (int band = 0; band < 4; band++) {
  drawGrassInWind(grassBand(band), band);
}
```
没有数组，所以用 `grassBand(band)` 这个 `if / else if` 方法把编号 0-3 换成对应的草（`grassBand0` ~ `grassBand3`）。循环 + 选择一起用。

**例 4：while 循环（`buildHillGrass`）**
```java
float ringR = 650.0f;
while (ringR < 2020.0f) {
  ...
  ringR = ringR * 1.013f;   // 每圈半径变大 1.3%
}
```
用 while 是因为**事先不知道要几圈**，只知道"半径到 2020 就停"。

**例 5：门的面板（三层嵌套 + if/else if/else）**
`drawDoorLeaf` 里：门的两面 × 两列 × 三行 = 12 块面板；`if (row == 0) ... else if (row == 1) ... else ...` 决定每一行的高度。

---

## 7. Math 类与 String —— Unit 1

| 用到的 | 例子 | 用处 |
| :--- | :--- | :--- |
| `Math.sqrt` | `landHeight` 里算 r = √(x² + z²) | 到中心的距离 |
| `Math.sin / Math.cos` | 踏脚石位置、风吹草、水波 | 圆和周期运动 |
| `Math.atan2` | `glideToPainting`、`orbitStatue` | 算朝向的角度（镜头该朝哪看） |
| `Math.abs` | `canMoveTo`、`insideBox` | 距离不分正负 |
| `Math.min / Math.max` | `updateDoorSwing` 里 `doorOpen` | 把数值限制在 0~1 |
| `Math.floor` | `hash01` | 取整，留下小数部分 |
| `Math.pow` | 石头形状、水的颜色 | 次方 |
| 强制转换 `(float)` | `(float) Math.sin(...)` | Math 返回 double，我们的变量是 float |
| String 拼接 `+` | `"Viewing " + nearStatue.getTitle() + " - [V] or walk to stop"` | 拼出屏幕提示 |
| `String.equals` | `p.getWallSide().equals("WEST")` | 比较字符串内容 |
| `String.length()` | `near.length() > 0` | 判断是不是空字符串 |

---

## 7b. String 方法的好例子：自动换行 `drawWrapped`

cy 的介绍文字很长，要在亚克力牌上自动换行。`drawWrapped` 只用 AP Unit 2 学过的 String 方法：

```java
while (rest.length() > 0) {
  int space = rest.indexOf(" ");          // 下一个空格在哪
  if (space < 0) {                         // 没有空格了：剩下的就是最后一个词
    word = rest;
    rest = "";
  } else {
    word = rest.substring(0, space);       // 取出一个词
    rest = rest.substring(space + 1).trim();
  }
  ...如果这一行再加这个词就太宽，先把这一行画出来，换行...
}
```
1. `indexOf` 找空格、`substring` 切出单词、`length()` 判断有没有剩下、`trim()` 去掉多余空格；
2. `while` 循环：不知道要循环几次（取决于有多少个词），所以用 while 而不是 for；
3. 方法有返回值（`float`）：返回最后一行下面的 y，下一段文字从那里接着写。

## 8. 一个完整小功能讲透：门自动打开

`drawExitDoor` 只有几行，按顺序调用：先 `updateDoorSwing` 算门开多大，再 `drawDoorFrame` 画门框、`drawDoorLeaf(swing)` 画转动的门板、`drawDoorFrameWear` 画掉漆、`drawDoorIvyAndRubble` 画藤蔓和碎砖。核心逻辑在 `updateDoorSwing`：

```java
float visitorX = engine.camX - modelX(0, 0, 0);   // 访客在"我们房间"坐标里的位置
float visitorZ = engine.camZ - modelZ(0, 0, 0);
boolean visitorNear = dist(visitorX, visitorZ, 0.0f, DOOR_Z) < 230.0f;
if (visitorNear) {
  this.doorOpen = Math.min(1.0f, this.doorOpen + 0.025f);
} else {
  this.doorOpen = Math.max(0.0f, this.doorOpen - 0.025f);
}
return 1.4f * this.doorOpen * this.doorOpen * (3.0f - 2.0f * this.doorOpen);
```
1. **坐标换算**：访客可能站在我们房间，也可能站在 3 号展厅；先减去我们房间的位置，换成我们房间的坐标，再量离门（z = -560）多远，所以两边走过来门都会开；
2. **if/else + 实例变量**：靠近就每帧加 0.025，离开就减 0.025；`doorOpen` 是实例变量，所以能跨帧记住门开到哪；40 帧（不到 1 秒）从 0 到 1；
3. **Math.min/max**：保证数值不超过 1、不低于 0；最后一行把 0~1 变成"慢-快-慢"的转动角度（最大约 1.4 弧度 ≈ 80°）。门往南开（朝我们房间里），永远不会伸进 3 号展厅。
4. **碰撞（复合布尔）**：`canMoveTo` 里 `hitsDoor = blockedByDoor(下一步) && !blockedByDoor(上一帧的位置)`。
   - `blockedByDoor` 先算门板此刻的位置（铰链在 x=56，门板长 112，按当前角度用 cos/sin 算出门边），找门板上离访客最近的点，距离小于 17 就算撞上；再加上门两边两堆碎砖的方框。
   - 后半句 `!blockedByDoor(上一帧)`：如果访客**本来就站在**门板范围里（门转过来碰到他，或者从 3 号展厅一进门就落在那里），就允许他走出来，不会被卡死。

---

## 9. 哪些不是 AP CSA 内容（被问到时怎么说）

代码里有一些 **Processing 库**的调用，它们不是 AP CSA 考试内容，但可以这样解释：
- `pushMatrix / translate / rotateY / popMatrix`：先"挪到某个位置、转个角度"再画东西，画完回到原位；
- `PShape / createShape / shape(...)`：把很多三角形提前装进一个"形状"对象，之后一句话画出来（快）；
- `PShader`、`.glsl` 文件：让显卡上色的小程序（卡通风格、晚霞颜色）；
- `fill / emissive / tint / noLights / lights`：设置颜色和光照。
（注：2026-12-21 已将 `Room2_StudentTemplate.pde` 内全部 9 处三元运算符 `? :` 替换为标准 `if / else`。）

答法模板：
> "这部分是 Processing 的绘图库，不属于 AP CSA。我负责的逻辑部分（数据怎么存、什么时候画什么、碰撞和选择作品）都用的是 Unit 1-3 的知识：private 实例变量、构造器重载、if/else、复合布尔和循环。"

---

## 10. 快速自测（13 题）

1. 我们的类有几个构造器？它们是什么关系？（2 个；重载，1 参数版用 `this(engine, 1.15f)` 调用 2 参数版）
2. 为什么 `sunsetAmount` 是实例变量而不是 `display` 里的局部变量？（要跨帧记住，慢慢变化）
3. `getActivePainting` 在附近没有画时返回什么？（`null`）
4. `for (int xPos = 180; xPos <= 420; xPos += 80)` 执行几次？（4 次）
5. `canMoveTo(500, 0)` 返回什么？为什么？（false，撞东墙）
6. 比较两个 String 用什么？（`.equals`）
7. `this.westPainting != null && this.westPainting.isVisitorNear(...)` 为什么先判断 null？（短路求值，避免 NullPointerException）
8. `getNorthRightPainting()` 这种方法叫什么？（accessor / getter）
9. 为什么天空和草在构造器里建、不在 `display` 里建？（构造器只运行一次；display 每秒运行 50-60 次，每次重建会非常慢）
10. `viewWork` 为什么用 int 而不是存一个 Painting？（规则要求正好 4 个 Painting 字段；用编号 + if/else if 找到对应作品）
11. `private final float DOOR_Z = -560.0f;` 里的 `final` 是什么意思？为什么要这样写？（赋值后不能改；门的位置在三处用到，只写一次）
12. 为什么把画的宽度写成 `paintingWidth(work)` 方法，而不是在三个地方各写一次数字？（只改一处，画框尺寸和画永远一致）
13. `drawWrapped` 里 `rest.indexOf(" ")` 返回 -1 是什么意思？（剩下的字符串里已经没有空格，只剩最后一个词）
