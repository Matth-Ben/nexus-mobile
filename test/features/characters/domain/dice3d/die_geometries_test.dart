import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/dice3d/die_geometries.dart';

void main() {
  group('DieKind', () {
    for (final kind in DieKind.values) {
      test('$kind : geometry.faceCount == sides', () {
        expect(kind.geometry.faceCount, kind.sides);
      });

      test(
        '$kind : orientationForValue/restCenterForValue couvrent 1..sides',
        () {
          for (var value = 1; value <= kind.sides; value++) {
            final q = kind.orientationForValue(value);
            expect(q.norm, closeTo(1, 1e-9));
            final center = kind.restCenterForValue(value);
            final rotatedBack = kind.geometry.faceIndexOf(value);
            expect(kind.geometry.faceValues[rotatedBack], value);
            // Le centre de repos est devant (Z > 0, le dé fait face à la
            // caméra une fois posé).
            expect(center.z, greaterThan(0));
          }
        },
      );
    }

    test('6 types distincts : d4, d6, d8, d10, d12, d20', () {
      expect(DieKind.values.map((k) => k.sides).toSet(), {4, 6, 8, 10, 12, 20});
    });
  });
}
