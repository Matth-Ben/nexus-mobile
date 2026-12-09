// Géométrie pure du d12 animé : dodécaèdre (dual de l'icosaèdre), table
// d'orientation 1..12, projection. Aucun moteur de rendu — même patron que
// `icosahedron_orientation_test.dart`.

import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/dice3d/d20_orientation.dart'
    show kOrientationToleranceRadians;
import 'package:personnages/features/characters/domain/dice3d/die_math.dart';
import 'package:personnages/features/characters/domain/dice3d/dodecahedron.dart';
import 'package:personnages/features/characters/domain/dice3d/dodecahedron_orientation.dart';

void main() {
  group('dodécaèdre', () {
    test('20 sommets, 12 faces pentagonales', () {
      expect(Dodecahedron.vertices, hasLength(20));
      expect(Dodecahedron.faces, hasLength(12));
      for (final f in Dodecahedron.faces) {
        expect(f.toSet(), hasLength(5));
      }
      for (final v in Dodecahedron.vertices) {
        expect(v.length, closeTo(1, 1e-9));
      }
    });

    test('chaque face est un pentagone plan aux 5 côtés égaux', () {
      for (final f in Dodecahedron.faces) {
        final pts = [for (final i in f) Dodecahedron.vertices[i]];
        final centroid = Vec3(
          pts.map((p) => p.x).reduce((a, b) => a + b) / 5,
          pts.map((p) => p.y).reduce((a, b) => a + b) / 5,
          pts.map((p) => p.z).reduce((a, b) => a + b) / 5,
        );
        final normal = Dodecahedron.normals[Dodecahedron.faces.indexOf(f)];
        for (final p in pts) {
          expect(normal.dot(p - centroid).abs(), lessThan(1e-6));
        }
        final sides = [
          for (var k = 0; k < 5; k++) (pts[(k + 1) % 5] - pts[k]).length,
        ];
        for (final s in sides) {
          expect(s, closeTo(sides.first, 1e-6));
        }
      }
    });

    test(
      'chaque sommet appartient à 3 faces, 30 arêtes (Euler : 20-30+12)',
      () {
        final perVertex = List<int>.filled(20, 0);
        final edges = <String>{};
        for (final f in Dodecahedron.faces) {
          final k = f.length;
          for (var i = 0; i < k; i++) {
            perVertex[f[i]]++;
            final a = f[i], b = f[(i + 1) % k];
            edges.add(a < b ? '$a-$b' : '$b-$a');
          }
        }
        expect(perVertex, everyElement(3));
        expect(edges, hasLength(30));
      },
    );

    test('normales sortantes unitaires, repère orthonormé main droite', () {
      for (var i = 0; i < Dodecahedron.faceCount; i++) {
        expect(Dodecahedron.normals[i].length, closeTo(1, 1e-9));
        expect(
          Dodecahedron.normals[i].dot(Dodecahedron.centers[i]),
          greaterThan(0),
        );
        final r = Dodecahedron.rights[i];
        final u = Dodecahedron.ups[i];
        final n = Dodecahedron.normals[i];
        expect(r.dot(u).abs(), lessThan(1e-6));
        expect(u.dot(n).abs(), lessThan(1e-6));
        expect(r.cross(u).dot(n), closeTo(1, 1e-6));
      }
    });

    test('numérotation : permutation de 1..12, faces opposées = 13', () {
      expect(Dodecahedron.faceValues.toSet(), {
        for (var v = 1; v <= 12; v++) v,
      });
      for (var i = 0; i < Dodecahedron.faceCount; i++) {
        final opposite = Dodecahedron.faceValues.indexOf(
          13 - Dodecahedron.faceValues[i],
        );
        expect(
          (Dodecahedron.normals[i] + Dodecahedron.normals[opposite]).length,
          closeTo(0, 1e-6),
        );
      }
    });
  });

  group('table d\'orientation 1..12', () {
    for (var value = 1; value <= 12; value++) {
      test(
        'résultat $value : face frontale à <= 15°, chiffre à l\'endroit',
        () {
          final q = DodecahedronOrientation.forValue(value);
          final face = Dodecahedron.faceIndexOf(value);
          expect(Dodecahedron.faceValues[face], value);
          expect(q.norm, closeTo(1, 1e-9));

          final normal = q.rotate(Dodecahedron.normals[face]);
          expect(
            normal.angleTo(Vec3.unitZ),
            lessThanOrEqualTo(kOrientationToleranceRadians),
          );
          final up = q.rotate(Dodecahedron.ups[face]);
          expect(
            up.angleTo(Vec3.unitY),
            lessThanOrEqualTo(kOrientationToleranceRadians),
          );
          expect(up.y, greaterThan(0.9));
          final right = q.rotate(Dodecahedron.rights[face]);
          expect(right.x, greaterThan(0.9));
        },
      );
    }

    test('la face cible est la plus tournée vers la caméra de toutes', () {
      for (var value = 1; value <= 12; value++) {
        final q = DodecahedronOrientation.forValue(value);
        final face = Dodecahedron.faceIndexOf(value);
        for (var f = 0; f < Dodecahedron.faceCount; f++) {
          if (f == face) continue;
          expect(
            q.rotate(Dodecahedron.normals[f]).z,
            lessThan(q.rotate(Dodecahedron.normals[face]).z),
          );
        }
      }
    });

    test('la face cible reste dans le disque du dé une fois projetée', () {
      for (var value = 1; value <= 12; value++) {
        final q = DodecahedronOrientation.forValue(value);
        for (final v in Dodecahedron.vertices) {
          final p = projectOrtho(q.rotate(v), cx: 0, cy: 0, radiusPx: 1);
          expect(math.sqrt(p.x * p.x + p.y * p.y), lessThanOrEqualTo(1 + 1e-9));
        }
      }
    });
  });
}
