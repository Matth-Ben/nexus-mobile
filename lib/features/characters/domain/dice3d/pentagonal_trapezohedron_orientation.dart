/// Table d'orientation du d10 : pour chaque résultat 1..10, la rotation qui
/// amène la face portant ce chiffre face à l'observateur, chiffre à
/// l'endroit — équivalent de `d20_orientation.dart` pour le trapézoèdre
/// pentagonal. Réutilisée telle quelle par la face "dizaines" d'un d100
/// (voir `d100_tens_labels.dart`) : seul l'affichage du chiffre change,
/// jamais la géométrie ni l'orientation.
library;

import 'die_math.dart';
import 'die_orientation_support.dart';
import 'pentagonal_trapezohedron.dart';

abstract final class PentagonalTrapezohedronOrientation {
  /// Orientation d'arrivée pour chaque résultat ; index 0 inutilisé.
  static final List<Quat> table = buildOrientationTable(
    faceCount: PentagonalTrapezohedron.faceCount,
    rights: PentagonalTrapezohedron.rights,
    ups: PentagonalTrapezohedron.ups,
    normals: PentagonalTrapezohedron.normals,
    faceIndexOf: PentagonalTrapezohedron.faceIndexOf,
  );

  /// Orientation d'arrivée du résultat [value] (1..10).
  static Quat forValue(int value) {
    assert(
      value >= 1 && value <= PentagonalTrapezohedron.faceCount,
      'valeur : $value',
    );
    return table[value];
  }

  /// Centre de la face portant [value] une fois le dé posé.
  static Vec3 restCenter(int value) => restCenterFor(
    forValue(value),
    PentagonalTrapezohedron.centers[PentagonalTrapezohedron.faceIndexOf(value)],
  );
}
