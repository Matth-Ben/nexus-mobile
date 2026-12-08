/// Table d'orientation du d8 : pour chaque résultat 1..8, la rotation qui
/// amène la face portant ce chiffre face à l'observateur, chiffre à
/// l'endroit — équivalent de `d20_orientation.dart` pour l'octaèdre.
library;

import 'die_math.dart';
import 'die_orientation_support.dart';
import 'octahedron.dart';

abstract final class OctahedronOrientation {
  /// Orientation d'arrivée pour chaque résultat ; index 0 inutilisé.
  static final List<Quat> table = buildOrientationTable(
    faceCount: Octahedron.faceCount,
    rights: Octahedron.rights,
    ups: Octahedron.ups,
    normals: Octahedron.normals,
    faceIndexOf: Octahedron.faceIndexOf,
  );

  /// Orientation d'arrivée du résultat [value] (1..8).
  static Quat forValue(int value) {
    assert(value >= 1 && value <= Octahedron.faceCount, 'valeur : $value');
    return table[value];
  }

  /// Centre de la face portant [value] une fois le dé posé.
  static Vec3 restCenter(int value) => restCenterFor(
    forValue(value),
    Octahedron.centers[Octahedron.faceIndexOf(value)],
  );
}
