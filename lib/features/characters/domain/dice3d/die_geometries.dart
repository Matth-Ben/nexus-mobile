/// Façades [DieGeometry] (sans état, `const`) pour les 6 formes de dé, et
/// [DieKind] : un type de dé physique (d4..d20), sa géométrie et sa table
/// d'orientation — le point d'entrée que la PR 2/2 (câblage du lancer de
/// dégâts) branchera sur un écran ; ici, exercé uniquement par des tests.
library;

import 'cube.dart';
import 'cube_orientation.dart';
import 'd20_orientation.dart';
import 'die_geometry.dart';
import 'die_math.dart';
import 'dodecahedron.dart';
import 'dodecahedron_orientation.dart';
import 'icosahedron.dart';
import 'octahedron.dart';
import 'octahedron_orientation.dart';
import 'pentagonal_trapezohedron.dart';
import 'pentagonal_trapezohedron_orientation.dart';
import 'tetrahedron.dart';
import 'tetrahedron_orientation.dart';

class TetrahedronGeometry implements DieGeometry {
  const TetrahedronGeometry();
  @override
  int get vertexCount => Tetrahedron.vertexCount;
  @override
  int get faceCount => Tetrahedron.faceCount;
  @override
  List<Vec3> get vertices => Tetrahedron.vertices;
  @override
  List<List<int>> get faces => Tetrahedron.faces;
  @override
  List<Vec3> get centers => Tetrahedron.centers;
  @override
  List<Vec3> get normals => Tetrahedron.normals;
  @override
  List<Vec3> get ups => Tetrahedron.ups;
  @override
  List<Vec3> get rights => Tetrahedron.rights;
  @override
  List<int> get faceValues => Tetrahedron.faceValues;
  @override
  int faceIndexOf(int value) => Tetrahedron.faceIndexOf(value);
}

class CubeGeometry implements DieGeometry {
  const CubeGeometry();
  @override
  int get vertexCount => Cube.vertexCount;
  @override
  int get faceCount => Cube.faceCount;
  @override
  List<Vec3> get vertices => Cube.vertices;
  @override
  List<List<int>> get faces => Cube.faces;
  @override
  List<Vec3> get centers => Cube.centers;
  @override
  List<Vec3> get normals => Cube.normals;
  @override
  List<Vec3> get ups => Cube.ups;
  @override
  List<Vec3> get rights => Cube.rights;
  @override
  List<int> get faceValues => Cube.faceValues;
  @override
  int faceIndexOf(int value) => Cube.faceIndexOf(value);
}

class OctahedronGeometry implements DieGeometry {
  const OctahedronGeometry();
  @override
  int get vertexCount => Octahedron.vertexCount;
  @override
  int get faceCount => Octahedron.faceCount;
  @override
  List<Vec3> get vertices => Octahedron.vertices;
  @override
  List<List<int>> get faces => Octahedron.faces;
  @override
  List<Vec3> get centers => Octahedron.centers;
  @override
  List<Vec3> get normals => Octahedron.normals;
  @override
  List<Vec3> get ups => Octahedron.ups;
  @override
  List<Vec3> get rights => Octahedron.rights;
  @override
  List<int> get faceValues => Octahedron.faceValues;
  @override
  int faceIndexOf(int value) => Octahedron.faceIndexOf(value);
}

class PentagonalTrapezohedronGeometry implements DieGeometry {
  const PentagonalTrapezohedronGeometry();
  @override
  int get vertexCount => PentagonalTrapezohedron.vertexCount;
  @override
  int get faceCount => PentagonalTrapezohedron.faceCount;
  @override
  List<Vec3> get vertices => PentagonalTrapezohedron.vertices;
  @override
  List<List<int>> get faces => PentagonalTrapezohedron.faces;
  @override
  List<Vec3> get centers => PentagonalTrapezohedron.centers;
  @override
  List<Vec3> get normals => PentagonalTrapezohedron.normals;
  @override
  List<Vec3> get ups => PentagonalTrapezohedron.ups;
  @override
  List<Vec3> get rights => PentagonalTrapezohedron.rights;
  @override
  List<int> get faceValues => PentagonalTrapezohedron.faceValues;
  @override
  int faceIndexOf(int value) => PentagonalTrapezohedron.faceIndexOf(value);
}

