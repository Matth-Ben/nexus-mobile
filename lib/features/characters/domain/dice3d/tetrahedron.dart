/// Tétraèdre régulier (d4) du dé animé : 4 sommets, 4 faces triangulaires,
/// repère de chaque face (centre, normale, « haut » du chiffre) et
/// numérotation — même patron que `icosahedron.dart`.
library;

import 'dart:math' as math;

import 'die_math.dart';

/// Géométrie du tétraèdre, calculée une fois (champs statiques). Rayon
/// circonscrit normalisé à 1.
abstract final class Tetrahedron {
  static const int vertexCount = 4;
  static const int faceCount = 4;

  /// 4 sommets : les 4 coins non adjacents d'un cube, normalisés. Dans un
  /// tétraèdre, toute paire de sommets est une arête (graphe complet K4).
  static final List<Vec3> vertices = List<Vec3>.unmodifiable([
    for (final v in const [
      Vec3(1, 1, 1),
      Vec3(1, -1, -1),
      Vec3(-1, 1, -1),
      Vec3(-1, -1, 1),
    ])
      v.normalized(),
  ]);

  /// Longueur d'une arête (toutes égales : tétraèdre régulier).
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

  /// 4 faces : triplets de sommets deux à deux voisins (ici, toute
  /// combinaison de 3 des 4 sommets), orientés pour que la normale pointe
  /// vers l'extérieur.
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

  /// Rapport rayon inscrit / rayon circonscrit : distance du centre d'une
  /// face à l'origine.
  static final double inradiusRatio = centers.first.length;

  /// Normale unitaire sortante de chaque face.
  static final List<Vec3> normals = List<Vec3>.unmodifiable([
    for (final c in centers) c.normalized(),
  ]);

  /// « Haut » du chiffre de chaque face : du centre vers le premier sommet
  /// de la face (dans le plan de la face, unitaire).
  static final List<Vec3> ups = List<Vec3>.unmodifiable([
    for (var i = 0; i < centers.length; i++)
      (vertices[faces[i][0]] - centers[i]).normalized(),
  ]);

  /// « Droite » du chiffre : `up × normale` (repère main droite).
  static final List<Vec3> rights = List<Vec3>.unmodifiable([
    for (var i = 0; i < centers.length; i++)
      ups[i].cross(normals[i]).normalized(),
  ]);

  /// Valeur (1..4) portée par chaque face, dans l'ordre où [faces] les a
  /// dérivées. Affectation cosmétique uniquement : contrairement aux autres
  /// dés, un tétraèdre n'a pas de face "opposée" (4 faces se touchent
  /// toutes deux à deux), donc pas de paire à faire sommer — décision DA du
  /// ticket "Dé 3D façon Baldur's Gate 3" : la numérotation centrée sur la
  /// face frontale ignore volontairement la convention de lecture par
  /// sommet d'un vrai d4, pour rester cohérente avec tous les autres dés.
  static final List<int> faceValues = List<int>.unmodifiable([
    for (var i = 0; i < faceCount; i++) i + 1,
  ]);

  /// Indice de la face portant [value] (1..4).
  static int faceIndexOf(int value) {
    assert(
      value >= 1 && value <= faceCount,
      'valeur hors 1..$faceCount : $value',
    );
    return faceValues.indexOf(value);
  }
}
