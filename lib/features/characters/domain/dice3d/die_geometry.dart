/// Interface commune aux géométries de dé, indépendante du moteur de rendu :
/// permet à `DieSurfacePainter` (`presentation/widgets/dice/die_painter.dart`)
/// de dessiner n'importe laquelle des 6 formes (icosaèdre inclus) sans
/// connaître leurs détails de construction (triangles, carrés, cerf-volants,
/// pentagones). Chaque géométrie concrète (`Tetrahedron`, `Cube`,
/// `Octahedron`, `PentagonalTrapezohedron`, `Dodecahedron`, `Icosahedron`)
/// reste la source de vérité ; les classes de ce fichier n'en sont que des
/// façades sans état (`const`), un simple pont vers leurs champs statiques.
library;

import 'die_math.dart';

/// Faces de 3 (triangle), 4 (carré/cerf-volant) ou 5 (pentagone) sommets,
/// toujours en sens trigonométrique vu de l'extérieur (normale sortante).
abstract interface class DieGeometry {
  int get vertexCount;
  int get faceCount;
  List<Vec3> get vertices;
  List<List<int>> get faces;
  List<Vec3> get centers;
  List<Vec3> get normals;
  List<Vec3> get ups;
  List<Vec3> get rights;

  /// Valeur (1..faceCount) portée par chaque face — cosmétique uniquement,
  /// voir `Icosahedron.faceValues`.
  List<int> get faceValues;

  /// Indice de la face portant [value].
  int faceIndexOf(int value);
}
