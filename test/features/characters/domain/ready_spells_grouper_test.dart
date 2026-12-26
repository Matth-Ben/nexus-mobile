// Carte "SORTS PRÊTS" de l'onglet "Personnage" (ticket Project #7 #369) —
// voir la documentation de classe de `ReadySpellsGrouper` pour la définition
// exacte d'un sort "prêt" et la règle de ventilation par classe.

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/rules/spell_status.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';
import 'package:personnages/features/characters/domain/character_spell_slot.dart';
import 'package:personnages/features/characters/domain/racial_innate_spell_traits.dart';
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
  List<CharacterSpellSlot> spellSlots = const [],
  int? raceId,
  String edition = '2014',
}) => CharacterDetail(
  id: '1',
  raceId: raceId,
  edition: edition,
  spellSlots: spellSlots,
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
  int innateUsesSpent = 0,
  RacialInnateSpellTraits? racialInnate,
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
  innateUsesSpent: innateUsesSpent,
  racialInnate: racialInnate,
);

/// Traits d'un sort du Legs fiélon 2024 (Charisme, DD 13 / +5 au niveau 5).
/// [castableWithSlot] faux pour le sort mineur du legs.
RacialInnateSpellTraits _legacyTraits({
  bool castableWithSlot = true,
  InnateSpellcasting? spellcasting = const InnateSpellcasting(
    abilityKey: 'cha',
    attackBonus: 5,
    saveDc: 13,
  ),
}) => RacialInnateSpellTraits(
  castableWithSlot: castableWithSlot,
  fromLineage: true,
  abilityRule: 'int|wis|cha',
  spellcasting: spellcasting,
);

/// Legs abyssal : sort mineur, niveau 3 (sort de niveau 1), niveau 5 (sort
/// de niveau 2).
CharacterSpellEntry _poisonSpray({InnateSpellcasting? spellcasting}) => _spell(
  id: 10,
  name: 'Aspersion empoisonnée',
  level: 0,
  status: SpellStatus.innate,
  racialInnate: spellcasting == null
      ? _legacyTraits(castableWithSlot: false)
      : _legacyTraits(castableWithSlot: false, spellcasting: spellcasting),
);

CharacterSpellEntry _ray({
  SpellStatus status = SpellStatus.innate,
  Set<int> sourceClassIds = const {},
  SpellGrantSource? grantSource,
  int spent = 0,
}) => _spell(
  id: 11,
  name: 'Rayon empoisonné',
  status: status,
  sourceClassIds: sourceClassIds,
  grantSource: grantSource,
  hasInnateRoute: true,
  innateUsesSpent: spent,
  racialInnate: _legacyTraits(),
);

CharacterSpellEntry _holdPerson({int spent = 0}) => _spell(
  id: 12,
  name: 'Immobilisation de personne',
  level: 2,
  status: SpellStatus.innate,
  innateUsesSpent: spent,
  racialInnate: _legacyTraits(),
);

/// Tieffelin (`races.id` 9), Int 18, Cha 14. `classes.id` réels dans les
/// tests du legs : Clerc 3, Occultiste 10, Magicien 11.
CharacterDetail _tiefling({
  List<CharacterDetailClassRow>? classes,
  required List<CharacterSpellEntry> spells,
  List<CharacterSpellSlot> spellSlots = const [],
  int? raceId = 9,
  String edition = '2024',
}) => _detail(
  classes: classes ?? [_row('Magicien', 5, classId: 11)],
  abilityScores: const {'int': 18, 'wis': 12, 'cha': 14},
  spells: spells,
  spellSlots: spellSlots,
  raceId: raceId,
  edition: edition,
);

List<String> _names(ReadySpellsGroup group) => [
  for (final level in group.levels)
    for (final spell in level.spells) spell.name,
];

