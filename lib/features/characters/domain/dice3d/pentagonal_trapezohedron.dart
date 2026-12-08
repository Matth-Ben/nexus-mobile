/// Trapézoèdre pentagonal (d10) du dé animé : 12 sommets (2 pôles + 10
/// sommets d'équateur en zigzag), 10 faces en cerf-volant (quadrilatères),
/// chacune touchant un seul pôle — forme standard d'un d10 physique.
///
/// Rayon circonscrit normalisé à 1 : les sommets d'équateur sont exactement
/// dessus, les pôles légèrement en-deçà (ce solide n'est pas un polyèdre
/// régulier : il n'a pas, contrairement à l'icosaèdre, une unique sphère
/// circonscrite passant par tous les sommets).
library;

import 'dart:math' as math;

import 'die_math.dart';
import 'polyhedron_support.dart';

/// Géométrie du trapézoèdre pentagonal, calculée une fois (champs
/// statiques). Faces en cerf-volant : remplissage en éventail de 2
/// triangles, arêtes limitées au contour (4 côtés), jamais la diagonale de
/// triangulation — voir `die_painter.dart`.
abstract final class PentagonalTrapezohedron {
  static const int vertexCount = 12;
  static const int faceCount = 10;
  static const int _n = 5;

  /// Index des deux pôles dans [vertices].
  static const int topPole = 0;
  static const int bottomPole = 1;

  /// 36°, demi-pas du pentagone (écart angulaire entre un sommet du haut et
  /// le sommet du bas qui le suit).
  static final double _step = math.pi / _n;

  /// Rapport hauteur du pôle / demi-écart vertical de l'anneau d'équateur,
  /// déterminé par la contrainte de planéité d'une face (le cerf-volant
  /// [pôle, 3 sommets d'équateur consécutifs] doit être plan) : calculé une
  /// fois via le produit vectoriel de deux arêtes de la face et la condition
  /// de coplanarité du pôle, jamais une constante devinée.
  static final double _poleToRingRatio = () {
    const r = 1.0, c = 1.0;
    final u0 = Vec3(r, 0, c);
    final l0 = Vec3(r * math.cos(_step), r * math.sin(_step), -c);
    final u1 = Vec3(r * math.cos(2 * _step), r * math.sin(2 * _step), c);
    final a = u1 - u0;
    final b = l0 - u0;
    final n = a.cross(b);
    // Plan de la face : (T - u0)·n = 0 avec T = (0, 0, h) (ici c = 1).
    return c + n.x / n.z;
  }();

  /// 12 sommets bruts (rayon d'équateur 1, pôle à la même hauteur que ce
  /// rayon — choix esthétique, pas une contrainte physique), puis
  /// normalisation par le rayon circonscrit réel (le plus grand des deux).
  static final List<Vec3> vertices = () {
    const ringRadius = 1.0;
    const poleHeight = 1.0;
    final ringHalfHeight = poleHeight / _poleToRingRatio;
    final raw = <Vec3>[
      const Vec3(0, 0, poleHeight),
      const Vec3(0, 0, -poleHeight),
    ];
    for (var j = 0; j < 2 * _n; j++) {
      final angle = j * _step;
      final z = j.isEven ? ringHalfHeight : -ringHalfHeight;
      raw.add(
        Vec3(ringRadius * math.cos(angle), ringRadius * math.sin(angle), z),
      );
    }
    var maxRadius = 0.0;
    for (final v in raw) {
      maxRadius = math.max(maxRadius, v.length);
    }
    return List<Vec3>.unmodifiable([
      for (final v in raw) v.scaled(1 / maxRadius),
    ]);
  }();

  /// Sommet d'équateur d'indice [j] (modulo 10) dans [vertices].
  static int _equator(int j) => 2 + (j % (2 * _n));

  /// 10 faces : 5 touchant le pôle haut (pôle + 3 sommets d'équateur
  /// consécutifs commençant par un sommet haut), 5 touchant le pôle bas
  /// (symétrique, décalé d'un sommet). Orientées vers l'extérieur.
  static final List<List<int>> faces = () {
    final result = <List<int>>[];
    for (var k = 0; k < _n; k++) {
      result.add(
        orientOutward([
          topPole,
          _equator(2 * k),
          _equator(2 * k + 1),
          _equator(2 * k + 2),
        ], vertices),
      );
    }
    for (var k = 0; k < _n; k++) {
      result.add(
        orientOutward([
          bottomPole,
          _equator(2 * k + 1),
          _equator(2 * k + 2),
          _equator(2 * k + 3),
        ], vertices),
      );
    }
    return List<List<int>>.unmodifiable(result);
  }();

  /// Centre (barycentre) de chaque face.
  static final List<Vec3> centers = List<Vec3>.unmodifiable([
    for (final f in faces) faceCentroid(vertices, f),
  ]);

  /// Normale unitaire sortante de chaque face (Newell : plus robuste qu'un
  /// simple produit vectoriel de 2 arêtes pour un quadrilatère).
  static final List<Vec3> normals = List<Vec3>.unmodifiable([
    for (final f in faces) newellNormal(vertices, f).normalized(),
  ]);

  /// Position du pôle dans la liste (possiblement inversée par
  /// [orientOutward]) d'une face.
  static int _poleIndexIn(List<int> face) {
    final top = face.indexOf(topPole);
    return top != -1 ? top : face.indexOf(bottomPole);
  }

  /// « Haut » du chiffre : axe long du cerf-volant (pôle -> sommet opposé,
  /// 2 crans plus loin dans le cycle de 4 — invariant par inversion de
  /// sens), pas `centre -> premier sommet` (trop proche de l'axe court
  /// ici) — décision DA du ticket "Dé 3D façon Baldur's Gate 3".
  static final List<Vec3> ups = List<Vec3>.unmodifiable([
    for (final f in faces)
      (vertices[f[(_poleIndexIn(f) + 2) % 4]] - vertices[f[_poleIndexIn(f)]])
          .normalized(),
  ]);

  /// « Droite » du chiffre : `up × normale`.
  static final List<Vec3> rights = List<Vec3>.unmodifiable([
    for (var i = 0; i < centers.length; i++)
      ups[i].cross(normals[i]).normalized(),
  ]);

  /// Valeurs 1..10 (jamais 0..9 : la face "10" affiche "10" en toutes
  /// lettres, jamais "0" — voir `DieNumberBadge`/le badge appelant), faces
  /// opposées totalisant 11 — cosmétique uniquement, voir
  /// `Icosahedron.faceValues`.
  static final List<int> faceValues = assignOppositeFaceValues(
    normals: normals,
    sumTarget: 11,
  );

  /// Indice de la face portant [value] (1..10).
  static int faceIndexOf(int value) {
    assert(
      value >= 1 && value <= faceCount,
      'valeur hors 1..$faceCount : $value',
    );
    return faceValues.indexOf(value);
  }
}
