// Carte "SORTS PRÊTS" de l'onglet "Personnage" (ticket Project #7 #369) —
// voir la documentation de classe de `ReadySpellsGrouper` pour la définition
// exacte d'un sort "prêt" et la règle de ventilation par classe.

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/rules/spell_status.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';
import 'package:personnages/features/characters/domain/ready_spells_grouper.dart';
import 'package:personnages/features/characters/domain/spell_grant_source.dart';

CharacterDetailClassRow _row(String name, int level, {Object? classId}) =>
    CharacterDetailClassRow(
      classId: classId ?? name.hashCode,
      className: name,
      level: level,
      isPrimary: true,
      savingThrowProficiencies: const [],
      hitDie: 8,
    );

CharacterDetail _detail({
  required List<CharacterDetailClassRow> classes,
  Map<String, int> abilityScores = const {},
  List<CharacterSpellEntry> spells = const [],
}) => CharacterDetail(
  id: '1',
  name: 'Test',
  classes: classes,
  currentHp: 10,
  maxHp: 10,
  temporaryHp: 0,
  abilityScores: abilityScores,
  spells: spells,
);

CharacterSpellEntry _spell({
  int id = 1,
  String name = 'Sort',
  int level = 1,
  SpellStatus status = SpellStatus.prepared,
  Set<int> sourceClassIds = const {},
  bool requiresPreparation = true,
  SpellGrantSource? grantSource,
  bool? hasInnateRoute,
}) => CharacterSpellEntry(
  id: id,
  name: name,
  level: level,
  school: '',
  status: status,
  sourceClassIds: sourceClassIds,
  requiresPreparation: requiresPreparation,
  grantSource: grantSource,
  hasInnateRoute: hasInnateRoute,
);

