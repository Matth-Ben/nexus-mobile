/// Construction générique d'une table d'orientation par forme (voir
/// `d20_orientation.dart` pour le détail commenté du d20, dont ce fichier
/// factorise la logique pour les 5 formes ajoutées) : amène, pour chaque
/// résultat, la face portant ce chiffre face à l'observateur, chiffre à
/// l'endroit, avec la même légère bascule de repos que le d20.
library;

import 'd20_orientation.dart' show kRestTiltRadians;
import 'die_math.dart';

/// Rotation sans inclinaison : normale de la face -> +Z, haut du chiffre ->
/// +Y, droite du chiffre -> +X.
Quat faceToCameraOrientation({
  required Vec3 right,
  required Vec3 up,
  required Vec3 normal,
}) => Quat.fromBasisToAxes(right, up, normal);

/// Table d'orientation 1..[faceCount] (index 0 inutilisé, comme
/// `D20Orientation.table`) : légère bascule [kRestTiltRadians] composée
/// après [faceToCameraOrientation] de la face portant chaque valeur.
List<Quat> buildOrientationTable({
  required int faceCount,
  required List<Vec3> rights,
  required List<Vec3> ups,
  required List<Vec3> normals,
  required int Function(int value) faceIndexOf,
}) {
  final tilt = Quat.fromAxisAngle(Vec3.unitX, kRestTiltRadians);
  return List<Quat>.unmodifiable([
    Quat.identity,
    for (var value = 1; value <= faceCount; value++)
      tilt *
          faceToCameraOrientation(
            right: rights[faceIndexOf(value)],
            up: ups[faceIndexOf(value)],
            normal: normals[faceIndexOf(value)],
          ),
  ]);
}

/// Centre de la face cible une fois le dé posé (repère de l'observateur).
Vec3 restCenterFor(Quat orientation, Vec3 center) => orientation.rotate(center);
