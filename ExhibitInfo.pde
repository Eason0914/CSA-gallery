// Editable metadata and shared display pieces for the six student exhibits.
class ExhibitInfo {
  private final String title;
  private final String artist;
  private final String medium;
  private final String asset;
  private final String preview;
  private final String form;
  private final String context;

  ExhibitInfo(String slot, String fallbackTitle) {
    File file = new File(dataPath("unwritten_atlas/" + slot + ".json"));
    if (!file.isFile()) {
      file = new File(dataPath(slot + ".json"));
    }
    JSONObject data = file.isFile() ? loadJSONObject(file) : new JSONObject();
    if (data == null) data = new JSONObject();
    title = data.getString("title", fallbackTitle);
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

  public PImage makePlacard(GalleryEngine engine, String status) {
    PGraphics sign = createGraphics(600, 680);
    sign.beginDraw();
    // Transparent background so the white gallery wall (or white stand backing)
    // shows through the clear acrylic plate, matching Room 2's acrylic labels.
    sign.clear();
    sign.noStroke();
    sign.fill(78, 92, 82, 180);
    sign.rect(28, 22, 544, 4);
    sign.textFont(engine.uiFont);
    sign.textAlign(LEFT, TOP);
    sign.fill(74, 84, 78);
    sign.textSize(20);
    sign.textLeading(26);
    sign.text(status, 28, 38, 544, 30);
    sign.fill(28, 30, 34);
    sign.textSize(32);
    sign.textLeading(38);
    sign.text(title, 28, 72, 544, 84);
    sign.fill(66, 70, 72);
    sign.textSize(19);
    sign.textLeading(25);
    String credit = artist.isEmpty() ? medium : artist + "  /  " + medium;
    sign.text(credit, 28, 162, 544, 46);
    sign.fill(88, 98, 90, 140);
    sign.rect(28, 218, 544, 2);
    sign.fill(34, 36, 38);

    String body = getForm();
    if (!getContext().isEmpty()) body += "\n\n" + getContext();
    sign.textSize(21);
    sign.textLeading(30);
    sign.text(body, 28, 236, 544, 418);
    sign.endDraw();
    return sign.get();
  }
}
