/// Utilitaires partagés par les géométries de dé non triangulaires ou
/// construites par dualité (voir `cube.dart`, `pentagonal_trapezohedron.dart`,
/// `dodecahedron.dart`) : normale d'un polygone plan (formule de Newell,
/// valable aussi pour un triangle), correction de l'orientation (normale
/// sortante), numérotation par paires de faces opposées, et construction
/// d'un polyèdre dual à partir des faces d'un polyèdre source.
///
/// [Icosahedron]/[Tetrahedron]/[Octahedron] n'utilisent pas ce fichier pour
/// leurs faces triangulaires : ils dérivent les leurs par adjacence d'arêtes
/// (même patron que l'icosaèdre existant), mais réutilisent tout de même les
/// fonctions d'ici pour les étapes communes (centre, numérotation).
library;

import 'die_math.dart';

/// Centre (barycentre) d'une face : moyenne de ses sommets.
Vec3 faceCentroid(List<Vec3> vertices, List<int> face) {
  var sum = Vec3.zero;
  for (final i in face) {
    sum = sum + vertices[i];
  }
  return sum.scaled(1 / face.length);
}

/// Normale non normalisée d'un polygone plan et convexe (formule de Newell) :
/// robuste pour un triangle comme pour un quadrilatère/pentagone, sans
/// supposer un sommet "pivot" particulier.
Vec3 newellNormal(List<Vec3> vertices, List<int> face) {
  var nx = 0.0, ny = 0.0, nz = 0.0;
  final k = face.length;
  for (var i = 0; i < k; i++) {
    final a = vertices[face[i]];
    final b = vertices[face[(i + 1) % k]];
    nx += (a.y - b.y) * (a.z + b.z);
    ny += (a.z - b.z) * (a.x + b.x);
    nz += (a.x - b.x) * (a.y + b.y);
  }
  return Vec3(nx, ny, nz);
}

/// Renvoie [face] telle quelle si sa normale (Newell) pointe déjà vers
/// l'extérieur (produit scalaire positif avec le centre de la face), sinon
/// la renvoie inversée (ordre cyclique conservé, sens opposé).
List<int> orientOutward(List<int> face, List<Vec3> vertices) {
  final centroid = faceCentroid(vertices, face);
  final normal = newellNormal(vertices, face);
  if (normal.dot(centroid) >= 0) return List<int>.unmodifiable(face);
  return List<int>.unmodifiable(face.reversed);
}

/// Numérotation cosmétique par paires de faces opposées totalisant
/// [sumTarget] (ex. 7 pour un d6, 21 pour un d20) — même principe que
/// `Icosahedron.faceValues` : seul le tirage fait foi, jamais la face du
/// modèle. Ne s'applique qu'aux géométries centrosymétriques (chaque face a
/// une opposée exacte) ; lève sinon (voir le d4, numéroté autrement).
List<int> assignOppositeFaceValues({
  required List<Vec3> normals,
  required int sumTarget,
  double tolerance = 1e-6,
}) {
  final n = normals.length;
  final values = List<int>.filled(n, 0);
  var next = 1;
  for (var i = 0; i < n; i++) {
    if (values[i] != 0) continue;
    final opposite = _oppositeIndex(normals, i, tolerance);
    values[i] = next;
    values[opposite] = sumTarget - next;
    next++;
  }
  return List<int>.unmodifiable(values);
}

int _oppositeIndex(List<Vec3> normals, int face, double tolerance) {
  for (var j = 0; j < normals.length; j++) {
    if (j != face && (normals[j] + normals[face]).length < tolerance) return j;
  }
  throw StateError('Face opposée introuvable pour $face');
}

/// Faces (indices dans [faces]) qui touchent le sommet [vertex], ordonnées
/// cycliquement : deux faces consécutives de la liste renvoyée partagent une
/// arête (en plus de [vertex]). Sert à construire une géométrie duale (un
/// sommet source devient une face duale dont les sommets sont, dans cet
/// ordre, les faces source qui le touchaient) — voir `Cube` (dual de
/// [Octahedron]) et `Dodecahedron` (dual de `Icosahedron`).
List<int> facesAroundVertex(List<List<int>> faces, int vertex) {
  final localFaceIndex = <int>[];
  final prevOf = <int>[];
  final nextOf = <int>[];
  for (var fi = 0; fi < faces.length; fi++) {
    final f = faces[fi];
    final p = f.indexOf(vertex);
    if (p == -1) continue;
    final k = f.length;
    localFaceIndex.add(fi);
    prevOf.add(f[(p - 1 + k) % k]);
    nextOf.add(f[(p + 1) % k]);
  }
  final degree = localFaceIndex.length;
  if (degree == 0) {
    throw StateError('Aucune face ne touche le sommet $vertex');
  }
  final usedLocal = List<bool>.filled(degree, false);
  final order = <int>[0];
  usedLocal[0] = true;
  var seek = nextOf[0];
  while (order.length < degree) {
    var found = -1;
    for (var i = 0; i < degree; i++) {
      if (usedLocal[i]) continue;
      if (prevOf[i] == seek) {
        found = i;
        seek = nextOf[i];
        break;
      }
      if (nextOf[i] == seek) {
        found = i;
        seek = prevOf[i];
        break;
      }
    }
    if (found == -1) {
      throw StateError('Anneau de faces incomplet autour du sommet $vertex');
    }
    usedLocal[found] = true;
    order.add(found);
  }
  return [for (final local in order) localFaceIndex[local]];
}
