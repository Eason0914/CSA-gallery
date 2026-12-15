// Team new Gallery() - painted textures for Room 2 (pixel part):
// meadow ground, 3D twilight hills, and distant dusk ridges.
// uMode 0 = mountains / ground: keep painted dusk colors, gently deepen on [L]
// uMode 1 = soft dusk tint (reserved)
// uMode 2 = land: vertex color times the (almost white) brush texture.
#ifdef GL_ES
precision mediump float;
#endif

uniform sampler2D texture;
uniform int uMode;
uniform float uSunset;   // 0 = Courtyard Dusk default, 1 = deeper twilight via [L]

varying vec4 vColor;
varying vec4 vTexCoord;

vec3 deeperDusk(vec3 c) {
  float lum = dot(c, vec3(0.30, 0.59, 0.11));
  return mix(c, vec3(lum), 0.18) * vec3(0.84, 0.78, 0.78);
}

void main() {
  vec4 t = texture2D(texture, vTexCoord.st);
  if (t.a < 0.01) {
    discard;
  }
  vec3 col;
  if (uMode == 1) {
    col = mix(t.rgb, deeperDusk(t.rgb), uSunset * 0.45);
  } else if (uMode == 2) {
    vec3 land = min(vColor.rgb * t.rgb * 1.04, vec3(1.0));
    col = mix(land, deeperDusk(land), uSunset * 0.45);
  } else {
    col = mix(t.rgb, deeperDusk(t.rgb), uSunset * 0.45);
  }
  gl_FragColor = vec4(col, t.a * vColor.a);
}
