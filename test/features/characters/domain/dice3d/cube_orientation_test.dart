// Géométrie pure du d6 animé : cube (dual de l'octaèdre), table
// d'orientation 1..6, projection. Aucun moteur de rendu — même patron que
// `icosahedron_orientation_test.dart`.

import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/dice3d/cube.dart';
import 'package:personnages/features/characters/domain/dice3d/cube_orientation.dart';
import 'package:personnages/features/characters/domain/dice3d/d20_orientation.dart'
    show kOrientationToleranceRadians;
import 'package:personnages/features/characters/domain/dice3d/die_math.dart';

void main() {
  group('cube', () {
    test('8 sommets, 6 faces carrées', () {
      expect(Cube.vertices, hasLength(8));
      expect(Cube.faces, hasLength(6));
      for (final f in Cube.faces) {
        expect(f.toSet(), hasLength(4));
      }
    });

    test('chaque face est un quadrilatère plan aux 4 côtés égaux', () {
      for (final f in Cube.faces) {
        final pts = [for (final i in f) Cube.vertices[i]];
        // Planéité : le 4e sommet est dans le plan des 3 premiers.
        final n = (pts[1] - pts[0]).cross(pts[2] - pts[0]);
        expect(n.dot(pts[3] - pts[0]).abs(), lessThan(1e-9));
        // 4 côtés de même longueur (carré), 2 diagonales égales.
        final sides = [
          for (var k = 0; k < 4; k++) (pts[(k + 1) % 4] - pts[k]).length,
        ];
        for (final s in sides) {
          expect(s, closeTo(sides.first, 1e-9));
        }
        expect(
          (pts[2] - pts[0]).length,
          closeTo((pts[3] - pts[1]).length, 1e-9),
        );
      }
    });

    test('chaque sommet appartient à 3 faces, 12 arêtes (Euler : 8-12+6)', () {
      final perVertex = List<int>.filled(8, 0);
      final edges = <String>{};
      for (final f in Cube.faces) {
        final k = f.length;
        for (var i = 0; i < k; i++) {
          perVertex[f[i]]++;
          final a = f[i], b = f[(i + 1) % k];
          edges.add(a < b ? '$a-$b' : '$b-$a');
        }
      }
      expect(perVertex, everyElement(3));
      expect(edges, hasLength(12));
    });

    test('normales sortantes unitaires, repère orthonormé main droite', () {
      for (var i = 0; i < Cube.faceCount; i++) {
        expect(Cube.normals[i].length, closeTo(1, 1e-9));
        expect(Cube.normals[i].dot(Cube.centers[i]), greaterThan(0));
        final r = Cube.rights[i];
        final u = Cube.ups[i];
        final n = Cube.normals[i];
        expect(r.dot(u).abs(), lessThan(1e-6));
        expect(u.dot(n).abs(), lessThan(1e-6));
        expect(r.cross(u).dot(n), closeTo(1, 1e-6));
      }
    });

    test('numérotation : permutation de 1..6, faces opposées = 7', () {
      expect(Cube.faceValues.toSet(), {1, 2, 3, 4, 5, 6});
      for (var i = 0; i < Cube.faceCount; i++) {
        final opposite = Cube.faceValues.indexOf(7 - Cube.faceValues[i]);
        expect(
          (Cube.normals[i] + Cube.normals[opposite]).length,
          closeTo(0, 1e-6),
        );
      }
    });
  });

  group('table d\'orientation 1..6', () {
    for (var value = 1; value <= 6; value++) {
      test(
        'résultat $value : face frontale à <= 15°, chiffre à l\'endroit',
        () {
          final q = CubeOrientation.forValue(value);
          final face = Cube.faceIndexOf(value);
          expect(Cube.faceValues[face], value);
          expect(q.norm, closeTo(1, 1e-9));

          final normal = q.rotate(Cube.normals[face]);
          expect(
            normal.angleTo(Vec3.unitZ),
            lessThanOrEqualTo(kOrientationToleranceRadians),
          );
          final up = q.rotate(Cube.ups[face]);
          expect(
            up.angleTo(Vec3.unitY),
            lessThanOrEqualTo(kOrientationToleranceRadians),
          );
          expect(up.y, greaterThan(0.9));
          final right = q.rotate(Cube.rights[face]);
          expect(right.x, greaterThan(0.9));
        },
      );
    }

    test('la face cible est la plus tournée vers la caméra de toutes', () {
      for (var value = 1; value <= 6; value++) {
        final q = CubeOrientation.forValue(value);
        final face = Cube.faceIndexOf(value);
        for (var f = 0; f < Cube.faceCount; f++) {
          if (f == face) continue;
          expect(
            q.rotate(Cube.normals[f]).z,
            lessThan(q.rotate(Cube.normals[face]).z),
          );
        }
      }
    });

    test('la face cible reste dans le disque du dé une fois projetée', () {
      for (var value = 1; value <= 6; value++) {
        final q = CubeOrientation.forValue(value);
        for (final v in Cube.vertices) {
          final p = projectOrtho(q.rotate(v), cx: 0, cy: 0, radiusPx: 1);
          expect(math.sqrt(p.x * p.x + p.y * p.y), lessThanOrEqualTo(1 + 1e-9));
        }
      }
    });
  });
}
