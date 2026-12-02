// Team new Gallery() - painted textures (clouds, mountain ranges) for Room 2 (vertex part).
#define PROCESSING_TEXTURE_SHADER

uniform mat4 transformMatrix;
uniform mat4 texMatrix;

attribute vec4 position;
attribute vec4 color;
attribute vec2 texCoord;

varying vec4 vColor;
varying vec4 vTexCoord;

void main() {
  gl_Position = transformMatrix * position;
  vColor = color;
  vTexCoord = texMatrix * vec4(texCoord, 1.0, 1.0);
}
