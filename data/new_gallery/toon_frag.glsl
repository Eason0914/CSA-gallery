// Team new Gallery() - comic / cel shading for Room 2 scenery (pixel part).
// uMode 0 = keep the painted vertex colors (grass, ground, land)
// uMode 1 = comic shading: hard light/shadow edge, small highlight, ink outline
// uMode 2 = sky: daytime vertex colors blended into a sunset gradient
// uSunset (0 = day, 1 = sunset) warms everything like golden hour.
#ifdef GL_ES
precision mediump float;
#endif

uniform int uMode;
uniform vec3 uSun;          // room-space direction TOWARD the sun (y points down)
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
    float lit = smoothstep(uLitBias - 0.03, uLitBias + 0.03, s);
    float highlight = smoothstep(0.62, 0.68, s);
    vec3 shadowC = base * uShadowTint;
    vec3 litC = min(base * uLightTint, vec3(1.0));
    col = mix(shadowC, litC, lit);
    col = mix(col, min(litC * 1.12 + 0.04, vec3(1.0)), highlight * 0.7);
    if (uInkWidth > 0.0) {
      vec3 toEye = normalize(-vEyePos);
      float rim = 1.0 - abs(dot(normalize(vEyeNormal), toEye));
      float ink = smoothstep(1.0 - uInkWidth, 1.0 - uInkWidth * 0.55, rim);
      col = mix(col, base * uInk, ink);
    }
  } else if (uMode == 2) {
    vec3 dir = normalize(vPos - vec3(0.0, 130.0, 0.0));
    float el = -dir.y;
    vec3 dusk = mix(vec3(1.0, 0.72, 0.52), vec3(0.86, 0.62, 0.78), smoothstep(0.02, 0.3, el));
    dusk = mix(dusk, vec3(0.42, 0.40, 0.72), smoothstep(0.3, 1.2, el));
    float glow = pow(max(dot(dir, uSun), 0.0), 8.0);
    dusk = min(dusk + glow * vec3(0.4, 0.25, 0.06), vec3(1.0));
    col = mix(base, dusk, uSunset);
  }

  if (uMode != 2) {
    vec3 golden = col * vec3(1.06, 0.80, 0.72) + vec3(0.05, 0.0, 0.07);
    col = mix(col, golden, uSunset);
  }
  gl_FragColor = vec4(col, vColor.a);
}
