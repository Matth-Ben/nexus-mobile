// Texture procédurale du dé animé (P2b, étendue PR "Dé 3D : moteur de
// rendu"). Calculée ici, jamais de bitmap : grain ou points, en niveaux de
// gris, multipliée aux couleurs de sommets (ombrage Lambertien par paliers +
// reflet spéculaire approché, calculés côté Dart — voir `die_painter.dart`,
// `_fillFaces` — car `drawVertices` ne transmet qu'une couleur par sommet à
// un `FragmentProgram`, jamais la normale) via BlendMode.modulate.
//
// Ancrage à la face (et non à l'écran) : `drawVertices` ne transmet pas de
// coordonnées de texture par face à un `FragmentProgram` (pas d'UV par
// sommet), donc un vrai mappage 3D par face est hors de portée de ce
// pipeline. On suit à la place le spin apparent du dé à l'écran (rotation
// autour de l'axe caméra, calculée côté Dart à partir de l'axe X local
// projeté — `_updateShaderUniforms`) : c'est l'essentiel du mouvement
// perceptible en fin de lancer, quand le dé ralentit sa bascule et finit sur
// un petit spin résiduel, surtout visible sur les faces larges.

#version 460 core

#include <flutter/runtime_effect.glsl>

uniform float uTexture; // 0 = aucune, 1 = grain, 2 = points
uniform float uOpacity; // intensité 0..1
uniform float uRotationAngle; // spin apparent du dé à l'écran (radians)
uniform float uCenterX; // centre du dé, repère écran (px)
uniform float uCenterY;

out vec4 fragColor;

float hash(vec2 p) {
  return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void main() {
  vec2 p = FlutterFragCoord().xy;
  vec2 center = vec2(uCenterX, uCenterY);
  vec2 centered = p - center;
  float c = cos(-uRotationAngle);
  float s = sin(-uRotationAngle);
  vec2 anchored = vec2(
    c * centered.x - s * centered.y,
    s * centered.x + c * centered.y
  ) + center;

  float t = 0.0;
  if (uTexture > 1.5) {
    // Points : trame de 7 dp, disque plein de rayon ~1,3 dp.
    vec2 cell = fract(anchored / 7.0) - 0.5;
    t = 1.0 - step(0.19, length(cell));
  } else if (uTexture > 0.5) {
    // Grain : bruit par cellule de 2 dp.
    t = hash(floor(anchored / 2.0));
  }
  float shade = 1.0 - uOpacity * t;
  fragColor = vec4(shade, shade, shade, 1.0);
}
