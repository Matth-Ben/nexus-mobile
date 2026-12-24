// Tests unitaires des règles d'harmonisation (ticket Nexus #379, décisions de
// Matthias du 23/12/2026) : plafond réel (Artificier), prérequis à 3 états,
// disjonction, exemption de l'Artificier de niveau 14, doublon, état
// invalide, harmonisation requise par une infusion (D349), ruptures.

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/rules/spell_status.dart';
import 'package:personnages/features/characters/domain/attunement_prerequisites.dart';
import 'package:personnages/features/characters/domain/attunement_rules.dart';
import 'package:personnages/features/characters/domain/character_class_feature.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';
import 'package:personnages/features/characters/domain/known_infusion.dart';
import 'package:personnages/features/characters/domain/weapon_attack_calculator.dart';
import 'package:personnages/features/characters/domain/weapon_attack_profile.dart';

CharacterDetailClassRow _class(
  String name,
  int level, {
  int? id,
  String? subclass,
}) => CharacterDetailClassRow(
  classId: id ?? _classIds[name]!,
  className: name,
  level: level,
  isPrimary: true,
  savingThrowProficiencies: const [],
  hitDie: 8,
  subclassName: subclass,
);

const _classIds = {
  'Barde': 2,
  'Clerc': 3,
  'Druide': 4,
  'Guerrier': 5,
  'Paladin': 7,
  'Rôdeur': 8,
  'Roublard': 9,
  'Magicien': 11,
  'Artificier': 13,
};

CharacterDetail _detail({
  List<CharacterDetailClassRow> classes = const [],
  List<CharacterInventoryItem> inventory = const [],
  List<CharacterSpellEntry> spells = const [],
  List<KnownInfusion> knownInfusions = const [],
  List<CharacterClassFeature> classFeatures = const [],
  List<String> featNames = const [],
  int? raceId = 1,
  String? raceCustomText,
  int? alignmentId,
  String edition = '2014',
}) => CharacterDetail(
  id: 'c1',
  name: 'Test',
  edition: edition,
  classes: classes,
  currentHp: 10,
  maxHp: 10,
  temporaryHp: 0,
  abilityScores: const {'str': 10, 'dex': 10, 'con': 10},
  inventory: inventory,
  spells: spells,
  knownInfusions: knownInfusions,
  classFeatures: classFeatures,
  featNames: featNames,
  raceId: raceId,
  raceCustomText: raceCustomText,
  alignmentId: alignmentId,
);

CharacterInventoryItem _magic(
  String id, {
  int? itemId,
  String? name,
  bool attuned = false,
  AttunementPrerequisites? prerequisites,
  bool requiresAttunement = true,
  int? acBonus,
  String? acBonusKind,
  bool equipped = false,
}) => CharacterInventoryItem(
  id: id,
  itemId: itemId ?? int.parse(id.replaceAll(RegExp(r'\D'), '')),
  name: name ?? 'Objet $id',
  category: 'objet_magique',
  quantity: 1,
  equipped: equipped,
  requiresAttunement: requiresAttunement,
  isAttuned: attuned,
  attunementPrerequisites: prerequisites,
  acBonus: acBonus,
  acBonusKind: acBonusKind,
);

CharacterInventoryItem _custom(
  String id, {
  required String name,
  bool attuned = false,
}) => CharacterInventoryItem(
  id: id,
  name: name,
  quantity: 1,
  equipped: false,
  requiresAttunement: true,
  customRequiresAttunement: true,
  isAttuned: attuned,
);

AttunementPrerequisites _anyOf(List<AttunementPrerequisiteTerm> terms) =>
    AttunementPrerequisites(terms);

const _wizardTerm = AttunementPrerequisiteTerm(
  type: AttunementTermType.characterClass,
  referenceId: 11,
  referenceName: 'Magicien',
);
const _dwarfTerm = AttunementPrerequisiteTerm(
  type: AttunementTermType.species,
  referenceId: 7,
  referenceName: 'Nain',
);
const _spellcasterTerm = AttunementPrerequisiteTerm(
  type: AttunementTermType.spellcaster,
);
const _beltTerm = AttunementPrerequisiteTerm(
  type: AttunementTermType.attunedToItem,
  referenceId: 50,
  referenceName: 'Ceinturon des nains',
);
const _goodTerm = AttunementPrerequisiteTerm(
  type: AttunementTermType.alignment,
  alignmentIds: {1, 2, 3},
);

