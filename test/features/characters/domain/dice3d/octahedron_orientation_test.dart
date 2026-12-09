// Géométrie pure du d8 animé : octaèdre, table d'orientation 1..8,
// projection. Aucun moteur de rendu — même patron que
// `icosahedron_orientation_test.dart`.

import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/dice3d/d20_orientation.dart'
    show kOrientationToleranceRadians;
import 'package:personnages/features/characters/domain/dice3d/die_math.dart';
import 'package:personnages/features/characters/domain/dice3d/octahedron.dart';
import 'package:personnages/features/characters/domain/dice3d/octahedron_orientation.dart';

void main() {
  group('octaèdre', () {
    test('6 sommets sur la sphère unité, 8 faces', () {
      expect(Octahedron.vertices, hasLength(6));
      expect(Octahedron.faces, hasLength(8));
      for (final v in Octahedron.vertices) {
        expect(v.length, closeTo(1, 1e-12));
      }
    });

    test('chaque face est un triangle équilatéral aux arêtes communes', () {
      for (final f in Octahedron.faces) {
        expect(f.toSet(), hasLength(3));
        for (var k = 0; k < 3; k++) {
          final a = Octahedron.vertices[f[k]];
          final b = Octahedron.vertices[f[(k + 1) % 3]];
          expect((a - b).length, closeTo(Octahedron.edgeLength, 1e-9));
        }
      }
    });

    test('chaque sommet appartient à 4 faces, 12 arêtes (Euler : 6-12+8)', () {
      final perVertex = List<int>.filled(6, 0);
      final edges = <String>{};
      for (final f in Octahedron.faces) {
        for (var k = 0; k < 3; k++) {
          perVertex[f[k]]++;
          final a = f[k], b = f[(k + 1) % 3];
          edges.add(a < b ? '$a-$b' : '$b-$a');
        }
      }
      expect(perVertex, everyElement(4));
      expect(edges, hasLength(12));
    });

    test('normales sortantes unitaires, repère orthonormé main droite', () {
      for (var i = 0; i < Octahedron.faceCount; i++) {
        expect(Octahedron.normals[i].length, closeTo(1, 1e-12));
        expect(
          Octahedron.normals[i].dot(Octahedron.centers[i]),
          greaterThan(0),
        );
        final r = Octahedron.rights[i];
        final u = Octahedron.ups[i];
        final n = Octahedron.normals[i];
        expect(r.dot(u).abs(), lessThan(1e-9));
        expect(u.dot(n).abs(), lessThan(1e-9));
        expect(r.cross(u).dot(n), closeTo(1, 1e-9));
      }
    });

    test('numérotation : permutation de 1..8, faces opposées = 9', () {
      expect(Octahedron.faceValues.toSet(), {for (var v = 1; v <= 8; v++) v});
      for (var i = 0; i < Octahedron.faceCount; i++) {
        final opposite = Octahedron.faceValues.indexOf(
          9 - Octahedron.faceValues[i],
        );
        expect(
          (Octahedron.normals[i] + Octahedron.normals[opposite]).length,
          closeTo(0, 1e-9),
        );
      }
    });
  });

  group('table d\'orientation 1..8', () {
    for (var value = 1; value <= 8; value++) {
      test(
        'résultat $value : face frontale à <= 15°, chiffre à l\'endroit',
        () {
          final q = OctahedronOrientation.forValue(value);
          final face = Octahedron.faceIndexOf(value);
          expect(Octahedron.faceValues[face], value);
          expect(q.norm, closeTo(1, 1e-9));

          final normal = q.rotate(Octahedron.normals[face]);
          expect(
            normal.angleTo(Vec3.unitZ),
            lessThanOrEqualTo(kOrientationToleranceRadians),
          );
          final up = q.rotate(Octahedron.ups[face]);
          expect(
            up.angleTo(Vec3.unitY),
            lessThanOrEqualTo(kOrientationToleranceRadians),
          );
          expect(up.y, greaterThan(0.9));
          final right = q.rotate(Octahedron.rights[face]);
          expect(right.x, greaterThan(0.9));
        },
      );
    }

    test('la face cible est la plus tournée vers la caméra de toutes', () {
      for (var value = 1; value <= 8; value++) {
        final q = OctahedronOrientation.forValue(value);
        final face = Octahedron.faceIndexOf(value);
        for (var f = 0; f < Octahedron.faceCount; f++) {
          if (f == face) continue;
          expect(
            q.rotate(Octahedron.normals[f]).z,
            lessThan(q.rotate(Octahedron.normals[face]).z),
          );
        }
      }
    });

    test('la face cible reste dans le disque du dé une fois projetée', () {
      for (var value = 1; value <= 8; value++) {
        final q = OctahedronOrientation.forValue(value);
        for (final v in Octahedron.vertices) {
          final p = projectOrtho(q.rotate(v), cx: 0, cy: 0, radiusPx: 1);
          expect(math.sqrt(p.x * p.x + p.y * p.y), lessThanOrEqualTo(1 + 1e-9));
        }
      }
    });
  });
}
