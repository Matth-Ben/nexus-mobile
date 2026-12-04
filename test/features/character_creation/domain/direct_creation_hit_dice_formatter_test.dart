// Tests unitaires du formatage des dés de vie d'un personnage multiclasse
// construit directement —
// `lib/features/character_creation/domain/direct_creation_hit_dice_formatter.dart`
// (ticket Project #7, `docs/regles-creation-niveau-n.md` section 7).

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/character_creation/domain/direct_creation_class_build.dart';
import 'package:personnages/features/character_creation/domain/direct_creation_hit_dice_formatter.dart';

void main() {
  group('DirectCreationHitDiceFormatter.format', () {
    test('mono-classe : un seul terme', () {
      const classes = <DirectCreationClassBuild>[
        (
          className: 'Guerrier',
          hitDie: 10,
          subclassName: null,
          level: 5,
          isPrimary: true,
        ),
      ];
      expect(DirectCreationHitDiceFormatter.format(classes), '5d10');
    });

    test('multiclasse : un terme par classe, jamais fusionné, classe de '
        'départ en premier quel que soit son ordre dans la liste', () {
      const classes = <DirectCreationClassBuild>[
        (
          className: 'Roublard',
          hitDie: 8,
          subclassName: null,
          level: 2,
          isPrimary: false,
        ),
        (
          className: 'Guerrier',
          hitDie: 10,
          subclassName: null,
          level: 3,
          isPrimary: true,
        ),
      ];
      expect(DirectCreationHitDiceFormatter.format(classes), '3d10 + 2d8');
    });

    test('mono-classe niveau 20', () {
      const classes = <DirectCreationClassBuild>[
        (
          className: 'Barbare',
          hitDie: 12,
          subclassName: null,
          level: 20,
          isPrimary: true,
        ),
      ];
      expect(DirectCreationHitDiceFormatter.format(classes), '20d12');
    });

    test(
      'trois classes : un terme chacune, classe de depart toujours en tete',
      () {
        const classes = <DirectCreationClassBuild>[
          (
            className: 'Roublard',
            hitDie: 8,
            subclassName: null,
            level: 4,
            isPrimary: false,
          ),
          (
            className: 'Magicien',
            hitDie: 6,
            subclassName: null,
            level: 6,
            isPrimary: false,
          ),
          (
            className: 'Guerrier',
            hitDie: 10,
            subclassName: null,
            level: 10,
            isPrimary: true,
          ),
        ];
        expect(
          DirectCreationHitDiceFormatter.format(classes),
          '10d10 + 4d8 + 6d6',
        );
      },
    );
  });
}