void main() {
  group('ReadySpellsGrouper.hasAnyCasterClass', () {
    test('non lanceur : false', () {
      final detail = _detail(classes: [_row('Guerrier', 5)]);
      expect(ReadySpellsGrouper.hasAnyCasterClass(detail), isFalse);
    });

    test('lanceur : true', () {
      final detail = _detail(classes: [_row('Magicien', 5)]);
      expect(ReadySpellsGrouper.hasAnyCasterClass(detail), isTrue);
    });
  });

  group('ReadySpellsGrouper.group (mono-classe)', () {
    test('non lanceur : liste vide', () {
      final detail = _detail(classes: [_row('Guerrier', 5)]);
      expect(ReadySpellsGrouper.group(detail), isEmpty);
    });

    test('lanceur sans aucun sort prêt : un groupe vide (jamais masqué '
        'par ce calcul — c\'est à l\'appelant de décider, voir '
        'hasAnyCasterClass)', () {
      final detail = _detail(classes: [_row('Magicien', 3)]);
      final groups = ReadySpellsGrouper.group(detail);
      expect(groups, hasLength(1));
      expect(groups.single.isEmpty, isTrue);
    });

    test('sort préparé inclus, sort simplement connu (non préparé) exclu', () {
      final detail = _detail(
        classes: [_row('Magicien', 3)],
        abilityScores: const {'int': 16},
        spells: [
          _spell(id: 1, name: 'Préparé', status: SpellStatus.prepared),
          _spell(id: 2, name: 'Connu seul', status: SpellStatus.known),
        ],
      );
      final group = ReadySpellsGrouper.group(detail).single;
      final names = [
        for (final level in group.levels)
          for (final spell in level.spells) spell.name,
      ];
      expect(names, ['Préparé']);
      expect(group.stats!.className, 'Magicien');
    });

    test('sort mineur (cantrip) toujours prêt, sort accordé par une '
        'sous-classe toujours prêt', () {
      final detail = _detail(
        classes: [_row('Clerc', 3)],
        abilityScores: const {'wis': 14},
        spells: [
          _spell(id: 1, name: 'Mineur', level: 0, status: SpellStatus.known),
          _spell(
            id: 2,
            name: 'Accordé',
            status: SpellStatus.prepared,
            grantSource: SpellGrantSource.domain,
          ),
        ],
      );
      final group = ReadySpellsGrouper.group(detail).single;
      final names = [
        for (final level in group.levels)
          for (final spell in level.spells) spell.name,
      ];
      expect(names, containsAll(['Mineur', 'Accordé']));
    });

    test('sort PUREMENT inné exclu (aucune classe de lancement, pas de DD/'
        'attaque calculable — voir la doc de classe)', () {
      final detail = _detail(
        classes: [_row('Magicien', 3)],
        abilityScores: const {'int': 16},
        spells: [
          _spell(id: 1, name: 'Inné pur', level: 1, status: SpellStatus.innate),
        ],
      );
      final group = ReadySpellsGrouper.group(detail).single;
      expect(group.isEmpty, isTrue);
    });

    test('sort à DOUBLE route (D43 : inné ET préparé) suit sa route ordinaire, '
        'n\'est PAS exclu', () {
      final detail = _detail(
        classes: [_row('Magicien', 3)],
        abilityScores: const {'int': 16},
        spells: [
          _spell(
            id: 1,
            name: 'Double route',
            level: 1,
            status: SpellStatus.prepared,
            hasInnateRoute: true,
          ),
        ],
      );
      final group = ReadySpellsGrouper.group(detail).single;
      final names = [
        for (final level in group.levels)
          for (final spell in level.spells) spell.name,
      ];
      expect(names, ['Double route']);
    });
  });

  group('ReadySpellsGrouper.group (multiclassé)', () {
    test('ventile chaque sort prêt vers SA classe d\'origine, un groupe par '
        'classe avec son propre DD/bonus d\'attaque', () {
      final detail = _detail(
        classes: [
          _row('Magicien', 3, classId: 1),
          _row('Occultiste', 2, classId: 2),
        ],
        abilityScores: const {'int': 16, 'cha': 14},
        spells: [
          _spell(id: 1, name: 'Sort de Magicien', sourceClassIds: {1}),
          _spell(id: 2, name: 'Sort d\'Occultiste', sourceClassIds: {2}),
        ],
      );
      final groups = ReadySpellsGrouper.group(detail);
      expect(groups, hasLength(2));
      final wizardGroup = groups.firstWhere(
        (g) => g.stats?.className == 'Magicien',
      );
      final warlockGroup = groups.firstWhere(
        (g) => g.stats?.className == 'Occultiste',
      );
      expect(wizardGroup.levels.single.spells.single.name, 'Sort de Magicien');
      expect(
        warlockGroup.levels.single.spells.single.name,
        'Sort d\'Occultiste',
      );
      // Deux DD distincts (mod. INT 16 = +3, mod. CHA 14 = +2).
      expect(wizardGroup.stats!.saveDc, isNot(warlockGroup.stats!.saveDc));
    });

    test('sort dont l\'origine désigne les 2 classes : apparaît dans les 2 '
        'groupes', () {
      final detail = _detail(
        classes: [_row('Clerc', 3, classId: 1), _row('Druide', 2, classId: 2)],
        abilityScores: const {'wis': 14},
        spells: [
          _spell(id: 1, name: 'Sort partagé', sourceClassIds: {1, 2}),
        ],
      );
      final groups = ReadySpellsGrouper.group(detail);
      for (final group in groups) {
        expect(group.levels.single.spells.single.name, 'Sort partagé');
      }
    });

    test('sort SANS origine connue : groupe de secours sans DD/bonus '
        'd\'attaque (stats null), jamais masqué silencieusement', () {
      final detail = _detail(
        classes: [
          _row('Magicien', 3, classId: 1),
          _row('Occultiste', 2, classId: 2),
        ],
        abilityScores: const {'int': 16, 'cha': 14},
        spells: [_spell(id: 1, name: 'Origine inconnue')],
      );
      final groups = ReadySpellsGrouper.group(detail);
      final unassigned = groups.where((g) => g.stats == null).toList();
      expect(unassigned, hasLength(1));
      expect(
        unassigned.single.levels.single.spells.single.name,
        'Origine inconnue',
      );
    });
  });
}