/// Contenu comparable d'une liste de groupes.
List<Object?> _summary(List<ReadySpellsGroup> groups) => [
  for (final group in groups)
    (
      group.isFiendishLegacy,
      group.stats?.saveDc,
      group.legacySpellcasting?.saveDc,
      _names(group).join('|'),
    ),
];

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

  group('ReadySpellsGrouper (Legs fiélon 2024, ticket Nexus #403)', () {
    test('Magicien 5 abyssal, sorts purement innés : dernier groupe à part, '
        'DD 13 / +5 au Charisme, groupe de classe vide conservé', () {
      final groups = ReadySpellsGrouper.group(
        _tiefling(spells: [_holdPerson(), _ray(), _poisonSpray()]),
      );

      expect(groups, hasLength(2));
      expect(groups.first.isFiendishLegacy, isFalse);
      expect(groups.first.stats!.saveDc, 15);
      expect(groups.first.stats!.attackBonus, 7);
      expect(groups.first.isEmpty, isTrue);

      final legacy = groups.last;
      expect(legacy.isFiendishLegacy, isTrue);
      expect(legacy.stats, isNull);
      expect(legacy.legacySpellcasting!.abilityKey, 'cha');
      expect(legacy.legacySpellcasting!.saveDc, 13);
      expect(legacy.legacySpellcasting!.attackBonus, 5);
      expect([for (final level in legacy.levels) level.level], [0, 1, 2]);
      expect(_names(legacy), [
        'Aspersion empoisonnée',
        'Rayon empoisonné',
        'Immobilisation de personne',
      ]);
    });

    test('niveau 1 : sort mineur du legs seul, DD 12 / +4', () {
      final legacy = ReadySpellsGrouper.group(
        _tiefling(
          classes: [_row('Magicien', 1, classId: 11)],
          spells: [
            _poisonSpray(
              spellcasting: const InnateSpellcasting(
                abilityKey: 'cha',
                attackBonus: 4,
                saveDc: 12,
              ),
            ),
          ],
        ),
      ).last;

      expect(_names(legacy), ['Aspersion empoisonnée']);
      expect(legacy.legacySpellcasting!.saveDc, 12);
      expect(legacy.legacySpellcasting!.attackBonus, 4);
    });

    test('Magicien 3 chtonien : sort mineur + sort de niveau 1, DD 12 / +4 '
        'au Charisme', () {
      final spellcasting = InnateSpellcasting.compute(
        abilityKey: 'cha',
        abilityScores: const {'cha': 14},
        proficiencyBonus: 2,
      );
      final legacy = ReadySpellsGrouper.group(
        _tiefling(
          classes: [_row('Magicien', 3, classId: 11)],
          spells: [
            _spell(
              id: 21,
              name: 'Simulacre de vie',
              status: SpellStatus.innate,
              racialInnate: _legacyTraits(spellcasting: spellcasting),
            ),
            _spell(
              id: 20,
              name: 'Contact glacial',
              level: 0,
              status: SpellStatus.innate,
              racialInnate: _legacyTraits(
                castableWithSlot: false,
                spellcasting: spellcasting,
              ),
            ),
          ],
        ),
      ).last;

      expect(legacy.isFiendishLegacy, isTrue);
      expect(_names(legacy), ['Contact glacial', 'Simulacre de vie']);
      expect(legacy.legacySpellcasting!.saveDc, 12);
      expect(legacy.legacySpellcasting!.attackBonus, 4);
    });

    test('sort mineur du legs aussi connu par la classe (Occultiste 5 '
        'chtonien) : groupe de classe seul', () {
      final groups = ReadySpellsGrouper.group(
        _tiefling(
          classes: [_row('Occultiste', 5, classId: 10)],
          spells: [
            _spell(
              id: 20,
              name: 'Contact glacial',
              level: 0,
              status: SpellStatus.known,
              requiresPreparation: false,
              sourceClassIds: {10},
              hasInnateRoute: true,
              racialInnate: _legacyTraits(
                castableWithSlot: false,
                spellcasting: InnateSpellcasting.compute(
                  abilityKey: 'cha',
                  abilityScores: const {'cha': 14},
                  proficiencyBonus: 3,
                ),
              ),
            ),
          ],
        ),
      );

      expect(groups.single.stats!.className, 'Occultiste');
      expect(groups.single.stats!.saveDc, 13);
      expect(_names(groups.single), ['Contact glacial']);
    });

    test('usages gratuits dépensés et emplacements épuisés : affichage '
        'identique', () {
      final fresh = ReadySpellsGrouper.group(
        _tiefling(
          spells: [_poisonSpray(), _ray(), _holdPerson()],
          spellSlots: const [
            CharacterSpellSlot(level: 1, total: 4, used: 0),
            CharacterSpellSlot(level: 2, total: 3, used: 0),
          ],
        ),
      );
      final spent = ReadySpellsGrouper.group(
        _tiefling(
          spells: [_poisonSpray(), _ray(spent: 1), _holdPerson(spent: 1)],
          spellSlots: const [
            CharacterSpellSlot(level: 1, total: 4, used: 4),
            CharacterSpellSlot(level: 2, total: 3, used: 3),
          ],
        ),
      );

      expect(_summary(spent), _summary(fresh));
      expect(_names(spent.last), hasLength(3));
    });

    test('seul sort du legs aussi préparé par le Magicien : groupe de classe '
        'seul (DD 15), legs absent, carte toujours affichée', () {
      final detail = _tiefling(
        spells: [
          _ray(status: SpellStatus.prepared, sourceClassIds: {11}),
        ],
      );

      final group = ReadySpellsGrouper.group(detail).single;
      expect(group.isFiendishLegacy, isFalse);
      expect(group.stats!.saveDc, 15);
      expect(_names(group), ['Rayon empoisonné']);
      expect(ReadySpellsGrouper.hasContent(detail), isTrue);
    });

    test('un des sorts du legs préparé par le Magicien : les autres restent '
        'dans le legs', () {
      final groups = ReadySpellsGrouper.group(
        _tiefling(
          spells: [
            _poisonSpray(),
            _ray(status: SpellStatus.prepared, sourceClassIds: {11}),
            _holdPerson(),
          ],
        ),
      );

      expect(_summary(groups), [
        (false, 15, null, 'Rayon empoisonné'),
        (true, null, 13, 'Aspersion empoisonnée|Immobilisation de personne'),
      ]);
    });

    test('caractéristique portée par le seul sort passé dans la classe : DD '
        'du legs toujours résolu', () {
      final groups = ReadySpellsGrouper.group(
        _tiefling(
          spells: [
            _ray(status: SpellStatus.prepared, sourceClassIds: {11}),
            _spell(
              id: 12,
              name: 'Immobilisation de personne',
              level: 2,
              status: SpellStatus.innate,
              racialInnate: _legacyTraits(spellcasting: null),
            ),
          ],
        ),
      );

      expect(_names(groups.last), ['Immobilisation de personne']);
      expect(groups.last.legacySpellcasting!.saveDc, 13);
    });

    test('multiclassé, sort du legs préparé par le Clerc : groupe du Clerc '
        'seul', () {
      final groups = ReadySpellsGrouper.group(
        _tiefling(
          classes: [
            _row('Magicien', 3, classId: 11),
            _row('Clerc', 2, classId: 3),
          ],
          spells: [
            _ray(status: SpellStatus.prepared, sourceClassIds: {3}),
          ],
        ),
      );

      expect(groups, hasLength(2));
      expect(groups.first.isEmpty, isTrue);
      expect(groups.last.stats!.className, 'Clerc');
      expect(_names(groups.last), ['Rayon empoisonné']);
    });

    test('multiclassé, sort du legs partagé par les deux classes : dans '
        'chacune, legs absent', () {
      final groups = ReadySpellsGrouper.group(
        _tiefling(
          classes: [
            _row('Magicien', 3, classId: 11),
            _row('Clerc', 2, classId: 3),
          ],
          spells: [
            _ray(status: SpellStatus.prepared, sourceClassIds: {3, 11}),
          ],
        ),
      );

      expect(groups, hasLength(2));
      for (final group in groups) {
        expect(group.stats, isNotNull);
        expect(_names(group), ['Rayon empoisonné']);
      }
    });

    test('multiclassé, sort du legs préparé d\'origine inconnue : legs seul, '
        'groupe de secours absent', () {
      final groups = ReadySpellsGrouper.group(
        _tiefling(
          classes: [
            _row('Magicien', 3, classId: 11),
            _row('Clerc', 2, classId: 3),
          ],
          spells: [_ray(status: SpellStatus.prepared)],
        ),
      );

      expect(groups, hasLength(3));
      expect(groups[0].isEmpty, isTrue);
      expect(groups[1].isEmpty, isTrue);
      expect(groups[2].isFiendishLegacy, isTrue);
      expect(groups[2].legacySpellcasting!.saveDc, 13);
      expect(_names(groups[2]), ['Rayon empoisonné']);
    });

    test('Guerrier, sort du legs enregistré comme préparé : legs conservé, '
        'carte affichée', () {
      final detail = _tiefling(
        classes: [_row('Guerrier', 5)],
        spells: [_ray(status: SpellStatus.prepared)],
      );

      final group = ReadySpellsGrouper.group(detail).single;
      expect(group.isFiendishLegacy, isTrue);
      expect(_names(group), ['Rayon empoisonné']);
      expect(ReadySpellsGrouper.hasContent(detail), isTrue);
    });

    test('sort connu mais non préparé par le Magicien : legs seul', () {
      final groups = ReadySpellsGrouper.group(
        _tiefling(
          spells: [
            _ray(status: SpellStatus.known, sourceClassIds: {11}),
          ],
        ),
      );

      expect(groups.first.isEmpty, isTrue);
      expect(groups.last.isFiendishLegacy, isTrue);
      expect(_names(groups.last), ['Rayon empoisonné']);
    });

    test('sort aussi accordé par la sous-classe : groupe de classe seul', () {
      final groups = ReadySpellsGrouper.group(
        _tiefling(
          classes: [_row('Clerc', 5, classId: 3)],
          spells: [
            _ray(
              status: SpellStatus.prepared,
              grantSource: SpellGrantSource.domain,
            ),
          ],
        ),
      );

      expect(groups.single.stats!.className, 'Clerc');
      expect(_names(groups.single), ['Rayon empoisonné']);
    });

    test('multiclassé, sort purement inné dont l\'origine cite le Clerc : '
        'jamais ventilé, legs seul', () {
      final groups = ReadySpellsGrouper.group(
        _tiefling(
          classes: [
            _row('Magicien', 3, classId: 11),
            _row('Clerc', 2, classId: 3),
          ],
          spells: [
            _ray(sourceClassIds: {3}),
          ],
        ),
      );

      final nonEmpty = groups.where((group) => !group.isEmpty).toList();
      expect(nonEmpty, hasLength(1));
      expect(nonEmpty.single.isFiendishLegacy, isTrue);
    });

    test('multiclassé, sort du legs et sort ordinaire d\'origine inconnue : '
        'le legs vient après le groupe de secours, sans doublon', () {
      final groups = ReadySpellsGrouper.group(
        _tiefling(
          classes: [
            _row('Magicien', 3, classId: 11),
            _row('Clerc', 2, classId: 3),
          ],
          spells: [
            _ray(status: SpellStatus.prepared),
            _spell(id: 30, name: 'Origine inconnue'),
          ],
        ),
      );

      expect(groups, hasLength(4));
      expect(groups[2].stats, isNull);
      expect(groups[2].isFiendishLegacy, isFalse);
      expect(_names(groups[2]), ['Origine inconnue']);
      expect(groups[3].isFiendishLegacy, isTrue);
      expect(_names(groups[3]), ['Rayon empoisonné']);
    });

    test('multiclassé, sort inné et préparé d\'origine inconnue, hors Legs '
        'fiélon 2024 : reste dans le groupe de secours, jamais perdu', () {
      for (final (raceId, edition, spell) in [
        (9, '2014', _ray(status: SpellStatus.prepared)),
        (2, '2024', _ray(status: SpellStatus.prepared)),
        // Ancien cache, sans annotation raciale.
        (9, '2024', _spell(name: 'Rayon empoisonné', hasInnateRoute: true)),
      ]) {
        final groups = ReadySpellsGrouper.group(
          _tiefling(
            raceId: raceId,
            edition: edition,
            classes: [
              _row('Magicien', 3, classId: 11),
              _row('Clerc', 2, classId: 3),
            ],
            spells: [spell],
          ),
        );

        final group = groups.singleWhere((group) => !group.isEmpty);
        expect(group.stats, isNull);
        expect(group.isFiendishLegacy, isFalse);
        expect(_names(group), ['Rayon empoisonné']);
      }
    });

    test('caractéristique raciale à choisir : sorts présents, sans DD', () {
      final legacy = ReadySpellsGrouper.group(
        _tiefling(
          spells: [
            _spell(
              id: 11,
              name: 'Rayon empoisonné',
              status: SpellStatus.innate,
              racialInnate: _legacyTraits(spellcasting: null),
            ),
          ],
        ),
      ).last;

      expect(legacy.isFiendishLegacy, isTrue);
      expect(legacy.legacySpellcasting, isNull);
      expect(_names(legacy), ['Rayon empoisonné']);
    });

    test('Guerrier Tieffelin 2024 : contenu affichable, un seul groupe', () {
      final detail = _tiefling(
        classes: [_row('Guerrier', 5)],
        spells: [_poisonSpray(), _ray()],
      );

      expect(ReadySpellsGrouper.hasAnyCasterClass(detail), isFalse);
      expect(ReadySpellsGrouper.hasContent(detail), isTrue);
      final group = ReadySpellsGrouper.group(detail).single;
      expect(group.isFiendishLegacy, isTrue);
      expect(group.legacySpellcasting!.saveDc, 13);
    });

    test('Guerrier humain : aucun contenu', () {
      final detail = _tiefling(
        classes: [_row('Guerrier', 5)],
        raceId: 1,
        spells: const [],
      );

      expect(ReadySpellsGrouper.hasContent(detail), isFalse);
      expect(ReadySpellsGrouper.group(detail), isEmpty);
    });

    test('Tieffelin 2014 : jamais de groupe Legs fiélon, y compris avec un '
        'legs 2024 enregistré (castable_with_slot)', () {
      for (final traits in [
        const RacialInnateSpellTraits(
          castAtSpellLevel: 2,
          fromLineage: true,
          abilityRule: 'cha',
        ),
        _legacyTraits(),
      ]) {
        final detail = _tiefling(
          edition: '2014',
          classes: [_row('Guerrier', 5)],
          spells: [
            _spell(
              name: 'Représailles infernales',
              status: SpellStatus.innate,
              racialInnate: traits,
            ),
            _poisonSpray(),
          ],
        );
        expect(ReadySpellsGrouper.group(detail), isEmpty);
        expect(ReadySpellsGrouper.hasContent(detail), isFalse);
      }
    });

    test('autre race (Drow, Génasi, Gnome) : jamais de groupe Legs fiélon', () {
      // `races.id` : Elfe (Drow) 2, Gnome 6, Génasi 23.
      for (final raceId in [2, 6, 23]) {
        final detail = _tiefling(
          raceId: raceId,
          classes: [_row('Guerrier', 5)],
          spells: [_poisonSpray(), _ray()],
        );
        expect(ReadySpellsGrouper.group(detail), isEmpty);
        expect(ReadySpellsGrouper.hasContent(detail), isFalse);
      }
    });

    test('Thaumaturgie (sort mineur de la race, pas du legs) absente', () {
      final groups = ReadySpellsGrouper.group(
        _tiefling(
          spells: [
            _spell(
              id: 40,
              name: 'Thaumaturgie',
              level: 0,
              status: SpellStatus.innate,
              racialInnate: const RacialInnateSpellTraits(
                abilityRule: 'int|wis|cha',
              ),
            ),
            _ray(),
          ],
        ),
      );

      expect(_names(groups.last), ['Rayon empoisonné']);
      expect(groups.first.isEmpty, isTrue);
    });

    test('sort inné sans données raciales (racialInnate null), ou sans route '
        'innée : ignoré', () {
      final groups = ReadySpellsGrouper.group(
        _tiefling(
          spells: [
            _spell(id: 1, name: 'Sans données', status: SpellStatus.innate),
            _spell(
              id: 2,
              name: 'Sans route innée',
              status: SpellStatus.known,
              hasInnateRoute: false,
              racialInnate: _legacyTraits(),
            ),
          ],
        ),
      );

      expect(groups.single.isFiendishLegacy, isFalse);
      expect(groups.single.isEmpty, isTrue);
    });
  });
}
