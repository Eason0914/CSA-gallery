// Editable metadata and shared display pieces for the six student exhibits.
class ExhibitInfo {
  private final String title;
  private final String artist;
  private final String medium;
  private final String asset;
  private final String preview;
  private final String form;
  private final String context;
  // Bilingual texts (teacher 2026-12-15): English left, Chinese right
  private final String titleEn;
  private final String titleZh;
  private final String descEn;
  private final String descZh;
  private PImage card;

  ExhibitInfo(String slot, String fallbackTitle) {
    File file = new File(dataPath("unwritten_atlas/" + slot + ".json"));
    if (!file.isFile()) {
      file = new File(dataPath(slot + ".json"));
    }
    JSONObject data = file.isFile() ? loadJSONObject(file) : new JSONObject();
    if (data == null) data = new JSONObject();
    titleEn = data.getString("titleEn", "");
    titleZh = data.getString("titleZh", "");
    descEn = data.getString("descEn", "");
    descZh = data.getString("descZh", "");
    if (!titleEn.isEmpty() && !titleZh.isEmpty()) {
      title = titleEn + " \u00b7 " + titleZh;
    } else {
      title = data.getString("title", fallbackTitle);
    }
    artist = data.getString("artist", "");
    medium = data.getString("yearAndMedium", "");
    asset = resolveAssetPath(data.getString("asset", ""));
    preview = resolveAssetPath(data.getString("preview", ""));
    String formText = data.getString("formAndContent", "");
    String contextText = data.getString("context", "");
    form = formText.isEmpty() ? "" : "形式与内容  " + formText;
    context = contextText.isEmpty() ? "" : "创作语境  " + contextText;
  }

  private String resolveAssetPath(String raw) {
    if (raw == null || raw.isEmpty()) return "";
    if ("VENUS_MARBLE".equalsIgnoreCase(raw) || "MEDICI_BUST".equalsIgnoreCase(raw)
        || "PORPHYRY_URN".equalsIgnoreCase(raw) || "URN".equalsIgnoreCase(raw)) {
      return raw;
    }
    File sub = new File(dataPath("unwritten_atlas/" + raw));
    return sub.isFile() ? "unwritten_atlas/" + raw : raw;
  }

  public String getTitle() { return title; }
  public String getArtist() { return artist; }
  public String getMedium() { return medium; }
  public String getAsset() { return asset; }
  public String getPreview() { return preview; }
  public String getForm() {
    return form.isEmpty() && context.isEmpty() ? "作品说明待补充。" : form;
  }
  public String getContext() { return context; }

  public boolean isBilingual() {
    return !descZh.isEmpty() || !descEn.isEmpty();
  }

  // Sign plate: title across the top, then English on the left and Chinese
  // on the right (one language fills the width if the other is missing)
  public PImage makePlacard(GalleryEngine engine, String status) {
    if (!isBilingual()) return makeChinesePlacard(engine, status);
    PGraphics sign = createGraphics(600, 600);
    sign.beginDraw();
    sign.background(242, 237, 219);
    sign.noStroke();
    sign.fill(31, 55, 43);
    sign.rect(0, 0, 600, 12);
    sign.textFont(engine.uiFont);
    sign.textAlign(LEFT, TOP);
    sign.textSize(16);
    sign.text(status, 26, 24);
    sign.textSize(25);
    sign.textLeading(30);
    sign.text(titleEn.isEmpty() ? title : titleEn, 26, 48, 548, 34);
    sign.text(titleZh, 26, 82, 548, 34);
    sign.textSize(14);
    sign.text(artist.isEmpty() ? medium : artist + "  /  " + medium, 26, 120, 548, 22);
    sign.rect(26, 146, 548, 2);
    sign.fill(43, 46, 36);
    if (!descEn.isEmpty() && !descZh.isEmpty()) {
      sign.textSize(14);
      sign.textLeading(19);
      sign.text(descEn, 26, 160, 262, 425);
      sign.stroke(31, 55, 43, 90);
      sign.line(300, 162, 300, 580);
      sign.noStroke();
      sign.textSize(15);
      sign.textLeading(22);
      sign.text(descZh, 314, 160, 262, 425);
    } else {
      sign.textSize(17);
      sign.textLeading(25);
      sign.text(descEn.isEmpty() ? descZh : descEn, 26, 160, 548, 425);
    }
    sign.endDraw();
    return sign.get();
  }

