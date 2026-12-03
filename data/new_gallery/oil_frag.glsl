// Team new Gallery() - oil-painting filter for Room 2's landscape.
// Applied with filter() right after the sky, land, grass and path are drawn
// and BEFORE the screens, paintings and statues, so only the scenery turns
// into soft paint strokes and the artworks stay sharp.
// Method: a smooth Kuwahara filter. Around each pixel, look at 4 overlapping
// square windows (up-left, up-right, down-left, down-right), take each
// window's average color and how much the colors inside it vary, and blend
// the averages, trusting the calm (low-variation) windows most. Flat areas
// become soft dabs of color while big edges stay in place, like brushwork.
#ifdef GL_ES
precision mediump float;
#endif

#define PROCESSING_TEXTURE_SHADER

uniform sampler2D texture;
uniform vec2 texOffset;     // size of one screen pixel in texture units
uniform float uSpacing;     // pixels between samples (bigger = bigger strokes)

varying vec4 vertColor;
varying vec4 vertTexCoord;

void window(vec2 uv, vec2 dir, vec2 step, out vec3 mean, out float spread) {
  vec3 sum = vec3(0.0);
  vec3 sumSq = vec3(0.0);
  for (int j = 0; j <= 4; j++) {
    for (int i = 0; i <= 4; i++) {
      vec3 c = texture2D(texture, uv + vec2(float(i) * dir.x, float(j) * dir.y) * step).rgb;
      sum += c;
      sumSq += c * c;
    }
  }
  mean = sum / 25.0;
  vec3 v = abs(sumSq / 25.0 - mean * mean);
  spread = v.r + v.g + v.b;
}

void main() {
  vec2 uv = vertTexCoord.st;
  vec2 step = texOffset * uSpacing;
  vec3 m0; vec3 m1; vec3 m2; vec3 m3;
  float s0; float s1; float s2; float s3;
  window(uv, vec2(-1.0, -1.0), step, m0, s0);
  window(uv, vec2( 1.0, -1.0), step, m1, s1);
  window(uv, vec2(-1.0,  1.0), step, m2, s2);
  window(uv, vec2( 1.0,  1.0), step, m3, s3);

  float w0 = 1.0 / (0.00002 + s0 * s0);
  float w1 = 1.0 / (0.00002 + s1 * s1);
  float w2 = 1.0 / (0.00002 + s2 * s2);
  float w3 = 1.0 / (0.00002 + s3 * s3);
  vec3 col = (m0 * w0 + m1 * w1 + m2 * w2 + m3 * w3) / (w0 + w1 + w2 + w3);
  gl_FragColor = vec4(col, 1.0) * vertColor;
}
