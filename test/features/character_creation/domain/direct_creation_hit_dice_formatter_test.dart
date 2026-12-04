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
  });
}
