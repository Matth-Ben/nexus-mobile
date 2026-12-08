/// Table d'orientation du d4 : pour chaque résultat 1..4, la rotation qui
/// amène la face portant ce chiffre face à l'observateur, chiffre à
/// l'endroit — équivalent de `d20_orientation.dart` pour le tétraèdre.
library;

import 'die_math.dart';
import 'die_orientation_support.dart';
import 'tetrahedron.dart';

abstract final class TetrahedronOrientation {
  /// Orientation d'arrivée pour chaque résultat ; index 0 inutilisé.
  static final List<Quat> table = buildOrientationTable(
    faceCount: Tetrahedron.faceCount,
    rights: Tetrahedron.rights,
    ups: Tetrahedron.ups,
    normals: Tetrahedron.normals,
    faceIndexOf: Tetrahedron.faceIndexOf,
  );

  /// Orientation d'arrivée du résultat [value] (1..4).
  static Quat forValue(int value) {
    assert(value >= 1 && value <= Tetrahedron.faceCount, 'valeur : $value');
    return table[value];
  }

  /// Centre de la face portant [value] une fois le dé posé.
  static Vec3 restCenter(int value) => restCenterFor(
    forValue(value),
    Tetrahedron.centers[Tetrahedron.faceIndexOf(value)],
  );
}
