// Tests unitaires de la table des 6 mécaniques du Groupe A — ticket Project
// #7 PR 5/6 (`docs/regles-choix-classe-avances.md` section 1,
// `docs/spec-choix-classe-avances.md` section 1).

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/character_creation/domain/class_feature_mechanic.dart';

void main() {
  group('ClassFeatureMechanics.totalAtLevel', () {
    test('Manœuvres : table[N] en une fois (jamais un delta) — niveau 3, 7, '
        '10, 15, 20', () {
      expect(
        ClassFeatureMechanics.totalAtLevel(
          ClassFeatureMechanicKind.maneuver,
          3,
        ),
        3,
      );
      expect(
        ClassFeatureMechanics.totalAtLevel(
          ClassFeatureMechanicKind.maneuver,
          7,
        ),
        5,
      );
      expect(
        ClassFeatureMechanics.totalAtLevel(
          ClassFeatureMechanicKind.maneuver,
          10,
        ),
        7,
      );
      expect(
        ClassFeatureMechanics.totalAtLevel(
          ClassFeatureMechanicKind.maneuver,
          20,
        ),
        9,
      );
      expect(
        ClassFeatureMechanics.totalAtLevel(
          ClassFeatureMechanicKind.maneuver,
          2,
        ),
        0,
      );
    });

    test('Tirs arcaniques : 2 au niveau 3, 6 au niveau 18', () {
      expect(
        ClassFeatureMechanics.totalAtLevel(
          ClassFeatureMechanicKind.arcaneShot,
          3,
        ),
        2,
      );
      expect(
        ClassFeatureMechanics.totalAtLevel(
          ClassFeatureMechanicKind.arcaneShot,
          18,
        ),
        6,
      );
    });

    test('Runes : 2 au niveau 3, 3 au niveau 10, TOUTES (6) au niveau 18', () {
      expect(
        ClassFeatureMechanics.totalAtLevel(ClassFeatureMechanicKind.rune, 3),
        2,
      );
      expect(
        ClassFeatureMechanics.totalAtLevel(ClassFeatureMechanicKind.rune, 10),
        3,
      );
      expect(
        ClassFeatureMechanics.totalAtLevel(ClassFeatureMechanicKind.rune, 18),
        6,
      );
    });

    test('Disciplines élémentaires : 2 au niveau 3, 5 au niveau 17', () {
      expect(
        ClassFeatureMechanics.totalAtLevel(
          ClassFeatureMechanicKind.elementalDiscipline,
          3,
        ),
        2,
      );
      expect(
        ClassFeatureMechanics.totalAtLevel(
          ClassFeatureMechanicKind.elementalDiscipline,
          17,
        ),
        5,
      );
    });

    test('Métamagie : TOUJOURS la table 2014 (D280) — 2 au niveau 3, 4 au '
        'niveau 20 (jamais la table 2024, qui donnerait 2 dès le niveau 2 '
        'et 6 au niveau 20)', () {
      expect(
        ClassFeatureMechanics.totalAtLevel(
          ClassFeatureMechanicKind.metamagic,
          2,
        ),
        0,
      );
      expect(
        ClassFeatureMechanics.totalAtLevel(
          ClassFeatureMechanicKind.metamagic,
          3,
        ),
        2,
      );
      expect(
        ClassFeatureMechanics.totalAtLevel(
          ClassFeatureMechanicKind.metamagic,
          20,
        ),
        4,
      );
    });

    test('Infusions : 4 au niveau 2, 12 au niveau 18', () {
      expect(
        ClassFeatureMechanics.totalAtLevel(
          ClassFeatureMechanicKind.infusion,
          2,
        ),
        4,
      );
      expect(
        ClassFeatureMechanics.totalAtLevel(
          ClassFeatureMechanicKind.infusion,
          18,
        ),
        12,
      );
    });
  });

  group('ClassFeatureMechanics.matchFor', () {
    test('sous-classe du Guerrier : chaque sous-classe déclenche sa propre '
        'mécanique, jamais deux à la fois', () {
      expect(
        ClassFeatureMechanics.matchFor(
          className: 'Guerrier',
          subclassName: 'Maître de guerre',
        )?.kind,
        ClassFeatureMechanicKind.maneuver,
      );
      expect(
        ClassFeatureMechanics.matchFor(
          className: 'Guerrier',
          subclassName: 'Archer arcanique',
        )?.kind,
        ClassFeatureMechanicKind.arcaneShot,
      );
      expect(
        ClassFeatureMechanics.matchFor(
          className: 'Guerrier',
          subclassName: 'Chevalier runique',
        )?.kind,
        ClassFeatureMechanicKind.rune,
      );
      expect(
        ClassFeatureMechanics.matchFor(
          className: 'Guerrier',
          subclassName: 'Champion',
        ),
        isNull,
      );
    });

    test('sous-classe du Moine : Voie des quatre éléments uniquement', () {
      expect(
        ClassFeatureMechanics.matchFor(
          className: 'Moine',
          subclassName: 'Voie des quatre éléments',
        )?.kind,
        ClassFeatureMechanicKind.elementalDiscipline,
      );
      expect(
        ClassFeatureMechanics.matchFor(
          className: 'Moine',
          subclassName: 'Voie de la main ouverte',
        ),
        isNull,
      );
    });

    test('aptitude de CLASSE (Métamagie/Infusions) : gatée par le nom de '
        'classe, indépendamment de la sous-classe', () {
      expect(
        ClassFeatureMechanics.matchFor(
          className: 'Ensorceleur',
          subclassName: null,
        )?.kind,
        ClassFeatureMechanicKind.metamagic,
      );
      expect(
        ClassFeatureMechanics.matchFor(
          className: 'Artificier',
          subclassName: 'Artilleur',
        )?.kind,
        ClassFeatureMechanicKind.infusion,
      );
    });

    test('classe sans aucune des 6 mécaniques : null', () {
      expect(
        ClassFeatureMechanics.matchFor(className: 'Clerc', subclassName: null),
        isNull,
      );
    });
  });
}
