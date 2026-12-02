// Team new Gallery() - comic / cel shading for Room 2 scenery (vertex part).
// Processing passes these attributes and matrices automatically.
#define PROCESSING_LIGHT_SHADER

uniform mat4 modelviewMatrix;
uniform mat4 transformMatrix;
uniform mat3 normalMatrix;

attribute vec4 position;
attribute vec4 color;
attribute vec3 normal;

varying vec4 vColor;
varying vec3 vNormal;     // room-space normal (rooms are only translated)
varying vec3 vEyeNormal;  // camera-space normal, for outline lines
varying vec3 vEyePos;     // camera-space position
varying vec3 vPos;        // room-space position

void main() {
  gl_Position = transformMatrix * position;
  vColor = color;
  vNormal = normal;
  vEyeNormal = normalize(normalMatrix * normal);
  vEyePos = vec3(modelviewMatrix * position);
  vPos = position.xyz;
}
