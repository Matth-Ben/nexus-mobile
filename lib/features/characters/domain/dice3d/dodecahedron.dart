/// Dodécaèdre régulier (d12) du dé animé, construit comme le dual de
/// [Icosahedron] : un sommet du dodécaèdre par face de l'icosaèdre (sa
/// normale, déjà unitaire), une face du dodécaèdre par sommet de l'icosaèdre
/// (l'anneau cyclique de ses 5 faces adjacentes) — évite de ressaisir à la
/// main les coordonnées/combinatoire d'un second solide de Platon,
/// redondantes avec celles, déjà dérivées et testées, de l'icosaèdre.
library;

import 'die_math.dart';
import 'icosahedron.dart';
import 'polyhedron_support.dart';

/// Géométrie du dodécaèdre, calculée une fois (champs statiques). Rayon
/// circonscrit normalisé à 1 (hérité : les normales de l'icosaèdre sont déjà
/// unitaires). Faces pentagonales : remplissage en éventail de 3 triangles,
/// arêtes limitées au contour (5 côtés), jamais les diagonales de
/// triangulation — voir `die_painter.dart`.
abstract final class Dodecahedron {
  static const int vertexCount = 20;
  static const int faceCount = 12;

  /// Un sommet du dodécaèdre par face de l'icosaèdre (dualité) : déjà
  /// unitaire (normale de l'icosaèdre).
  static final List<Vec3> vertices = Icosahedron.normals;

  /// Une face du dodécaèdre (5 sommets, ordre cyclique) par sommet de
  /// l'icosaèdre.
  static final List<List<int>> faces = List<List<int>>.unmodifiable([
    for (var v = 0; v < Icosahedron.vertexCount; v++)
      orientOutward(facesAroundVertex(Icosahedron.faces, v), vertices),
  ]);

  /// Centre (barycentre) de chaque face.
  static final List<Vec3> centers = List<Vec3>.unmodifiable([
    for (final f in faces) faceCentroid(vertices, f),
  ]);

  /// Rapport rayon inscrit / rayon circonscrit.
  static final double inradiusRatio = centers.first.length;

  /// Normale unitaire sortante de chaque face (Newell : plus robuste qu'un
  /// simple produit vectoriel de 2 arêtes pour un pentagone).
  static final List<Vec3> normals = List<Vec3>.unmodifiable([
    for (final f in faces) newellNormal(vertices, f).normalized(),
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

  /// Valeurs 1..12, faces opposées totalisant 13 (convention d'un d12
  /// physique) — cosmétique uniquement, voir `Icosahedron.faceValues`.
  static final List<int> faceValues = assignOppositeFaceValues(
    normals: normals,
    sumTarget: 13,
  );

  /// Indice de la face portant [value] (1..12).
  static int faceIndexOf(int value) {
    assert(
      value >= 1 && value <= faceCount,
      'valeur hors 1..$faceCount : $value',
    );
    return faceValues.indexOf(value);
  }
}
