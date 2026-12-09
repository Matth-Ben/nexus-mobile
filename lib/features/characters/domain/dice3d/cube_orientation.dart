/// Table d'orientation du d6 : pour chaque résultat 1..6, la rotation qui
/// amène la face portant ce chiffre face à l'observateur, chiffre à
/// l'endroit — équivalent de `d20_orientation.dart` pour le cube.
library;

import 'cube.dart';
import 'die_math.dart';
import 'die_orientation_support.dart';

abstract final class CubeOrientation {
  /// Orientation d'arrivée pour chaque résultat ; index 0 inutilisé.
  static final List<Quat> table = buildOrientationTable(
    faceCount: Cube.faceCount,
    rights: Cube.rights,
    ups: Cube.ups,
    normals: Cube.normals,
    faceIndexOf: Cube.faceIndexOf,
  );

  /// Orientation d'arrivée du résultat [value] (1..6).
  static Quat forValue(int value) {
    assert(value >= 1 && value <= Cube.faceCount, 'valeur : $value');
    return table[value];
  }

  /// Centre de la face portant [value] une fois le dé posé.
  static Vec3 restCenter(int value) =>
      restCenterFor(forValue(value), Cube.centers[Cube.faceIndexOf(value)]);
}
