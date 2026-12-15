// Team new Gallery() - unified twilight dusk shading for Room 2 scenery (pixel part).
// uMode 0 = painted vertex colors (grass, ivy) with subtle dusk distance mist
// uMode 1 = soft cel/dusk shading for meadow boulders (no orange tint)
// uMode 2 = dusk sky dome (Unwritten Atlas twilight palette + optional [L] mood shift)
// uSunset (0 = Courtyard Dusk default, 1 = deeper/warmer twilight via [L])
#ifdef GL_ES
precision mediump float;
#endif

uniform int uMode;
uniform vec3 uSun;          // room-space direction TOWARD the dusk sun (y points down)
uniform float uUpWeight;    // 0 = shade by sun direction, 1 = shade by up/down
uniform float uLitBias;     // lower = more of the surface counts as lit
uniform vec3 uLightTint;
uniform vec3 uShadowTint;
uniform vec3 uInk;
uniform float uInkWidth;    // 0 = no outline
uniform float uSunset;

varying vec4 vColor;
varying vec3 vNormal;
varying vec3 vEyeNormal;
varying vec3 vEyePos;
varying vec3 vPos;

void main() {
  vec3 base = vColor.rgb;
  vec3 col = base;

  if (uMode == 1) {
    vec3 n = normalize(vNormal);
    float s = mix(dot(n, uSun), -n.y, uUpWeight);
    float lit = smoothstep(uLitBias - 0.08, uLitBias + 0.08, s);
    float highlight = smoothstep(0.65, 0.78, s);
    vec3 shadowC = base * uShadowTint;
    vec3 litC = min(base * uLightTint, vec3(1.0));
    col = mix(shadowC, litC, lit);
    col = mix(col, min(litC * 1.08 + 0.03, vec3(1.0)), highlight * 0.45);
    if (uInkWidth > 0.0) {
      vec3 toEye = normalize(-vEyePos);
      float rim = 1.0 - abs(dot(normalize(vEyeNormal), toEye));
      float ink = smoothstep(1.0 - uInkWidth, 1.0 - uInkWidth * 0.55, rim);
      col = mix(col, base * uInk, ink);
    }
  } else if (uMode == 2) {
    // Keep Unwritten Atlas twilight sky vertex colors; [L] gently deepens/warms dusk
    vec3 dir = normalize(vPos - vec3(0.0, 130.0, 0.0));
    float el = -dir.y;
    vec3 deeper = mix(vec3(0.92, 0.62, 0.46), vec3(0.32, 0.42, 0.56), smoothstep(0.0, 0.28, el));
    deeper = mix(deeper, vec3(0.10, 0.18, 0.29), smoothstep(0.28, 1.0, el));
    float glow = pow(max(dot(dir, uSun), 0.0), 10.0);
    deeper = min(deeper + glow * vec3(0.18, 0.11, 0.05), vec3(1.0));
    col = mix(base, deeper, uSunset * 0.65);
  }

  if (uMode == 1) {
    // Rocks stay cool twilight slate-gray
    col = mix(col, col * vec3(0.86, 0.85, 0.88), uSunset * 0.5);
  } else if (uMode != 2) {
    // Grass & ivy: subtle twilight mist on far slopes; [L] gently deepens mood
    float far = smoothstep(700.0, 1850.0, length(vPos.xz));
    vec3 mist = vec3(0.36, 0.42, 0.44);
    col = mix(col, mist, far * 0.14);
    float lum = dot(col, vec3(0.30, 0.59, 0.11));
    vec3 deeper = mix(col, vec3(lum), 0.18) * vec3(0.84, 0.78, 0.78);
    col = mix(col, deeper, uSunset * 0.45);
  }
  gl_FragColor = vec4(col, vColor.a);
}
