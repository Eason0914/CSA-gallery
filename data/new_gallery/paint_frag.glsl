// Team new Gallery() - painted textures for Room 2 (pixel part):
// the cloud cards and the two painted mountain ranges.
// uMode 1 = cloud: the texture is painted in daytime colors from shadow
//           lavender (red = 176) to lit white (red = 255), so the red channel
//           says "how lit" a pixel is and is recolored for sunset.
// uMode 0 = mountains / ground: keep the painted colors, warm them at sunset.
// uMode 2 = grass clumps: cut-out (clear pixels thrown away), gray picture
//           times the card's meadow color, warmed at sunset.
#ifdef GL_ES
precision mediump float;
#endif

uniform sampler2D texture;
uniform int uMode;
uniform float uSunset;   // 0 = day, 1 = sunset

varying vec4 vColor;
varying vec4 vTexCoord;

void main() {
  vec4 t = texture2D(texture, vTexCoord.st);
  if (t.a < 0.01) {
    discard;
  }
  vec3 col;
  if (uMode == 1) {
    float lit = clamp((t.r - 0.69) / 0.31, 0.0, 1.0);
    vec3 litSunset = vec3(1.0, 0.80, 0.54);
    vec3 shadowSunset = vec3(0.64, 0.47, 0.72);
    col = mix(t.rgb, mix(shadowSunset, litSunset, lit), uSunset);
  } else if (uMode == 2) {
    if (t.a < 0.5) {
      discard;
    }
    vec3 c = t.rgb * vColor.rgb;
    vec3 golden = c * vec3(1.06, 0.80, 0.74) + vec3(0.06, 0.0, 0.08);
    gl_FragColor = vec4(mix(c, golden, uSunset), 1.0);
    return;
  } else {
    vec3 golden = t.rgb * vec3(1.06, 0.80, 0.74) + vec3(0.06, 0.0, 0.08);
    col = mix(t.rgb, golden, uSunset);
  }
  gl_FragColor = vec4(col, t.a * vColor.a);
}
