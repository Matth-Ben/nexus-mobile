// DD de sauvegarde / bonus d'attaque de sorts PAR CLASSE lanceuse (ticket
// Project #7 #369) — règle RAW validée par `regles-dnd` le 21/12/2026 :
// 8 + bonus de maîtrise + modificateur de la caractéristique d'incantation
// DE LA CLASSE, jamais une valeur unique agrégée pour tout le personnage.

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/spellcasting_stats.dart';

CharacterDetailClassRow _row(String name, int level, {Object? classId}) =>
    CharacterDetailClassRow(
      classId: classId ?? name.hashCode,
      className: name,
      level: level,
      isPrimary: true,
      savingThrowProficiencies: const [],
      hitDie: 8,
    );

void main() {
  group('SpellcastingStatsCalculator.statsFor', () {
    test('Magicien (INT) : DD = 8 + maîtrise + mod. INT', () {
      final stats = SpellcastingStatsCalculator.statsFor(
        classId: 1,
        className: 'Magicien',
        abilityScores: const {'int': 16},
        proficiencyBonus: 3,
      )!;
      // Mod. INT 16 = +3.
      expect(stats.attackBonus, 6);
      expect(stats.saveDc, 14);
      expect(stats.classId, 1);
      expect(stats.className, 'Magicien');
      expect(stats.abilityKey, 'int');
    });

    test('Occultiste (CHA, magie de pacte) : même formule', () {
      final stats = SpellcastingStatsCalculator.statsFor(
        classId: 2,
        className: 'Occultiste',
        abilityScores: const {'cha': 18},
        proficiencyBonus: 2,
      )!;
      // Mod. CHA 18 = +4.
      expect(stats.attackBonus, 6);
      expect(stats.saveDc, 14);
    });

    test('Clerc (WIS)/Paladin (CHA) : chacune sa propre caractéristique', () {
      final cleric = SpellcastingStatsCalculator.statsFor(
        classId: 1,
        className: 'Clerc',
        abilityScores: const {'wis': 14, 'cha': 10},
        proficiencyBonus: 2,
      )!;
      final paladin = SpellcastingStatsCalculator.statsFor(
        classId: 2,
        className: 'Paladin',
        abilityScores: const {'wis': 14, 'cha': 10},
        proficiencyBonus: 2,
      )!;
      // Mod. WIS 14 = +2, mod. CHA 10 = +0.
      expect(cleric.attackBonus, 4);
      expect(cleric.saveDc, 12);
      expect(paladin.attackBonus, 2);
      expect(paladin.saveDc, 10);
    });

    test('caractéristique absente de la map : repli score 10 (mod. +0)', () {
      final stats = SpellcastingStatsCalculator.statsFor(
        classId: 1,
        className: 'Magicien',
        abilityScores: const {},
        proficiencyBonus: 2,
      )!;
      expect(stats.attackBonus, 2);
      expect(stats.saveDc, 10);
    });

    test('classe non lanceuse ou non reconnue : null', () {
      for (final name in ['Guerrier', 'Barbare', 'Moine', 'Roublard', '???']) {
        expect(
          SpellcastingStatsCalculator.statsFor(
            classId: 1,
            className: name,
            abilityScores: const {'int': 16},
            proficiencyBonus: 2,
          ),
          isNull,
          reason: name,
        );
      }
    });
  });

  group('SpellcastingStatsCalculator.statsByClass', () {
    test('mono-classe : un seul élément', () {
      final stats = SpellcastingStatsCalculator.statsByClass(
        classes: [_row('Magicien', 5)],
        abilityScores: const {'int': 16},
        proficiencyBonus: 3,
      );
      expect(stats, hasLength(1));
      expect(stats.single.className, 'Magicien');
    });

    test('multiclassé Magicien/Occultiste : 2 DD/bonus d\'attaque distincts, '
        'jamais une valeur unique agrégée', () {
      final stats = SpellcastingStatsCalculator.statsByClass(
        classes: [
          _row('Magicien', 3, classId: 'wizard'),
          _row('Occultiste', 2, classId: 'warlock'),
        ],
        abilityScores: const {'int': 16, 'cha': 14},
        proficiencyBonus: 2,
      );
      expect(stats, hasLength(2));
      final wizard = stats.firstWhere((s) => s.className == 'Magicien');
      final warlock = stats.firstWhere((s) => s.className == 'Occultiste');
      // Mod. INT 16 = +3, mod. CHA 14 = +2 — deux résultats différents.
      expect(wizard.attackBonus, 5);
      expect(wizard.saveDc, 13);
      expect(warlock.attackBonus, 4);
      expect(warlock.saveDc, 12);
    });

    test('aucune classe lanceuse : liste vide', () {
      final stats = SpellcastingStatsCalculator.statsByClass(
        classes: [_row('Guerrier', 5)],
        abilityScores: const {'str': 18},
        proficiencyBonus: 3,
      );
      expect(stats, isEmpty);
    });

    test('multiclassé avec une classe non lanceuse : seule la classe lanceuse '
        'compte', () {
      final stats = SpellcastingStatsCalculator.statsByClass(
        classes: [_row('Guerrier', 3), _row('Magicien', 2)],
        abilityScores: const {'int': 16},
        proficiencyBonus: 2,
      );
      expect(stats, hasLength(1));
      expect(stats.single.className, 'Magicien');
    });
  });

  group('SpellcastingStatsCalculator.statsForSpell', () {
    test('aucune classe lanceuse : liste vide', () {
      expect(
        SpellcastingStatsCalculator.statsForSpell(
          statsByClass: const [],
          sourceClassIds: const {},
        ),
        isEmpty,
      );
    });

    test(
      'mono-classe : toujours cette classe, sans consulter sourceClassIds',
      () {
        final stats = SpellcastingStatsCalculator.statsFor(
          classId: 1,
          className: 'Magicien',
          abilityScores: const {'int': 16},
          proficiencyBonus: 3,
        )!;
        expect(
          SpellcastingStatsCalculator.statsForSpell(
            statsByClass: [stats],
            sourceClassIds: const {},
          ),
          [same(stats)],
        );
        expect(
          SpellcastingStatsCalculator.statsForSpell(
            statsByClass: [stats],
            sourceClassIds: {999},
          ),
          [same(stats)],
        );
      },
    );

    test('multiclassé : la classe dont sourceClassIds contient le classId', () {
      final wizard = SpellcastingStatsCalculator.statsFor(
        classId: 1,
        className: 'Magicien',
        abilityScores: const {'int': 16},
        proficiencyBonus: 2,
      )!;
      final warlock = SpellcastingStatsCalculator.statsFor(
        classId: 2,
        className: 'Occultiste',
        abilityScores: const {'cha': 14},
        proficiencyBonus: 2,
      )!;
      expect(
        SpellcastingStatsCalculator.statsForSpell(
          statsByClass: [wizard, warlock],
          sourceClassIds: {2},
        ),
        [same(warlock)],
      );
    });

    test('multiclassé, origine inconnue : liste vide (jamais une classe au '
        'hasard)', () {
      final wizard = SpellcastingStatsCalculator.statsFor(
        classId: 1,
        className: 'Magicien',
        abilityScores: const {'int': 16},
        proficiencyBonus: 2,
      )!;
      final warlock = SpellcastingStatsCalculator.statsFor(
        classId: 2,
        className: 'Occultiste',
        abilityScores: const {'cha': 14},
        proficiencyBonus: 2,
      )!;
      expect(
        SpellcastingStatsCalculator.statsForSpell(
          statsByClass: [wizard, warlock],
          sourceClassIds: const {},
        ),
        isEmpty,
      );
    });

    // RAW confirmé par `regles-dnd` (Sage Advice Compendium, Jeremy
    // Crawford) : un sort partagé entre PLUSIEURS classes lanceuses du
    // personnage (sa liste figure dans `sourceClassIds` de ces deux classes)
    // n'a pas de DD canonique unique — le joueur choisit la caractéristique
    // à chaque lancer. Toutes les classes valides doivent donc être
    // renvoyées, jamais seulement la première trouvée (bug corrigé).
    test('multiclassé, sort partagé entre les 2 classes lanceuses : renvoie '
        'les 2, PAS seulement la première', () {
      final wizard = SpellcastingStatsCalculator.statsFor(
        classId: 1,
        className: 'Magicien',
        abilityScores: const {'int': 16},
        proficiencyBonus: 2,
      )!;
      final warlock = SpellcastingStatsCalculator.statsFor(
        classId: 2,
        className: 'Occultiste',
        abilityScores: const {'cha': 14},
        proficiencyBonus: 2,
      )!;
      expect(
        SpellcastingStatsCalculator.statsForSpell(
          statsByClass: [wizard, warlock],
          sourceClassIds: {1, 2},
        ),
        [same(wizard), same(warlock)],
      );
    });
  });
}
