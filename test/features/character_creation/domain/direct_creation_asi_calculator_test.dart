// Tests unitaires des ASI gagnés par un personnage construit directement —
// `lib/features/character_creation/domain/direct_creation_asi_calculator.dart`
// (ticket Project #7, `docs/regles-creation-niveau-n.md` section 4).

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/character_creation/domain/direct_creation_asi_calculator.dart';
import 'package:personnages/features/character_creation/domain/direct_creation_class_build.dart';

void main() {
  group('DirectCreationAsiCalculator.asiCountForClassLevel', () {
    test('table cumulative par niveau de classe', () {
      expect(DirectCreationAsiCalculator.asiCountForClassLevel(1), 0);
      expect(DirectCreationAsiCalculator.asiCountForClassLevel(3), 0);
      expect(DirectCreationAsiCalculator.asiCountForClassLevel(4), 1);
      expect(DirectCreationAsiCalculator.asiCountForClassLevel(7), 1);
      expect(DirectCreationAsiCalculator.asiCountForClassLevel(8), 2);
      expect(DirectCreationAsiCalculator.asiCountForClassLevel(11), 2);
      expect(DirectCreationAsiCalculator.asiCountForClassLevel(12), 3);
      expect(DirectCreationAsiCalculator.asiCountForClassLevel(15), 3);
      expect(DirectCreationAsiCalculator.asiCountForClassLevel(16), 4);
      expect(DirectCreationAsiCalculator.asiCountForClassLevel(18), 4);
      expect(DirectCreationAsiCalculator.asiCountForClassLevel(19), 5);
      expect(DirectCreationAsiCalculator.asiCountForClassLevel(20), 5);
    });
  });

  group('DirectCreationAsiCalculator.totalAsiCount', () {
    test('Guerrier 3 / Roublard 2 -> 0 (aucun seuil atteint)', () {
      const classes = <DirectCreationClassBuild>[
        (
          className: 'Guerrier',
          hitDie: 10,
          subclassName: null,
          level: 3,
          isPrimary: true,
        ),
        (
          className: 'Roublard',
          hitDie: 8,
          subclassName: null,
          level: 2,
          isPrimary: false,
        ),
      ];
      expect(DirectCreationAsiCalculator.totalAsiCount(classes), 0);
    });

    test('Guerrier 10 / Roublard 5 -> 3 (2 + 1, jamais fusionné)', () {
      const classes = <DirectCreationClassBuild>[
        (
          className: 'Guerrier',
          hitDie: 10,
          subclassName: null,
          level: 10,
          isPrimary: true,
        ),
        (
          className: 'Roublard',
          hitDie: 8,
          subclassName: null,
          level: 5,
          isPrimary: false,
        ),
      ];
      expect(DirectCreationAsiCalculator.totalAsiCount(classes), 3);
    });
  });
}