  // Large on-screen card (bottom left), same style as Room 2's: dark panel,
  // gold edge, title on top, English left and Chinese right. Made once.
  public PImage getCard(GalleryEngine engine) {
    if (!isBilingual()) return null;
    if (card != null) return card;
    int w = 900;
    boolean both = !descEn.isEmpty() && !descZh.isEmpty();
    float colW = both ? 404 : 840;
    PGraphics t = createGraphics(w, 700);
    t.beginDraw();
    t.clear();
    t.textFont(engine.uiFont);
    t.textAlign(LEFT, TOP);
    t.fill(204, 168, 76);
    t.textSize(13);
    t.text(artist.isEmpty() ? medium : artist + "  \u00b7  " + medium, 30, 18);
    t.fill(244, 236, 220);
    t.textSize(25);
    String head = titleEn.isEmpty() ? title : titleEn + "   \u300a" + titleZh + "\u300b";
    t.text(head, 30, 38);
    t.fill(204, 168, 76, 160);
    t.noStroke();
    t.rect(30, 80, w - 60, 1);
    t.textSize(14);
    float endEn = 94;
    float endZh = 94;
    if (!descEn.isEmpty()) {
      t.fill(222, 194, 128);
      t.text("Description", 30, 94);
      t.fill(232, 226, 214);
      t.textLeading(20);
      endEn = 116 + textHeight(t, descEn, colW, 20);
      t.text(descEn, 30, 116, colW, 560);
    }
    if (!descZh.isEmpty()) {
      float x = both ? w - 30 - colW : 30;
      t.fill(222, 194, 128);
      t.text("\u7b80\u4ecb", x, 94);
      t.fill(232, 226, 214);
      t.textLeading(21);
      endZh = 116 + textHeight(t, descZh, colW, 21);
      t.text(descZh, x, 116, colW, 560);
    }
    t.endDraw();
    int h = (int) max(endEn, endZh) + 40;
    PGraphics g = createGraphics(w, h);
    g.beginDraw();
    g.clear();
    g.noStroke();
    g.fill(24, 22, 20, 236);
    g.rect(0, 0, w, h, 10);
    g.fill(204, 168, 76);
    g.rect(0, 10, 4, h - 20);
    g.noFill();
    g.stroke(204, 168, 76, 150);
    g.rect(0.5f, 0.5f, w - 1, h - 1, 10);
    if (both) {
      g.stroke(204, 168, 76, 90);
      g.line(w * 0.5f, 94, w * 0.5f, h - 40);
    }
    g.noStroke();
    g.image(t, 0, 0);
    g.fill(170, 160, 140);
    g.textFont(engine.uiFont);
    g.textSize(12);
    g.textAlign(LEFT, TOP);
    g.text("[I] hide this card", 30, h - 26);
    g.endDraw();
    card = g.get();
    return card;
  }

  // Height of a text wrapped to width w (one line = leading), measured the
  // way Processing wraps a text box: by words, or by characters for Chinese
  private float textHeight(PGraphics t, String text, float w, float leading) {
    int lines = 0;
    String[] paragraphs = split(text, '\n');
    for (String para : paragraphs) {
      String line = "";
      lines++;
      for (int i = 0; i < para.length(); i++) {
        char c = para.charAt(i);
        String next = line + c;
        if (t.textWidth(next) > w) {
          lines++;
          if (c > 255) {
            line = "" + c;
          } else {
            int cut = line.lastIndexOf(' ');
            line = (cut >= 0 ? line.substring(cut + 1) : "") + c;
          }
        } else {
          line = next;
        }
      }
    }
    return lines * leading;
  }

  // The original Chinese-only sign (works without bilingual text yet)
  private PImage makeChinesePlacard(GalleryEngine engine, String status) {
    PGraphics sign = createGraphics(600, 600);
    sign.beginDraw();
    sign.background(242, 237, 219);
    sign.noStroke();
    sign.fill(31, 55, 43);
    sign.rect(0, 0, 600, 12);
    sign.textFont(engine.uiFont);
    sign.textAlign(LEFT, TOP);
    sign.textSize(20);
    sign.textLeading(26);
    sign.text(status, 29, 28, 542, 29);
    sign.textSize(31);
    sign.textLeading(37);
    sign.text(title, 29, 62, 542, 82);
    sign.textSize(19);
    sign.textLeading(24);
    String credit = artist.isEmpty() ? medium : artist + "  /  " + medium;
    sign.text(credit, 29, 149, 542, 48);
    sign.rect(29, 211, 542, 2);
    sign.fill(43, 46, 36);

    String body = getForm();
    if (!getContext().isEmpty()) body += "\n\n" + getContext();
    sign.textSize(21);
    sign.textLeading(29);
    sign.text(body, 29, 232, 542, 344);
    sign.endDraw();
    return sign.get();
  }
}
