/// Octaèdre régulier (d8) du dé animé : 6 sommets, 8 faces triangulaires,
/// repère de chaque face (centre, normale, « haut » du chiffre) et
/// numérotation — même patron que `icosahedron.dart`.
library;

import 'dart:math' as math;

import 'die_math.dart';
import 'polyhedron_support.dart';

/// Géométrie de l'octaèdre, calculée une fois (champs statiques). Rayon
/// circonscrit normalisé à 1.
abstract final class Octahedron {
  static const int vertexCount = 6;
  static const int faceCount = 8;

  /// 6 sommets : ±1 sur chaque axe (déjà à distance 1 de l'origine).
  static final List<Vec3> vertices = List<Vec3>.unmodifiable([
    for (final v in const [
      Vec3(1, 0, 0),
      Vec3(-1, 0, 0),
      Vec3(0, 1, 0),
      Vec3(0, -1, 0),
      Vec3(0, 0, 1),
      Vec3(0, 0, -1),
    ])
      v.normalized(),
  ]);

  /// Longueur d'une arête (distance minimale entre deux sommets non
  /// antipodaux ; les paires antipodales, plus éloignées, ne sont pas des
  /// arêtes).
  static final double edgeLength = () {
    var best = double.infinity;
    for (var i = 0; i < vertices.length; i++) {
      for (var j = i + 1; j < vertices.length; j++) {
        best = math.min(best, (vertices[i] - vertices[j]).length);
      }
    }
    return best;
  }();

  static bool _isEdge(int i, int j) =>
      ((vertices[i] - vertices[j]).length - edgeLength).abs() < 1e-6;

  /// 8 faces : triplets de sommets deux à deux voisins, orientés pour que
  /// la normale pointe vers l'extérieur.
  static final List<List<int>> faces = () {
    final result = <List<int>>[];
    for (var a = 0; a < vertexCount; a++) {
      for (var b = a + 1; b < vertexCount; b++) {
        if (!_isEdge(a, b)) continue;
        for (var c = b + 1; c < vertexCount; c++) {
          if (!_isEdge(a, c) || !_isEdge(b, c)) continue;
          final va = vertices[a];
          final n = (vertices[b] - va).cross(vertices[c] - va);
          final centroid = (va + vertices[b] + vertices[c]).scaled(1 / 3);
          result.add(n.dot(centroid) > 0 ? [a, b, c] : [a, c, b]);
        }
      }
    }
    return List<List<int>>.unmodifiable([
      for (final f in result) List<int>.unmodifiable(f),
    ]);
  }();

  /// Centre (barycentre) de chaque face.
  static final List<Vec3> centers = List<Vec3>.unmodifiable([
    for (final f in faces)
      (vertices[f[0]] + vertices[f[1]] + vertices[f[2]]).scaled(1 / 3),
  ]);

  /// Rapport rayon inscrit / rayon circonscrit.
  static final double inradiusRatio = centers.first.length;

  /// Normale unitaire sortante de chaque face.
  static final List<Vec3> normals = List<Vec3>.unmodifiable([
    for (final c in centers) c.normalized(),
  ]);

  /// « Haut » du chiffre de chaque face : du centre vers le premier sommet
  /// de la face.
  static final List<Vec3> ups = List<Vec3>.unmodifiable([
    for (var i = 0; i < centers.length; i++)
      (vertices[faces[i][0]] - centers[i]).normalized(),
  ]);

  /// « Droite » du chiffre : `up × normale`.
  static final List<Vec3> rights = List<Vec3>.unmodifiable([
    for (var i = 0; i < centers.length; i++)
      ups[i].cross(normals[i]).normalized(),
  ]);

  /// Valeurs 1..8, faces opposées totalisant 9 (convention d'un d8 physique)
  /// — cosmétique uniquement, voir `Icosahedron.faceValues`.
  static final List<int> faceValues = assignOppositeFaceValues(
    normals: normals,
    sumTarget: 9,
  );

  /// Indice de la face portant [value] (1..8).
  static int faceIndexOf(int value) {
    assert(
      value >= 1 && value <= faceCount,
      'valeur hors 1..$faceCount : $value',
    );
    return faceValues.indexOf(value);
  }
}
