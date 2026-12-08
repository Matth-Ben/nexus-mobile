/// Table d'orientation du d12 : pour chaque résultat 1..12, la rotation qui
/// amène la face portant ce chiffre face à l'observateur, chiffre à
/// l'endroit — équivalent de `d20_orientation.dart` pour le dodécaèdre.
library;

import 'die_math.dart';
import 'die_orientation_support.dart';
import 'dodecahedron.dart';

abstract final class DodecahedronOrientation {
  /// Orientation d'arrivée pour chaque résultat ; index 0 inutilisé.
  static final List<Quat> table = buildOrientationTable(
    faceCount: Dodecahedron.faceCount,
    rights: Dodecahedron.rights,
    ups: Dodecahedron.ups,
    normals: Dodecahedron.normals,
    faceIndexOf: Dodecahedron.faceIndexOf,
  );

  /// Orientation d'arrivée du résultat [value] (1..12).
  static Quat forValue(int value) {
    assert(value >= 1 && value <= Dodecahedron.faceCount, 'valeur : $value');
    return table[value];
  }

  /// Centre de la face portant [value] une fois le dé posé.
  static Vec3 restCenter(int value) => restCenterFor(
    forValue(value),
    Dodecahedron.centers[Dodecahedron.faceIndexOf(value)],
  );
}
