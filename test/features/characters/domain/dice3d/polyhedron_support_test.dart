import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/dice3d/die_math.dart';
import 'package:personnages/features/characters/domain/dice3d/polyhedron_support.dart';

void main() {
  group('newellNormal / orientOutward', () {
    test('normale sortante d\'un carré XY centré à l\'origine', () {
      final vertices = [
        const Vec3(1, -1, 0),
        const Vec3(1, 1, 0),
        const Vec3(-1, 1, 0),
        const Vec3(-1, -1, 0),
      ];
      // Déjà dans le bon sens (normale +Z, loin de l'origine si on décale le
      // carré) : on teste via un carré décalé en +Z pour que le centre soit
      // non nul et que le signe du test soit significatif.
      final shifted = [for (final v in vertices) v + const Vec3(0, 0, 2)];
      final face = orientOutward([0, 1, 2, 3], shifted);
      expect(face, [0, 1, 2, 3]);
      final n = newellNormal(shifted, face).normalized();
      expect(n.z, closeTo(1, 1e-9));
    });

    test('inverse l\'ordre si la normale pointe vers l\'intérieur', () {
      final shifted = [
        const Vec3(1, -1, 2),
        const Vec3(-1, -1, 2),
        const Vec3(-1, 1, 2),
        const Vec3(1, 1, 2),
      ];
      // Cet ordre donne une normale -Z (vers l'origine) : doit être inversé.
      final face = orientOutward([0, 1, 2, 3], shifted);
      final n = newellNormal(shifted, face).normalized();
      final centroid = faceCentroid(shifted, face);
      expect(n.dot(centroid), greaterThan(0));
    });
  });

  group('assignOppositeFaceValues', () {
    test('paires opposées totalisant sumTarget sur un octaèdre d\'axes', () {
      final normals = [
        const Vec3(1, 0, 0),
        const Vec3(-1, 0, 0),
        const Vec3(0, 1, 0),
        const Vec3(0, -1, 0),
        const Vec3(0, 0, 1),
        const Vec3(0, 0, -1),
      ];
      final values = assignOppositeFaceValues(normals: normals, sumTarget: 7);
      expect(values.toSet(), {1, 2, 3, 4, 5, 6});
      for (var i = 0; i < normals.length; i++) {
        final oppositeNormal = -normals[i];
        final oppositeIndex = normals.indexWhere(
          (n) => (n - oppositeNormal).length < 1e-9,
        );
        expect(values[i] + values[oppositeIndex], 7);
      }
    });
  });

  group('facesAroundVertex', () {
    test('anneau cyclique autour du sommet d\'un octaèdre (4 faces)', () {
      // Faces d'un octaèdre d'axes (sommets 0..5 = +X,-X,+Y,-Y,+Z,-Z),
      // dérivées manuellement pour ce test isolé.
      const faces = [
        [0, 2, 4],
        [2, 1, 4],
        [1, 3, 4],
        [3, 0, 4],
        [2, 0, 5],
        [1, 2, 5],
        [3, 1, 5],
        [0, 3, 5],
      ];
      final ring = facesAroundVertex(faces, 0);
      expect(ring, hasLength(4));
      expect(ring.toSet(), {0, 3, 4, 7});
      // Deux faces consécutives du résultat partagent bien un sommet (en
      // plus du sommet 0) avec la suivante.
      for (var i = 0; i < ring.length; i++) {
        final a = faces[ring[i]].toSet();
        final b = faces[ring[(i + 1) % ring.length]].toSet();
        final shared = a.intersection(b)..remove(0);
        expect(shared, hasLength(1));
      }
    });
  });
}
