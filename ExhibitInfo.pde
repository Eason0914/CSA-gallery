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
