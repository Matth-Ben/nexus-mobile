// Géométrie pure du d4 animé : tétraèdre, table d'orientation 1..4,
// projection. Aucun moteur de rendu — même patron que
// `icosahedron_orientation_test.dart`.

import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/dice3d/d20_orientation.dart'
    show kOrientationToleranceRadians;
import 'package:personnages/features/characters/domain/dice3d/die_math.dart';
import 'package:personnages/features/characters/domain/dice3d/tetrahedron.dart';
import 'package:personnages/features/characters/domain/dice3d/tetrahedron_orientation.dart';

void main() {
  group('tétraèdre', () {
    test('4 sommets sur la sphère unité, 4 faces', () {
      expect(Tetrahedron.vertices, hasLength(4));
      expect(Tetrahedron.faces, hasLength(4));
      for (final v in Tetrahedron.vertices) {
        expect(v.length, closeTo(1, 1e-12));
      }
    });

    test('chaque face est un triangle équilatéral, 6 arêtes (Euler : '
        '4-6+4)', () {
      final edges = <String>{};
      for (final f in Tetrahedron.faces) {
        expect(f.toSet(), hasLength(3));
        for (var k = 0; k < 3; k++) {
          final a = Tetrahedron.vertices[f[k]];
          final b = Tetrahedron.vertices[f[(k + 1) % 3]];
          expect((a - b).length, closeTo(Tetrahedron.edgeLength, 1e-9));
          final i = f[k], j = f[(k + 1) % 3];
          edges.add(i < j ? '$i-$j' : '$j-$i');
        }
      }
      expect(edges, hasLength(6));
    });

    test('normales sortantes unitaires, repère orthonormé main droite', () {
      for (var i = 0; i < Tetrahedron.faceCount; i++) {
        expect(Tetrahedron.normals[i].length, closeTo(1, 1e-12));
        expect(
          Tetrahedron.normals[i].dot(Tetrahedron.centers[i]),
          greaterThan(0),
        );
        final r = Tetrahedron.rights[i];
        final u = Tetrahedron.ups[i];
        final n = Tetrahedron.normals[i];
        expect(r.dot(u).abs(), lessThan(1e-9));
        expect(u.dot(n).abs(), lessThan(1e-9));
        expect(r.cross(u).dot(n), closeTo(1, 1e-9));
      }
    });

    test('numérotation : permutation de 1..4, sans paire opposée requise', () {
      expect(Tetrahedron.faceValues.toSet(), {1, 2, 3, 4});
    });
  });

  group('table d\'orientation 1..4', () {
    for (var value = 1; value <= 4; value++) {
      test(
        'résultat $value : face frontale à <= 15°, chiffre à l\'endroit',
        () {
          final q = TetrahedronOrientation.forValue(value);
          final face = Tetrahedron.faceIndexOf(value);
          expect(Tetrahedron.faceValues[face], value);
          expect(q.norm, closeTo(1, 1e-9));

          final normal = q.rotate(Tetrahedron.normals[face]);
          expect(
            normal.angleTo(Vec3.unitZ),
            lessThanOrEqualTo(kOrientationToleranceRadians),
          );
          final up = q.rotate(Tetrahedron.ups[face]);
          expect(
            up.angleTo(Vec3.unitY),
            lessThanOrEqualTo(kOrientationToleranceRadians),
          );
          expect(up.y, greaterThan(0.9));
          final right = q.rotate(Tetrahedron.rights[face]);
          expect(right.x, greaterThan(0.9));
        },
      );
    }

    test('la face cible est la plus tournée vers la caméra de toutes', () {
      for (var value = 1; value <= 4; value++) {
        final q = TetrahedronOrientation.forValue(value);
        final face = Tetrahedron.faceIndexOf(value);
        for (var f = 0; f < Tetrahedron.faceCount; f++) {
          if (f == face) continue;
          expect(
            q.rotate(Tetrahedron.normals[f]).z,
            lessThan(q.rotate(Tetrahedron.normals[face]).z),
          );
        }
      }
    });

    test('la face cible reste dans le disque du dé une fois projetée', () {
      for (var value = 1; value <= 4; value++) {
        final q = TetrahedronOrientation.forValue(value);
        for (final v in Tetrahedron.vertices) {
          final p = projectOrtho(q.rotate(v), cx: 0, cy: 0, radiusPx: 1);
          expect(math.sqrt(p.x * p.x + p.y * p.y), lessThanOrEqualTo(1 + 1e-9));
        }
      }
    });
  });
}