void main() {
  group('plafond (décision 6)', () {
    test('table : 3, puis 4/5/6 aux niveaux 10/14/18 d\'Artificier', () {
      final expected = <int, int>{
        0: 3,
        1: 3,
        9: 3,
        10: 4,
        13: 4,
        14: 5,
        17: 5,
        18: 6,
        20: 6,
      };
      for (final entry in expected.entries) {
        expect(
          AttunementRules.capFor(entry.key),
          entry.value,
          reason: 'niveau ${entry.key}',
        );
      }
    });

    test('CharacterDetail.attunementCap suit les niveaux d\'Artificier, '
        'multiclassage compris', () {
      expect(_detail(classes: [_class('Guerrier', 20)]).attunementCap, 3);
      expect(
        _detail(classes: [_class('Artificier', 10), _class('Guerrier', 4)])
            .attunementCap,
        4,
      );
      expect(_detail(classes: [_class('Artificier', 18)]).attunementCap, 6);
    });
  });

  group('lecture du jsonb', () {
    test('forme valide : termes typés, noms des références', () {
      final parsed = AttunementPrerequisites.parse(
        {
          'any_of': [
            {'type': 'class', 'class_id': 11},
            {'type': 'species', 'race_id': 7},
            {'type': 'spellcaster'},
            {
              'type': 'alignment',
              'alignment_ids': [1, 2],
            },
            {'type': 'attuned_to_item', 'item_id': 50},
          ],
        },
        raceNames: const {'7': 'Nain'},
        itemNames: const {'50': 'Ceinturon des nains'},
      )!;
      expect(parsed.anyOf.map((term) => term.type), [
        AttunementTermType.characterClass,
        AttunementTermType.species,
        AttunementTermType.spellcaster,
        AttunementTermType.alignment,
        AttunementTermType.attunedToItem,
      ]);
      expect(parsed.anyOf[0].referenceName, 'Magicien');
      expect(parsed.anyOf[1].referenceName, 'Nain');
      expect(parsed.anyOf[3].alignmentIds, {1, 2});
      expect(parsed.anyOf[4].referenceName, 'Ceinturon des nains');
    });

    test('null, forme inattendue ou any_of vide : aucun prérequis', () {
      expect(AttunementPrerequisites.parse(null), isNull);
      expect(AttunementPrerequisites.parse('texte'), isNull);
      expect(AttunementPrerequisites.parse({'any_of': []}), isNull);
    });

    test('terme inconnu ou mal formé : conservé comme « inconnu »', () {
      final parsed = AttunementPrerequisites.parse({
        'any_of': [
          {'type': 'level', 'min': 5},
          {'type': 'class'},
          'x',
        ],
      })!;
      expect(
        parsed.anyOf.map((term) => term.type),
        everyElement(AttunementTermType.unknown),
      );
    });

    test('identifiants référencés (noms à résoudre)', () {
      const raw = {
        'any_of': [
          {'type': 'species', 'race_id': 7},
          {'type': 'attuned_to_item', 'item_id': 50},
        ],
      };
      expect(AttunementPrerequisites.referencedRaceIds(raw), {7});
      expect(AttunementPrerequisites.referencedItemIds(raw), {50});
    });
  });

  group('évaluation de chaque type de terme', () {
    AttunementPrerequisiteStatus evaluate(
      AttunementPrerequisiteTerm term,
      AttunementCharacterContext context,
    ) => AttunementRules.evaluateTerm(term, context);

    test('classe : au moins un niveau dans la classe', () {
      expect(
        evaluate(_wizardTerm, const AttunementCharacterContext(classIds: {11})),
        AttunementPrerequisiteStatus.met,
      );
      expect(
        evaluate(_wizardTerm, const AttunementCharacterContext(classIds: {5})),
        AttunementPrerequisiteStatus.notMet,
      );
    });

    test('espèce : race_id égal ; race personnalisée/absente : non '
        'vérifiable', () {
      expect(
        evaluate(_dwarfTerm, const AttunementCharacterContext(raceId: 7)),
        AttunementPrerequisiteStatus.met,
      );
      expect(
        evaluate(_dwarfTerm, const AttunementCharacterContext(raceId: 3)),
        AttunementPrerequisiteStatus.notMet,
      );
      expect(
        evaluate(_dwarfTerm, const AttunementCharacterContext()),
        AttunementPrerequisiteStatus.unverifiable,
      );
    });

    test('lanceur de sorts', () {
      expect(
        evaluate(
          _spellcasterTerm,
          const AttunementCharacterContext(isSpellcaster: true),
        ),
        AttunementPrerequisiteStatus.met,
      );
      expect(
        evaluate(_spellcasterTerm, const AttunementCharacterContext()),
        AttunementPrerequisiteStatus.notMet,
      );
    });

    test('alignement : un des alignements ; absent : non vérifiable', () {
      expect(
        evaluate(_goodTerm, const AttunementCharacterContext(alignmentId: 2)),
        AttunementPrerequisiteStatus.met,
      );
      expect(
        evaluate(_goodTerm, const AttunementCharacterContext(alignmentId: 9)),
        AttunementPrerequisiteStatus.notMet,
      );
      expect(
        evaluate(_goodTerm, const AttunementCharacterContext()),
        AttunementPrerequisiteStatus.unverifiable,
      );
    });

    test('harmonisé à l\'objet X', () {
      expect(
        evaluate(
          _beltTerm,
          const AttunementCharacterContext(attunedCatalogItemIds: {50}),
        ),
        AttunementPrerequisiteStatus.met,
      );
      expect(
        evaluate(_beltTerm, const AttunementCharacterContext()),
        AttunementPrerequisiteStatus.notMet,
      );
    });

    test('terme inconnu : non vérifiable', () {
      expect(
        evaluate(
          const AttunementPrerequisiteTerm(type: AttunementTermType.unknown),
          const AttunementCharacterContext(),
        ),
        AttunementPrerequisiteStatus.unverifiable,
      );
    });
  });

  group('disjonction', () {
    const context = AttunementCharacterContext(classIds: {5}, raceId: 3);

    test('un terme rempli suffit', () {
      expect(
        AttunementRules.evaluate(
          _anyOf(const [_wizardTerm, _dwarfTerm, _goodTerm]),
          const AttunementCharacterContext(classIds: {11}),
        ),
        AttunementPrerequisiteStatus.met,
      );
    });

    test('aucun rempli mais un non vérifiable : non vérifiable', () {
      expect(
        AttunementRules.evaluate(
          _anyOf(const [_wizardTerm, _goodTerm]),
          context,
        ),
        AttunementPrerequisiteStatus.unverifiable,
      );
    });

    test('tous non remplis : non rempli', () {
      expect(
        AttunementRules.evaluate(
          _anyOf(const [_wizardTerm, _dwarfTerm]),
          context,
        ),
        AttunementPrerequisiteStatus.notMet,
      );
    });

    test('aucun prérequis : rempli ; objet personnalisé : non vérifiable', () {
      expect(
        AttunementRules.evaluate(null, context),
        AttunementPrerequisiteStatus.met,
      );
      expect(
        AttunementRules.evaluate(null, context, isCustom: true),
        AttunementPrerequisiteStatus.unverifiable,
      );
    });
  });

  group('Artificier niveau 14 (décision 6)', () {
    test('classe, espèce et lanceur de sorts réputés remplis au niveau 14, '
        'pas au 13', () {
      final prerequisites = _anyOf(const [_wizardTerm]);
      final at13 = AttunementRules.contextOf(
        _detail(classes: [_class('Artificier', 13)], raceId: 3),
      );
      final at14 = AttunementRules.contextOf(
        _detail(classes: [_class('Artificier', 14)], raceId: 3),
      );
      expect(
        AttunementRules.evaluate(prerequisites, at13),
        AttunementPrerequisiteStatus.notMet,
      );
      expect(
        AttunementRules.evaluate(prerequisites, at14),
        AttunementPrerequisiteStatus.met,
      );
      expect(
        AttunementRules.evaluateTerm(_dwarfTerm, at14),
        AttunementPrerequisiteStatus.met,
      );
      expect(
        AttunementRules.evaluateTerm(_spellcasterTerm, at14),
        AttunementPrerequisiteStatus.met,
      );
    });

    test('alignement et « harmonisé à l\'objet X » restent vérifiés', () {
      final at14 = AttunementRules.contextOf(
        _detail(classes: [_class('Artificier', 14)], alignmentId: 9),
      );
      expect(
        AttunementRules.evaluateTerm(_goodTerm, at14),
        AttunementPrerequisiteStatus.notMet,
      );
      expect(
        AttunementRules.evaluateTerm(_beltTerm, at14),
        AttunementPrerequisiteStatus.notMet,
      );
    });
  });

  group('lanceur de sorts', () {
    test('classes à incantation, paliers 2014/2024 des demi-lanceurs', () {
      expect(
        AttunementRules.isSpellcaster(
          _detail(classes: [_class('Magicien', 1)]),
        ),
        isTrue,
      );
      expect(
        AttunementRules.isSpellcaster(_detail(classes: [_class('Paladin', 1)])),
        isFalse,
      );
      expect(
        AttunementRules.isSpellcaster(_detail(classes: [_class('Paladin', 2)])),
        isTrue,
      );
      expect(
        AttunementRules.isSpellcaster(
          _detail(classes: [_class('Rôdeur', 1)], edition: '2024'),
        ),
        isTrue,
      );
      expect(
        AttunementRules.isSpellcaster(
          _detail(classes: [_class('Artificier', 1)]),
        ),
        isTrue,
      );
      expect(
        AttunementRules.isSpellcaster(
          _detail(classes: [_class('Guerrier', 5)]),
        ),
        isFalse,
      );
    });

    test('Chevalier occulte niveau 3, sort inné', () {
      expect(
        AttunementRules.isSpellcaster(
          _detail(
            classes: [_class('Guerrier', 3, subclass: 'Chevalier occulte')],
          ),
        ),
        isTrue,
      );
      expect(
        AttunementRules.isSpellcaster(
          _detail(
            classes: [_class('Guerrier', 5)],
            spells: const [
              CharacterSpellEntry(
                id: 1,
                name: 'Thaumaturgie',
                level: 0,
                school: 'transmutation',
                status: SpellStatus.innate,
              ),
            ],
          ),
        ),
        isTrue,
      );
    });
  });

  group('lanceur de sorts élargi (R1 du 24/12/2026 : ne jamais bloquer à '
      'tort)', () {
    AttunementPrerequisiteStatus spellcaster(CharacterDetail detail) =>
        AttunementRules.evaluate(
          _anyOf(const [_spellcasterTerm]),
          AttunementRules.contextOf(detail),
        );

    test('aptitude atteinte qui accorde un sort : lanceur', () {
      final detail = _detail(
        classes: [_class('Guerrier', 5)],
        classFeatures: const [
          CharacterClassFeature(
            id: 1,
            name: 'Mille formes',
            level: 3,
            innateSpellName: 'Déguisement',
          ),
        ],
      );
      expect(AttunementRules.isSpellcaster(detail), isTrue);
      expect(spellcaster(detail), AttunementPrerequisiteStatus.met);
    });

    test('don susceptible d\'accorder un sort : non vérifiable (jamais '
        'bloqué)', () {
      for (final feat in [
        'Initié à la magie',
        'Touché par les fées',
        "Touché par l'ombre",
        'Télékinésiste',
      ]) {
        expect(
          spellcaster(
            _detail(classes: [_class('Guerrier', 5)], featNames: [feat]),
          ),
          AttunementPrerequisiteStatus.unverifiable,
          reason: feat,
        );
      }
      expect(
        spellcaster(
          _detail(classes: [_class('Guerrier', 5)], featNames: ['Robuste']),
        ),
        AttunementPrerequisiteStatus.notMet,
      );
    });

    test('sous-classe susceptible d\'accorder un sort, à partir du niveau 3 '
        'de la classe', () {
      for (final (className, subclass) in [
        ('Guerrier', 'Archer arcanique'),
        ('Barbare', 'Géant'),
        ('Barbare', 'Guerrier totem'),
        ('Moine', "Voie de l'ombre"),
        ('Moine', 'Voie des quatre éléments'),
      ]) {
        expect(
          spellcaster(
            _detail(
              classes: [_class(className, 3, id: 99, subclass: subclass)],
            ),
          ),
          AttunementPrerequisiteStatus.unverifiable,
          reason: subclass,
        );
      }
      expect(
        spellcaster(
          _detail(
            classes: [
              _class('Guerrier', 2, id: 5, subclass: 'Archer arcanique'),
            ],
          ),
        ),
        AttunementPrerequisiteStatus.notMet,
      );
    });

    test('non vérifiable : éligible avec avertissement', () {
      final wand = _magic(
        'i1',
        prerequisites: _anyOf(const [_spellcasterTerm]),
      );
      final status = AttunementRules.statusOf(
        _detail(
          classes: [_class('Guerrier', 5)],
          featNames: const ['Initié à la magie'],
          inventory: [wand],
        ),
        wand,
      );
      expect(status.eligible, isTrue);
      expect(status.needsGmCheck, isTrue);
    });
  });

  group('éligibilité (statusOf)', () {
    test('plafond atteint : bloqué (invalides comptés)', () {
      final candidate = _magic('i9');
      final detail = _detail(
        classes: [_class('Guerrier', 5)],
        inventory: [
          _magic('i1', attuned: true),
          _magic('i2', attuned: true),
          _magic('i3', attuned: true).copyWithAttunementResolution(
            infusionRequiresAttunement: false,
            attunementInvalid: true,
          ),
          candidate,
        ],
      );
      final status = AttunementRules.statusOf(detail, candidate);
      expect(status.count, 3);
      expect(status.blockReason, AttunementBlockReason.cap);
      expect(status.eligible, isFalse);
    });

    test('doublon : même item_id déjà harmonisé', () {
      final copy = _magic('i2', itemId: 40);
      final detail = _detail(
        inventory: [_magic('i1', itemId: 40, attuned: true), copy],
      );
      expect(
        AttunementRules.statusOf(detail, copy).blockReason,
        AttunementBlockReason.duplicate,
      );
    });

    test('prérequis non rempli : bloqué ; non vérifiable : éligible avec '
        'avertissement', () {
      final wand = _magic(
        'i1',
        prerequisites: _anyOf(const [_spellcasterTerm]),
      );
      final fighter = _detail(
        classes: [_class('Guerrier', 5)],
        inventory: [wand],
      );
      expect(
        AttunementRules.statusOf(fighter, wand).blockReason,
        AttunementBlockReason.prerequisite,
      );

      final thrower = _magic('i2', prerequisites: _anyOf(const [_dwarfTerm]));
      final customRace = _detail(
        raceId: null,
        raceCustomText: 'Homme-lézard',
        inventory: [thrower],
      );
      final status = AttunementRules.statusOf(customRace, thrower);
      expect(status.eligible, isTrue);
      expect(status.needsGmCheck, isTrue);
    });

    test('objet personnalisé de même nom : éligible, avertissement non '
        'bloquant', () {
      final candidate = _custom('c2', name: 'Anneau de Protection');
      final detail = _detail(
        inventory: [
          _magic('i1', name: 'anneau de protection', attuned: true),
          candidate,
        ],
      );
      final status = AttunementRules.statusOf(detail, candidate);
      expect(status.eligible, isTrue);
      expect(status.sameNameAttunedItemName, 'anneau de protection');
    });

    test('déjà harmonisé : jamais bloqué', () {
      final attuned = _magic('i1', attuned: true);
      final detail = _detail(
        inventory: [
          attuned,
          _magic('i2', attuned: true),
          _magic('i3', attuned: true),
        ],
      );
      expect(AttunementRules.statusOf(detail, attuned).blockReason, isNull);
    });

    test('section du repos : éligibles, bloqués, plafond', () {
      final ok = _magic('i1');
      final blocked = _magic('i2', prerequisites: _anyOf(const [_wizardTerm]));
      final options = AttunementRules.restOptionsOf(
        _detail(classes: [_class('Guerrier', 2)], inventory: [ok, blocked]),
      );
      expect(options.isEmpty, isFalse);
      expect(options.atCap, isFalse);
      expect(options.eligible.map((entry) => entry.item.id), ['i1']);
      expect(options.blocked.map((entry) => entry.item.id), ['i2']);

      final empty = AttunementRules.restOptionsOf(
        _detail(inventory: [_magic('i1', attuned: true)]),
      );
      expect(empty.isEmpty, isTrue);
    });
  });

  group('harmonisation invalide (décision 3)', () {
    test('prérequis perdu : invalide, bonus magique suspendu, CA sans le '
        'bonus ; aucune écriture (seulement un état calculé)', () {
      final ring = _magic(
        'i1',
        attuned: true,
        equipped: true,
        prerequisites: _anyOf(const [_wizardTerm]),
        acBonus: 1,
        acBonusKind: 'toujours',
      );
      final resolved = AttunementRules.resolve(
        _detail(classes: [_class('Guerrier', 5)], inventory: [ring]),
      );
      final item = resolved.inventory.single;
      expect(item.isAttuned, isTrue);
      expect(item.attunementInvalid, isTrue);
      expect(item.hasActiveAttunement, isFalse);
      expect(resolved.invalidAttunedItems, hasLength(1));
      // CA 10 (Dex 10) : l'anneau ne donne plus son +1.
      expect(resolved.armorClass, 10);

      final valid = AttunementRules.resolve(
        _detail(classes: [_class('Magicien', 5)], inventory: [ring]),
      );
      expect(valid.inventory.single.attunementInvalid, isFalse);
      expect(valid.armorClass, 11);
    });

    test('non vérifiable : jamais invalide', () {
      final resolved = AttunementRules.resolve(
        _detail(
          raceId: null,
          inventory: [
            _magic(
              'i1',
              attuned: true,
              prerequisites: _anyOf(const [_dwarfTerm]),
            ),
            _custom('c1', name: 'Bague bricolée', attuned: true),
          ],
        ),
      );
      expect(resolved.invalidAttunedItems, isEmpty);
    });

    test('« harmonisé à l\'objet X » : valide tant que X l\'est', () {
      final belt = _magic('i50', itemId: 50, attuned: true);
      final thrower = _magic(
        'i60',
        attuned: true,
        prerequisites: _anyOf(const [_dwarfTerm, _beltTerm]),
      );
      final withBelt = AttunementRules.resolve(
        _detail(raceId: 3, inventory: [belt, thrower]),
      );
      expect(withBelt.invalidAttunedItems, isEmpty);

      final withoutBelt = AttunementRules.resolve(
        _detail(raceId: 3, inventory: [_magic('i50', itemId: 50), thrower]),
      );
      expect(withoutBelt.invalidAttunedItems.single.id, 'i60');
    });

    test('idempotent', () {
      final detail = _detail(
        classes: [_class('Guerrier', 5)],
        inventory: [
          _magic(
            'i1',
            attuned: true,
            prerequisites: _anyOf(const [_wizardTerm]),
          ),
        ],
      );
      final once = AttunementRules.resolve(detail);
      expect(
        AttunementRules.resolve(once).inventory.single.attunementInvalid,
        isTrue,
      );
    });
  });

  group('infusions (décision 5, D349)', () {
    const sword = CharacterInventoryItem(
      id: 'sword',
      itemId: 30,
      name: 'Épée longue',
      category: 'arme',
      quantity: 1,
      equipped: true,
      weaponProperties: CharacterInventoryWeaponProperties(
        damageDice: '1d8',
        damageType: 'tranchant',
        properties: [],
      ),
    );

    KnownInfusion infusion(
      String name, {
      bool requiresAttunement = false,
      String? on = 'sword',
    }) => KnownInfusion(
      characterClassOptionId: 'opt-$name',
      name: name,
      classOptionId: 1,
      assignedInventoryItemId: on,
      requiresAttunement: requiresAttunement,
    );

    test('infusion à harmonisation : l\'objet devient harmonisable et '
        'compte dans le plafond', () {
      final resolved = AttunementRules.resolve(
        _detail(
          classes: [_class('Artificier', 5)],
          inventory: const [sword],
          knownInfusions: [infusion('Arme radieuse', requiresAttunement: true)],
        ),
      );
      final item = resolved.inventory.single;
      expect(item.infusionRequiresAttunement, isTrue);
      expect(item.effectiveRequiresAttunement, isTrue);
      expect(AttunementRules.restCandidates(resolved), [item]);
    });

    test('+1 d\'Arme radieuse seulement si harmonisée ; Arme améliorée '
        'inconditionnelle', () {
      int attackOf(CharacterDetail detail) => WeaponAttackCalculator.statsFor(
        item: detail.inventory.single,
        abilityScores: detail.abilityScores,
        proficiencyTokens: const [],
        proficiencyBonus: 2,
        profile: WeaponAttackProfile.fromDetail(detail),
      )!.attackBonus;

      final notAttuned = AttunementRules.resolve(
        _detail(
          classes: [_class('Artificier', 5)],
          inventory: const [sword],
          knownInfusions: [infusion('Arme radieuse', requiresAttunement: true)],
        ),
      );
      final attuned = AttunementRules.resolve(
        _detail(
          classes: [_class('Artificier', 5)],
          inventory: [sword.copyWithPendingState(isAttuned: true)],
          knownInfusions: [infusion('Arme radieuse', requiresAttunement: true)],
        ),
      );
      final enhanced = AttunementRules.resolve(
        _detail(
          classes: [_class('Artificier', 5)],
          inventory: const [sword],
          knownInfusions: [infusion('Arme améliorée')],
        ),
      );
      // Mod 0, sans maîtrise : seul le bonus d'infusion compte.
      expect(attackOf(notAttuned), 0);
      expect(attackOf(attuned), 1);
      expect(attackOf(enhanced), 1);
    });

    test('réplique d\'objet magique : reconnue par son nom, harmonisation '
        'requise seulement si le joueur l\'a indiqué', () {
      const replica = KnownInfusion(
        characterClassOptionId: 'opt-r',
        name: "Réplique d'objet magique",
        assignedInventoryItemId: 'sword',
        replicaRequiresAttunement: true,
      );
      expect(replica.isReplica, isTrue);
      expect(replica.effectiveRequiresAttunement, isTrue);
      expect(
        const KnownInfusion(
          characterClassOptionId: 'opt-r',
          name: "Réplique d'objet magique",
        ).effectiveRequiresAttunement,
        isFalse,
      );
      // Valeur ignorée pour une autre infusion (jamais configurable).
      expect(
        const KnownInfusion(
          characterClassOptionId: 'opt-x',
          name: 'Arme améliorée',
          replicaRequiresAttunement: true,
        ).effectiveRequiresAttunement,
        isFalse,
      );

      final resolved = AttunementRules.resolve(
        _detail(
          classes: [_class('Artificier', 5)],
          inventory: const [sword],
          knownInfusions: const [replica],
        ),
      );
      expect(resolved.inventory.single.effectiveRequiresAttunement, isTrue);
    });

    test('réplique réaffectée au même objet sans harmonisation : rupture', () {
      final attunedSword = sword.copyWithPendingState(isAttuned: true);
      const replica = KnownInfusion(
        characterClassOptionId: 'opt-r',
        name: "Réplique d'objet magique",
        assignedInventoryItemId: 'sword',
        replicaRequiresAttunement: true,
      );
      expect(
        AttunementRules.inventoryIdsToUnattuneOnInfusionMove(
          inventory: [attunedSword],
          infusion: replica,
          newInventoryId: 'sword',
          newReplicaRequiresAttunement: false,
        ),
        {'sword'},
      );
      expect(
        AttunementRules.inventoryIdsToUnattuneOnInfusionMove(
          inventory: [attunedSword],
          infusion: replica,
          newInventoryId: 'sword',
          newReplicaRequiresAttunement: true,
        ),
        isEmpty,
      );
    });

    test('déplacement d\'une infusion à harmonisation : rupture sur l\'objet '
        'quitté, sauf s\'il requiert l\'harmonisation par lui-même', () {
      final attunedSword = sword.copyWithPendingState(isAttuned: true);
      final moving = infusion('Tir répété', requiresAttunement: true);
      expect(
        AttunementRules.inventoryIdsToUnattuneOnInfusionMove(
          inventory: [attunedSword],
          infusion: moving,
          newInventoryId: 'bow',
        ),
        {'sword'},
      );
      expect(
        AttunementRules.inventoryIdsToUnattuneOnInfusionMove(
          inventory: [attunedSword],
          infusion: moving,
          newInventoryId: 'sword',
        ),
        isEmpty,
      );
      expect(
        AttunementRules.inventoryIdsToUnattuneOnInfusionMove(
          inventory: [attunedSword],
          infusion: infusion('Arme améliorée'),
          newInventoryId: 'bow',
        ),
        isEmpty,
      );
      expect(
        AttunementRules.inventoryIdsToUnattuneOnInfusionMove(
          inventory: [_magic('sword', itemId: 30, attuned: true)],
          infusion: moving,
          newInventoryId: 'bow',
        ),
        isEmpty,
      );
    });
  });
}
