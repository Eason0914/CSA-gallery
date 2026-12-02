// Team new Gallery() - painted cloud billboards for Room 2 (pixel part).
// The cloud texture is painted in daytime colors: shadow lavender (red = 176)
// up to lit white (red = 255). The red channel therefore says "how lit" a
// pixel is, and the shader recolors it for golden hour / sunset.
#ifdef GL_ES
precision mediump float;
#endif

uniform sampler2D texture;
uniform float uSunset;   // 0 = day, 1 = sunset

varying vec4 vColor;
varying vec4 vTexCoord;

void main() {
  vec4 t = texture2D(texture, vTexCoord.st);
  if (t.a < 0.01) {
    discard;
  }
  float lit = clamp((t.r - 0.69) / 0.31, 0.0, 1.0);
  vec3 litDay = vec3(1.0, 1.0, 0.99);
  vec3 shadowDay = vec3(0.69, 0.706, 0.87);
  vec3 litSunset = vec3(1.0, 0.80, 0.54);
  vec3 shadowSunset = vec3(0.64, 0.47, 0.72);
  vec3 dayColor = t.rgb;
  vec3 sunsetColor = mix(shadowSunset, litSunset, lit);
  vec3 col = mix(dayColor, sunsetColor, uSunset);
  gl_FragColor = vec4(col, t.a * vColor.a);
}
