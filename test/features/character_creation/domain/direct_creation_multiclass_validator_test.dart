// Tests unitaires des garde-fous de construction directe multiclasse —
// `lib/features/character_creation/domain/direct_creation_multiclass_validator.dart`
// (ticket Project #7, `docs/regles-creation-niveau-n.md` sections 8.1, 9.1,
// 9.2, 9.5).

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/character_creation/domain/direct_creation_class_build.dart';
import 'package:personnages/features/character_creation/domain/direct_creation_multiclass_validator.dart';

void main() {
  group('DirectCreationMulticlassValidator.sumMatchesTotalLevel', () {
    test('vrai quand la somme des niveaux égale exactement le total', () {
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
      expect(
        DirectCreationMulticlassValidator.sumMatchesTotalLevel(
          totalLevel: 5,
          classes: classes,
        ),
        true,
      );
      expect(
        DirectCreationMulticlassValidator.sumMatchesTotalLevel(
          totalLevel: 6,
          classes: classes,
        ),
        false,
      );
    });
  });

  group('DirectCreationMulticlassValidator.hasExactlyOnePrimaryClass', () {
    test('vrai avec exactement une classe de départ', () {
      expect(
        DirectCreationMulticlassValidator.hasExactlyOnePrimaryClass(const [
          (
            className: 'Guerrier',
            hitDie: 10,
            subclassName: null,
            level: 3,
            isPrimary: true,
          ),
        ]),
        true,
      );
    });

    test('faux avec deux classes de départ', () {
      expect(
        DirectCreationMulticlassValidator.hasExactlyOnePrimaryClass(const [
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
            isPrimary: true,
          ),
        ]),
        false,
      );
    });

    test('faux sans aucune classe de départ', () {
      expect(
        DirectCreationMulticlassValidator.hasExactlyOnePrimaryClass(const [
          (
            className: 'Guerrier',
            hitDie: 10,
            subclassName: null,
            level: 3,
            isPrimary: false,
          ),
        ]),
        false,
      );
    });
  });

  group('DirectCreationMulticlassValidator.allClassLevelsWithinBounds', () {
    test('faux si une classe dépasse 20', () {
      expect(
        DirectCreationMulticlassValidator.allClassLevelsWithinBounds(const [
          (
            className: 'Guerrier',
            hitDie: 10,
            subclassName: null,
            level: 21,
            isPrimary: true,
          ),
        ]),
        false,
      );
    });

    test('faux si une classe est à 0', () {
      expect(
        DirectCreationMulticlassValidator.allClassLevelsWithinBounds(const [
          (
            className: 'Guerrier',
            hitDie: 10,
            subclassName: null,
            level: 0,
            isPrimary: true,
          ),
        ]),
        false,
      );
    });
  });

  group('DirectCreationMulticlassValidator.classesFailingMulticlassPrerequisite', () {
    test('mono-classe : jamais de prérequis, même avec des scores insuffisants', () {
      final failing =
          DirectCreationMulticlassValidator.classesFailingMulticlassPrerequisite(
            classes: const [
              (
                className: 'Magicien',
                hitDie: 6,
                subclassName: null,
                level: 5,
                isPrimary: true,
              ),
            ],
            finalAbilityScores: const {'int': 8},
          );
      expect(failing, isEmpty);
    });

    test('multiclasse : la classe de départ est aussi revérifiée (RAW doc §8.1)', () {
      const classes = <DirectCreationClassBuild>[
        (
          className: 'Magicien',
          hitDie: 6,
          subclassName: null,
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
      final failing =
          DirectCreationMulticlassValidator.classesFailingMulticlassPrerequisite(
            classes: classes,
            finalAbilityScores: const {'int': 10, 'str': 14, 'dex': 8},
          );
      expect(failing, ['Magicien']);
    });

    test('multiclasse : aucune classe en échec si toutes les clauses sont remplies', () {
      const classes = <DirectCreationClassBuild>[
        (
          className: 'Magicien',
          hitDie: 6,
          subclassName: null,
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
      final failing =
          DirectCreationMulticlassValidator.classesFailingMulticlassPrerequisite(
            classes: classes,
            finalAbilityScores: const {'int': 14, 'str': 14, 'dex': 8},
          );
      expect(failing, isEmpty);
    });
  });

  group(
    'DirectCreationMulticlassValidator.multiclassPrerequisiteFailureMessage',
    () {
      test('liste vide -> chaîne vide', () {
        expect(
          DirectCreationMulticlassValidator.multiclassPrerequisiteFailureMessage(
            const [],
          ),
          '',
        );
      });

      test('une classe en échec -> "{Classe} : nécessite {prérequis}"', () {
        expect(
          DirectCreationMulticlassValidator.multiclassPrerequisiteFailureMessage(
            const ['Rôdeur'],
          ),
          'Rôdeur : nécessite Dextérité 13 et Sagesse 13',
        );
      });

      test('plusieurs classes en échec -> une ligne par classe, séparées par '
          'un retour à la ligne', () {
        expect(
          DirectCreationMulticlassValidator.multiclassPrerequisiteFailureMessage(
            const ['Rôdeur', 'Paladin'],
          ),
          'Rôdeur : nécessite Dextérité 13 et Sagesse 13\n'
          'Paladin : nécessite Force 13 et Charisme 13',
        );
      });
    },
  );
}
