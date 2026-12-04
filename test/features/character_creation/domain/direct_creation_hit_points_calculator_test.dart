// Tests unitaires du calcul des PV maximum d'un personnage construit
// DIRECTEMENT à un niveau N, mono ou multiclasse —
// `lib/features/character_creation/domain/direct_creation_hit_points_calculator.dart`
// (ticket Project #7, `docs/regles-creation-niveau-n.md` section 2).

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/character_creation/domain/direct_creation_class_build.dart';
import 'package:personnages/features/character_creation/domain/direct_creation_hit_points_calculator.dart';

void main() {
  group('DirectCreationHitPointsCalculator.maxHp', () {
    test(
      'mono-classe niveau N : niveau 1 déterministe + moyenne pour le reste',
      () {
        const classes = <DirectCreationClassBuild>[
          (
            className: 'Guerrier',
            hitDie: 10,
            subclassName: null,
            level: 5,
            isPrimary: true,
          ),
        ];
        final result = DirectCreationHitPointsCalculator.maxHp(
          classes: classes,
          constitutionModifier: 2,
          subraceName: null,
          hasToughFeat: false,
        );
        // Niveau 1 : 10 + 2 = 12. Niveaux 2-5 (4x) : moyenne(d10) = 6, + 2 =
        // 8 chacun -> 32.
        expect(result, 12 + 4 * 8);
      },
    );

    test('multiclasse : chaque niveau >= 2 utilise le dé de SA classe', () {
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
      final result = DirectCreationHitPointsCalculator.maxHp(
        classes: classes,
        constitutionModifier: 1,
        subraceName: null,
        hasToughFeat: false,
      );
      // Niveau 1 (Guerrier) : 10 + 1 = 11.
      // 2 autres niveaux de Guerrier : moyenne(d10) = 6, + 1 = 7 chacun -> 14.
      // 2 niveaux de Roublard : moyenne(d8) = 5, + 1 = 6 chacun -> 12.
      expect(result, 11 + 14 + 12);
    });

    test(
      'Nain des collines : +1 par niveau TOTAL, toutes classes confondues',
      () {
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
        final withoutBonus = DirectCreationHitPointsCalculator.maxHp(
          classes: classes,
          constitutionModifier: 1,
          subraceName: null,
          hasToughFeat: false,
        );
        final withBonus = DirectCreationHitPointsCalculator.maxHp(
          classes: classes,
          constitutionModifier: 1,
          subraceName: 'Nain des collines',
          hasToughFeat: false,
        );
        expect(withBonus - withoutBonus, 5);
      },
    );

    test('don Robuste physiquement : +2 par niveau TOTAL', () {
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
      final withoutBonus = DirectCreationHitPointsCalculator.maxHp(
        classes: classes,
        constitutionModifier: 1,
        subraceName: null,
        hasToughFeat: false,
      );
      final withBonus = DirectCreationHitPointsCalculator.maxHp(
        classes: classes,
        constitutionModifier: 1,
        subraceName: null,
        hasToughFeat: true,
      );
      expect(withBonus - withoutBonus, 2 * 5);
    });

    test("Résilience draconique : +1 seulement sur les niveaux d'Ensorceleur", () {
      const classes = <DirectCreationClassBuild>[
        (
          className: 'Ensorceleur',
          hitDie: 6,
          subclassName: 'Lignage draconique',
          level: 3,
          isPrimary: true,
        ),
        (
          className: 'Guerrier',
          hitDie: 10,
          subclassName: null,
          level: 2,
          isPrimary: false,
        ),
      ];
      final result = DirectCreationHitPointsCalculator.maxHp(
        classes: classes,
        constitutionModifier: 0,
        subraceName: null,
        hasToughFeat: false,
      );
      // Niveau 1 Ensorceleur : 6 + 0 = 6, + 1 (draconique) = 7.
      // 2 autres niveaux d'Ensorceleur : moyenne(d6) = 4, + 1 = 5 chacun -> 10.
      // 2 niveaux de Guerrier : moyenne(d10) = 6 chacun -> 12 (jamais +1,
      // cette classe n'est pas l'Ensorceleur).
      expect(result, 7 + 10 + 12);
    });

    test('plancher à 1 par niveau individuel, jamais après sommation', () {
      const classes = <DirectCreationClassBuild>[
        (
          className: 'Magicien',
          hitDie: 6,
          subclassName: null,
          level: 3,
          isPrimary: true,
        ),
      ];
      final result = DirectCreationHitPointsCalculator.maxHp(
        classes: classes,
        constitutionModifier: -5,
        subraceName: null,
        hasToughFeat: false,
      );
      // Niveau 1 : max(1, 6 - 5) = 1. Niveaux 2-3 : moyenne(d6) = 4,
      // max(1, 4 - 5) = 1 chacun -> 2.
      expect(result, 1 + 2);
    });

    test('mono-classe niveau 10 : Guerrier (d10)', () {
      const classes = <DirectCreationClassBuild>[
        (
          className: 'Guerrier',
          hitDie: 10,
          subclassName: null,
          level: 10,
          isPrimary: true,
        ),
      ];
      final result = DirectCreationHitPointsCalculator.maxHp(
        classes: classes,
        constitutionModifier: 2,
        subraceName: null,
        hasToughFeat: false,
      );
      // Niveau 1 : 10 + 2 = 12. Niveaux 2-10 (9x) : moyenne(d10) = 6, + 2 =
      // 8 chacun -> 72.
      expect(result, 12 + 9 * 8);
    });

    test('mono-classe niveau 20 : Guerrier (d10)', () {
      const classes = <DirectCreationClassBuild>[
        (
          className: 'Guerrier',
          hitDie: 10,
          subclassName: null,
          level: 20,
          isPrimary: true,
        ),
      ];
      final result = DirectCreationHitPointsCalculator.maxHp(
        classes: classes,
        constitutionModifier: 2,
        subraceName: null,
        hasToughFeat: false,
      );
      // Niveau 1 : 10 + 2 = 12. Niveaux 2-20 (19x) : moyenne(d10) = 6, + 2 =
      // 8 chacun -> 152.
      expect(result, 12 + 19 * 8);
    });

    test('mono-classe niveau 20 : Magicien (d6)', () {
      const classes = <DirectCreationClassBuild>[
        (
          className: 'Magicien',
          hitDie: 6,
          subclassName: null,
          level: 20,
          isPrimary: true,
        ),
      ];
      final result = DirectCreationHitPointsCalculator.maxHp(
        classes: classes,
        constitutionModifier: 1,
        subraceName: null,
        hasToughFeat: false,
      );
      // Niveau 1 : 6 + 1 = 7. Niveaux 2-20 (19x) : moyenne(d6) = 4, + 1 = 5
      // chacun -> 95.
      expect(result, 7 + 19 * 5);
    });

    test(
      'Nain des collines ET don Robuste cumulés : +1 et +2 par niveau TOTAL '
      'additionnes, jamais multiplies entre eux',
      () {
        const classes = <DirectCreationClassBuild>[
          (
            className: 'Guerrier',
            hitDie: 10,
            subclassName: null,
            level: 10,
            isPrimary: true,
          ),
        ];
        final withoutBonuses = DirectCreationHitPointsCalculator.maxHp(
          classes: classes,
          constitutionModifier: 2,
          subraceName: null,
          hasToughFeat: false,
        );
        final withBothBonuses = DirectCreationHitPointsCalculator.maxHp(
          classes: classes,
          constitutionModifier: 2,
          subraceName: 'Nain des collines',
          hasToughFeat: true,
        );
        // +1 (Nain) et +2 (Robuste) par niveau TOTAL (10) -> +30.
        expect(withBothBonuses - withoutBonuses, 3 * 10);
      },
    );

  });
}
