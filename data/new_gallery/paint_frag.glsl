// Team new Gallery() - painted textures for Room 2 (pixel part):
// the cloud cards and the two painted mountain ranges.
// uMode 1 = cloud: the texture is painted in daytime colors from shadow
//           lavender (red = 176) to lit white (red = 255), so the red channel
//           says "how lit" a pixel is and is recolored for sunset.
// uMode 0 = mountains / ground: keep the painted colors, warm them at sunset.
// uMode 2 = land: vertex color times the (almost white) brush texture.
#ifdef GL_ES
precision mediump float;
#endif

uniform sampler2D texture;
uniform int uMode;
uniform float uSunset;   // 0 = day, 1 = sunset

varying vec4 vColor;
varying vec4 vTexCoord;

// Sunset grade for painted ground, land and mountains: dimmer, a little less
// colorful, slightly warm (same grade as the grass in toon_frag.glsl)
vec3 duskGrade(vec3 c) {
  float lum = dot(c, vec3(0.30, 0.59, 0.11));
  return mix(c, vec3(lum), 0.3) * vec3(0.86, 0.72, 0.68) + vec3(0.02, 0.0, 0.03);
}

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
    vec3 land = min(vColor.rgb * t.rgb * 1.08, vec3(1.0));
    col = mix(land, duskGrade(land), uSunset);
  } else {
    col = mix(t.rgb, duskGrade(t.rgb), uSunset);
  }
  gl_FragColor = vec4(col, t.a * vColor.a);
}
