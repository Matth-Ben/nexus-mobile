// Géométrie pure du d10 animé : trapézoèdre pentagonal, table d'orientation
// 1..10, projection. Aucun moteur de rendu — même patron que
// `icosahedron_orientation_test.dart`.

import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/dice3d/d20_orientation.dart'
    show kOrientationToleranceRadians;
import 'package:personnages/features/characters/domain/dice3d/die_math.dart';
import 'package:personnages/features/characters/domain/dice3d/pentagonal_trapezohedron.dart';
import 'package:personnages/features/characters/domain/dice3d/pentagonal_trapezohedron_orientation.dart';

void main() {
  group('trapézoèdre pentagonal', () {
    test('12 sommets, 10 faces en cerf-volant (4 sommets)', () {
      expect(PentagonalTrapezohedron.vertices, hasLength(12));
      expect(PentagonalTrapezohedron.faces, hasLength(10));
      for (final f in PentagonalTrapezohedron.faces) {
        expect(f.toSet(), hasLength(4));
      }
    });

    test('rayon circonscrit : au moins l\'anneau d\'équateur exactement sur '
        'la sphère unité', () {
      var maxLength = 0.0;
      for (final v in PentagonalTrapezohedron.vertices) {
        expect(v.length, lessThanOrEqualTo(1 + 1e-9));
        maxLength = math.max(maxLength, v.length);
      }
      expect(maxLength, closeTo(1, 1e-9));
    });

    test('chaque face est un quadrilatère plan en forme de cerf-volant '
        '(2 paires de côtés adjacents égaux, de part et d\'autre du pôle)', () {
      for (final f in PentagonalTrapezohedron.faces) {
        final pts = [for (final i in f) PentagonalTrapezohedron.vertices[i]];
        final n = (pts[1] - pts[0]).cross(pts[2] - pts[0]);
        expect(n.dot(pts[3] - pts[0]).abs(), lessThan(1e-6));
        final sides = [
          for (var k = 0; k < 4; k++) (pts[(k + 1) % 4] - pts[k]).length,
        ];
        // `orientOutward` peut avoir inversé l'ordre cyclique : on repère la
        // position réelle du pôle plutôt que de supposer l'indice 0.
        var poleIdx = f.indexOf(PentagonalTrapezohedron.topPole);
        if (poleIdx == -1) {
          poleIdx = f.indexOf(PentagonalTrapezohedron.bottomPole);
        }
        expect(poleIdx, isNot(-1));
        // Les 2 côtés touchant le pôle sont égaux, tout comme les 2 côtés
        // touchant le sommet opposé (2 crans plus loin dans le cycle de 4).
        expect(sides[(poleIdx - 1 + 4) % 4], closeTo(sides[poleIdx], 1e-6));
        final farOpposite = (poleIdx + 2) % 4;
        expect(
          sides[(farOpposite - 1 + 4) % 4],
          closeTo(sides[farOpposite], 1e-6),
        );
      }
    });

    test('Euler : 12 sommets - 20 arêtes + 10 faces = 2', () {
      final edges = <String>{};
      for (final f in PentagonalTrapezohedron.faces) {
        final k = f.length;
        for (var i = 0; i < k; i++) {
          final a = f[i], b = f[(i + 1) % k];
          edges.add(a < b ? '$a-$b' : '$b-$a');
        }
      }
      expect(edges, hasLength(20));
      expect(12 - edges.length + PentagonalTrapezohedron.faces.length, 2);
    });

    test('normales sortantes unitaires, repère orthonormé main droite', () {
      for (var i = 0; i < PentagonalTrapezohedron.faceCount; i++) {
        expect(PentagonalTrapezohedron.normals[i].length, closeTo(1, 1e-9));
        expect(
          PentagonalTrapezohedron.normals[i].dot(
            PentagonalTrapezohedron.centers[i],
          ),
          greaterThan(0),
        );
        final r = PentagonalTrapezohedron.rights[i];
        final u = PentagonalTrapezohedron.ups[i];
        final n = PentagonalTrapezohedron.normals[i];
        expect(r.dot(u).abs(), lessThan(1e-6));
        expect(u.dot(n).abs(), lessThan(1e-6));
        expect(r.cross(u).dot(n), closeTo(1, 1e-6));
      }
    });

    test('numérotation : permutation de 1..10, faces opposées = 11', () {
      expect(PentagonalTrapezohedron.faceValues.toSet(), {
        for (var v = 1; v <= 10; v++) v,
      });
      for (var i = 0; i < PentagonalTrapezohedron.faceCount; i++) {
        final opposite = PentagonalTrapezohedron.faceValues.indexOf(
          11 - PentagonalTrapezohedron.faceValues[i],
        );
        expect(
          (PentagonalTrapezohedron.normals[i] +
                  PentagonalTrapezohedron.normals[opposite])
              .length,
          closeTo(0, 1e-6),
        );
      }
    });
  });

  group('table d\'orientation 1..10', () {
    for (var value = 1; value <= 10; value++) {
      test(
        'résultat $value : face frontale à <= 15°, chiffre à l\'endroit',
        () {
          final q = PentagonalTrapezohedronOrientation.forValue(value);
          final face = PentagonalTrapezohedron.faceIndexOf(value);
          expect(PentagonalTrapezohedron.faceValues[face], value);
          expect(q.norm, closeTo(1, 1e-9));

          final normal = q.rotate(PentagonalTrapezohedron.normals[face]);
          expect(
            normal.angleTo(Vec3.unitZ),
            lessThanOrEqualTo(kOrientationToleranceRadians),
          );
          final up = q.rotate(PentagonalTrapezohedron.ups[face]);
          expect(
            up.angleTo(Vec3.unitY),
            lessThanOrEqualTo(kOrientationToleranceRadians),
          );
          expect(up.y, greaterThan(0.9));
          final right = q.rotate(PentagonalTrapezohedron.rights[face]);
          expect(right.x, greaterThan(0.9));
        },
      );
    }

    test('la face cible est la plus tournée vers la caméra de toutes', () {
      for (var value = 1; value <= 10; value++) {
        final q = PentagonalTrapezohedronOrientation.forValue(value);
        final face = PentagonalTrapezohedron.faceIndexOf(value);
        for (var f = 0; f < PentagonalTrapezohedron.faceCount; f++) {
          if (f == face) continue;
          expect(
            q.rotate(PentagonalTrapezohedron.normals[f]).z,
            lessThan(q.rotate(PentagonalTrapezohedron.normals[face]).z),
          );
        }
      }
    });

    test('la face cible reste dans le disque du dé une fois projetée', () {
      for (var value = 1; value <= 10; value++) {
        final q = PentagonalTrapezohedronOrientation.forValue(value);
        for (final v in PentagonalTrapezohedron.vertices) {
          final p = projectOrtho(q.rotate(v), cx: 0, cy: 0, radiusPx: 1);
          expect(math.sqrt(p.x * p.x + p.y * p.y), lessThanOrEqualTo(1 + 1e-9));
        }
      }
    });
  });
}
