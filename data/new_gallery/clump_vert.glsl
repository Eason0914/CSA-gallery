// Team new Gallery() - grass clump cards for Room 2 (vertex part).
// Every clump is ONE flat card that always turns to face the visitor (a
// "billboard"), so it never shows a thin edge. All 4 corners of a card are
// stored at the clump's root point; the "normal" slot carries how far each
// corner sits from the root: x = sideways, y = up. Here those offsets are
// applied in camera space, sideways = across the screen, up = the room's up
// direction (which also leans with the wind shear set in Processing).
// Pixel part: paint_frag.glsl, uMode 2 (cut-out + tint).
#define PROCESSING_TEXLIGHT_SHADER

uniform mat4 modelviewMatrix;
uniform mat4 projectionMatrix;
uniform mat4 texMatrix;

attribute vec4 position;
attribute vec4 color;
attribute vec3 normal;
attribute vec2 texCoord;

varying vec4 vColor;
varying vec4 vTexCoord;

void main() {
  vec4 eye = modelviewMatrix * position;
  vec3 up = (modelviewMatrix * vec4(0.0, -1.0, 0.0, 0.0)).xyz;
  vec3 side = normalize(cross(normalize(up), vec3(0.0, 0.0, 1.0)));
  eye.xyz += side * normal.x + up * normal.y;
  gl_Position = projectionMatrix * eye;
  vColor = color;
  vTexCoord = texMatrix * vec4(texCoord, 1.0, 1.0);
}