class DodecahedronGeometry implements DieGeometry {
  const DodecahedronGeometry();
  @override
  int get vertexCount => Dodecahedron.vertexCount;
  @override
  int get faceCount => Dodecahedron.faceCount;
  @override
  List<Vec3> get vertices => Dodecahedron.vertices;
  @override
  List<List<int>> get faces => Dodecahedron.faces;
  @override
  List<Vec3> get centers => Dodecahedron.centers;
  @override
  List<Vec3> get normals => Dodecahedron.normals;
  @override
  List<Vec3> get ups => Dodecahedron.ups;
  @override
  List<Vec3> get rights => Dodecahedron.rights;
  @override
  List<int> get faceValues => Dodecahedron.faceValues;
  @override
  int faceIndexOf(int value) => Dodecahedron.faceIndexOf(value);
}

class IcosahedronGeometry implements DieGeometry {
  const IcosahedronGeometry();
  @override
  int get vertexCount => Icosahedron.vertexCount;
  @override
  int get faceCount => Icosahedron.faceCount;
  @override
  List<Vec3> get vertices => Icosahedron.vertices;
  @override
  List<List<int>> get faces => Icosahedron.faces;
  @override
  List<Vec3> get centers => Icosahedron.centers;
  @override
  List<Vec3> get normals => Icosahedron.normals;
  @override
  List<Vec3> get ups => Icosahedron.ups;
  @override
  List<Vec3> get rights => Icosahedron.rights;
  @override
  List<int> get faceValues => Icosahedron.faceValues;
  @override
  int faceIndexOf(int value) => Icosahedron.faceIndexOf(value);
}

/// Un type de dé physique : nombre de faces, géométrie et table
/// d'orientation. Le d100 n'y figure pas : il se tire comme une paire de
/// [d10] (dizaines + unités) — voir `d100_tens_labels.dart`.
enum DieKind {
  d4(4),
  d6(6),
  d8(8),
  d10(10),
  d12(12),
  d20(20);

  const DieKind(this.sides);

  /// Nombre de faces (1 par valeur possible).
  final int sides;

  /// Type de dé physique à [sides] faces (ex. 8 -> [d8]) — point d'entrée
  /// du câblage d'un lancer de dégâts (ticket "Dé 3D façon Baldur's Gate
  /// 3", PR 2/2) : un d100 n'est jamais passé ici (paire de [d10], voir
  /// `d100_tens_labels.dart`), ni aucune valeur hors `{4, 6, 8, 10, 12, 20}`.
  static DieKind fromSides(int sides) =>
      values.firstWhere((kind) => kind.sides == sides);

  DieGeometry get geometry => switch (this) {
    DieKind.d4 => const TetrahedronGeometry(),
    DieKind.d6 => const CubeGeometry(),
    DieKind.d8 => const OctahedronGeometry(),
    DieKind.d10 => const PentagonalTrapezohedronGeometry(),
    DieKind.d12 => const DodecahedronGeometry(),
    DieKind.d20 => const IcosahedronGeometry(),
  };

  /// Orientation d'arrivée du résultat [value] (1..[sides]).
  Quat orientationForValue(int value) => switch (this) {
    DieKind.d4 => TetrahedronOrientation.forValue(value),
    DieKind.d6 => CubeOrientation.forValue(value),
    DieKind.d8 => OctahedronOrientation.forValue(value),
    DieKind.d10 => PentagonalTrapezohedronOrientation.forValue(value),
    DieKind.d12 => DodecahedronOrientation.forValue(value),
    DieKind.d20 => D20Orientation.forValue(value),
  };

  /// Centre de la face portant [value] une fois le dé posé.
  Vec3 restCenterForValue(int value) => switch (this) {
    DieKind.d4 => TetrahedronOrientation.restCenter(value),
    DieKind.d6 => CubeOrientation.restCenter(value),
    DieKind.d8 => OctahedronOrientation.restCenter(value),
    DieKind.d10 => PentagonalTrapezohedronOrientation.restCenter(value),
    DieKind.d12 => DodecahedronOrientation.restCenter(value),
    DieKind.d20 => D20Orientation.restCenter(value),
  };
}
