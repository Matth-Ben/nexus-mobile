import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/data/character_detail_row_mapper.dart';
import 'package:personnages/features/characters/domain/character_class_choice.dart';
import 'package:personnages/features/characters/domain/character_feat_summary.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/domain/character_racial_trait.dart';

Map<String, dynamic> _row({
  Object? raceId = 1,
  Object? subraceId,
  Object? lineageId,
  Object? backgroundId = 2,
  Object? alignmentId = 3,
  String? raceCustomText,
  List<Map<String, dynamic>> characterClasses = const [],
  List<Map<String, dynamic>> abilityScores = const [],
}) {
  return {
    'id': 'char-1',
    'name': 'Halltesse',
    'portrait_url': null,
    'xp': 1200,
    'current_hp': 18,
    'max_hp': 24,
    'temporary_hp': 5,
    'race_id': raceId,
    'subrace_id': subraceId,
    'lineage_id': lineageId,
    'race_custom_text': raceCustomText,
    'background_id': backgroundId,
    'alignment_id': alignmentId,
    'character_classes': characterClasses,
    'character_ability_scores': abilityScores,
  };
}

void main() {
  group('CharacterDetailRowMapper.collectXIds', () {
    test('collecte race/subrace/background/alignment en Set<String>', () {
      final row = _row(
        raceId: 1,
        subraceId: 4,
        backgroundId: 2,
        alignmentId: 3,
      );
      expect(CharacterDetailRowMapper.collectRaceIds(row), {'1'});
      expect(CharacterDetailRowMapper.collectSubraceIds(row), {'4'});
      expect(CharacterDetailRowMapper.collectBackgroundIds(row), {'2'});
      expect(CharacterDetailRowMapper.collectAlignmentIds(row), {'3'});
    });

    test('retourne un Set vide pour un id nul (race personnalisée...)', () {
      final row = _row(raceId: null, subraceId: null);
      expect(CharacterDetailRowMapper.collectRaceIds(row), isEmpty);
      expect(CharacterDetailRowMapper.collectSubraceIds(row), isEmpty);
    });

    test('collecte les class_id de toutes les lignes character_classes', () {
      final row = _row(
        characterClasses: const [
          {'class_id': 5, 'level': 3, 'is_primary': true},
          {'class_id': 7, 'level': 2, 'is_primary': false},
        ],
      );
      expect(CharacterDetailRowMapper.collectClassIds(row), {'5', '7'});
    });
  });

  group('CharacterDetailRowMapper.parseClasses', () {
    test('résout le nom de classe, les maîtrises de jets de sauvegarde, le '
        'dé de vie embarqués (relation classes.saving_throw_proficiencies/'
        'hit_die) et hit_dice_spent', () {
      final row = _row(
        characterClasses: [
          {
            'class_id': 5,
            'level': 3,
            'is_primary': true,
            'hit_dice_spent': 2,
            'classes': {
              'saving_throw_proficiencies': ['str', 'con'],
              'hit_die': 10,
            },
          },
        ],
      );

      final classes = CharacterDetailRowMapper.parseClasses(
        row,
        classNames: const {'5': 'Guerrier'},
      );

      expect(classes, hasLength(1));
      expect(classes.first.className, 'Guerrier');
      expect(classes.first.level, 3);
      expect(classes.first.isPrimary, isTrue);
      expect(classes.first.savingThrowProficiencies, ['str', 'con']);
      expect(classes.first.hitDie, 10);
      expect(classes.first.hitDiceSpent, 2);
    });

    test('un id sans nom résolu retombe sur un libellé générique, un dé de '
        'vie manquant reste null (jamais deviné, voir '
        'CharacterDetailClassRow.hitDie), hit_dice_spent absent retombe '
        'sur 0', () {
      final row = _row(
        characterClasses: const [
          {'class_id': 99, 'level': 1, 'is_primary': true},
        ],
      );
      final classes = CharacterDetailRowMapper.parseClasses(
        row,
        classNames: const {},
      );
      expect(classes.first.className, 'Classe #99');
      expect(classes.first.savingThrowProficiencies, isEmpty);
      expect(classes.first.hitDie, isNull);
      expect(classes.first.hitDiceSpent, 0);
    });

    test('ignore une ligne sans class_id exploitable', () {
      final row = _row(
        characterClasses: const [
          {'class_id': null, 'level': 1, 'is_primary': true},
        ],
      );
      expect(
        CharacterDetailRowMapper.parseClasses(row, classNames: const {}),
        isEmpty,
      );
    });

    test('résout armor_proficiencies/weapon_proficiencies embarqués '
        '(relation classes.armor_proficiencies/weapon_proficiencies)', () {
      final row = _row(
        characterClasses: [
          {
            'class_id': 5,
            'level': 3,
            'is_primary': true,
            'classes': {
              'armor_proficiencies': ['légère', 'intermédiaire', 'boucliers'],
              'weapon_proficiencies': ['courantes', 'martiales'],
            },
          },
        ],
      );

      final classes = CharacterDetailRowMapper.parseClasses(
        row,
        classNames: const {'5': 'Guerrier'},
      );

      expect(classes.first.armorProficiencies, [
        'légère',
        'intermédiaire',
        'boucliers',
      ]);
      expect(classes.first.weaponProficiencies, ['courantes', 'martiales']);
    });

    test('armor_proficiencies/weapon_proficiencies absents/de type '
        'inattendu replient sur une liste vide', () {
      final row = _row(
        characterClasses: const [
          {'class_id': 5, 'level': 3, 'is_primary': true},
        ],
      );
      final classes = CharacterDetailRowMapper.parseClasses(
        row,
        classNames: const {'5': 'Guerrier'},
      );
      expect(classes.first.armorProficiencies, isEmpty);
      expect(classes.first.weaponProficiencies, isEmpty);
    });
  });

  group('CharacterDetailRowMapper.mergeArmorProficiencyNames / '
      'mergeWeaponProficiencyNames', () {
    test('classe unique -> ses propres tokens, dans l\'ordre du tableau '
        'source', () {
      final classes = CharacterDetailRowMapper.parseClasses(
        _row(
          characterClasses: [
            {
              'class_id': 5,
              'level': 3,
              'is_primary': true,
              'classes': {
                'armor_proficiencies': ['légère', 'intermédiaire'],
                'weapon_proficiencies': ['courantes', 'martiales'],
              },
            },
          ],
        ),
        classNames: const {'5': 'Guerrier'},
      );

      expect(CharacterDetailRowMapper.mergeArmorProficiencyNames(classes), [
        'légère',
        'intermédiaire',
      ]);
      expect(CharacterDetailRowMapper.mergeWeaponProficiencyNames(classes), [
        'courantes',
        'martiales',
      ]);
    });

    test('multiclasse : tokens de la classe primaire d\'abord, puis les '
        'tokens de multiclassage des classes secondaires non déjà '
        'présents (dédup par égalité de chaîne exacte)', () {
      // Barde (primaire) : armor ['légère'], weapon [] (classe elle-même).
      // Guerrier (secondaire) : multiclassage ajoute armor
      // ['légère', 'intermédiaire', 'boucliers'] et weapon
      // ['courantes', 'martiales'] — 'légère' déjà présent doit être
      // dédupliqué, le reste ajouté dans l'ordre de la table.
      final classes = CharacterDetailRowMapper.parseClasses(
        _row(
          characterClasses: [
            {
              'class_id': 1,
              'level': 3,
              'is_primary': true,
              'classes': {
                'armor_proficiencies': ['légère'],
                'weapon_proficiencies': <String>[],
              },
            },
            {
              'class_id': 2,
              'level': 2,
              'is_primary': false,
              'classes': {
                'armor_proficiencies': ['légère'],
                'weapon_proficiencies': ['courantes', 'martiales'],
              },
            },
          ],
        ),
        classNames: const {'1': 'Barde', '2': 'Guerrier'},
      );

      expect(CharacterDetailRowMapper.mergeArmorProficiencyNames(classes), [
        'légère',
        'intermédiaire',
        'boucliers',
      ]);
      expect(CharacterDetailRowMapper.mergeWeaponProficiencyNames(classes), [
        'courantes',
        'martiales',
      ]);
    });

    test('3 classes : la primaire d\'abord, puis chaque secondaire ajoute '
        'ses propres tokens de multiclassage non déjà présents (dédup '
        'croisée entre 2 classes secondaires)', () {
      // Occultiste (primaire) : armor ['légère'], weapon ['courantes'].
      // Guerrier (secondaire 1) : multiclassage ajoute
      // ['intermédiaire', 'boucliers'] (armor, 'légère' déjà présent) et
      // ['martiales'] (weapon, 'courantes' déjà présent).
      // Moine (secondaire 2) : multiclassage n'ajoute rien en armure
      // (liste vide) et ajoute 'épées courtes' en arme ('courantes' déjà
      // présent depuis la primaire).
      final classes = CharacterDetailRowMapper.parseClasses(
        _row(
          characterClasses: [
            {
              'class_id': 1,
              'level': 5,
              'is_primary': true,
              'classes': {
                'armor_proficiencies': ['légère'],
                'weapon_proficiencies': ['courantes'],
              },
            },
            {
              'class_id': 2,
              'level': 2,
              'is_primary': false,
              'classes': {
                'armor_proficiencies': ['légère', 'intermédiaire', 'lourde'],
                'weapon_proficiencies': ['courantes', 'martiales'],
              },
            },
            {
              'class_id': 3,
              'level': 1,
              'is_primary': false,
              'classes': {
                'armor_proficiencies': <String>[],
                'weapon_proficiencies': ['courantes', 'épées courtes'],
              },
            },
          ],
        ),
        classNames: const {'1': 'Occultiste', '2': 'Guerrier', '3': 'Moine'},
      );

      expect(CharacterDetailRowMapper.mergeArmorProficiencyNames(classes), [
        'légère',
        'intermédiaire',
        'boucliers',
      ]);
      expect(CharacterDetailRowMapper.mergeWeaponProficiencyNames(classes), [
        'courantes',
        'martiales',
        'épées courtes',
      ]);
    });

    test('liste vide si aucune classe', () {
      expect(
        CharacterDetailRowMapper.mergeArmorProficiencyNames(const []),
        isEmpty,
      );
      expect(
        CharacterDetailRowMapper.mergeWeaponProficiencyNames(const []),
        isEmpty,
      );
    });
  });

  group('CharacterDetailRowMapper.parseAbilityScores', () {
    test('construit {ability_id: score}', () {
      final row = _row(
        abilityScores: const [
          {'ability_id': 'str', 'score': 16},
          {'ability_id': 'dex', 'score': 12},
        ],
      );
      expect(CharacterDetailRowMapper.parseAbilityScores(row), {
        'str': 16,
        'dex': 12,
      });
    });

    test('ignore une ligne sans ability_id/score exploitable', () {
      final row = _row(
        abilityScores: const [
          {'ability_id': null, 'score': 16},
          {'ability_id': 'dex', 'score': null},
        ],
      );
      expect(CharacterDetailRowMapper.parseAbilityScores(row), isEmpty);
    });
  });

  group('CharacterDetailRowMapper.toCharacterDetail', () {
    test('construit un CharacterDetail complet avec tous les noms résolus', () {
      final row = _row(
        raceId: 1,
        subraceId: 4,
        lineageId: 31,
        backgroundId: 2,
        alignmentId: 3,
        characterClasses: [
          {
            'class_id': 5,
            'level': 3,
            'is_primary': true,
            'classes': {
              'saving_throw_proficiencies': ['str', 'con'],
            },
          },
        ],
        abilityScores: const [
          {'ability_id': 'str', 'score': 16},
        ],
      );

      final detail = CharacterDetailRowMapper.toCharacterDetail(
        row,
        raceNames: const {'1': 'Elfe'},
        subraceNames: const {'4': 'Haut-elfe'},
        classNames: const {'5': 'Guerrier'},
        backgroundNames: const {'2': 'Noble'},
        alignmentNames: const {'3': 'Loyal Bon'},
      );

      expect(detail.id, 'char-1');
      expect(detail.name, 'Halltesse');
      expect(detail.raceName, 'Elfe');
      expect(
        detail.raceId,
        1,
        reason:
            'passthrough depuis la ligne Supabase brute, consommé par '
            'RacialInnateSpellRepository (sorts innés raciaux)',
      );
      expect(detail.subraceId, 4);
      expect(
        detail.lineageId,
        31,
        reason:
            'passthrough depuis la ligne Supabase brute, consommé par '
            'RacialInnateSpellRepository (sorts innés de la lignée choisie)',
      );
      expect(detail.subraceName, 'Haut-elfe');
      expect(detail.backgroundName, 'Noble');
      expect(detail.alignmentName, 'Loyal Bon');
      expect(detail.currentHp, 18);
      expect(detail.maxHp, 24);
      expect(detail.temporaryHp, 5);
      expect(detail.classes.single.className, 'Guerrier');
      expect(detail.abilityScores, {'str': 16});
      // Colonnes absentes de `_row(...)` -> repli à 0, même règle que
      // xp/current_hp/etc.
      expect(detail.currencyGp, 0);
      expect(detail.currencyPp, 0);
      expect(detail.currencyEp, 0);
      expect(detail.currencySp, 0);
      expect(detail.currencyCp, 0);
    });

    test('résout la monnaie (currency_gp/pp/ep/sp/cp) directement depuis la '
        'ligne, sans dépendre d\'une requête supplémentaire', () {
      final row = _row();
      row['currency_gp'] = 42;
      row['currency_pp'] = 2;
      row['currency_ep'] = 3;
      row['currency_sp'] = 6;
      row['currency_cp'] = 14;

      final detail = CharacterDetailRowMapper.toCharacterDetail(
        row,
        raceNames: const {},
        subraceNames: const {},
        classNames: const {},
        backgroundNames: const {},
        alignmentNames: const {},
      );

      expect(detail.currencyGp, 42);
      expect(detail.currencyPp, 2);
      expect(detail.currencyEp, 3);
      expect(detail.currencySp, 6);
      expect(detail.currencyCp, 14);
    });

    test('inventory est transmis tel quel quand fourni', () {
      final row = _row();
      const inventory = [
        CharacterInventoryItem(
          id: 'inv-1',
          itemId: 1,
          name: 'Dague',
          category: 'arme',
          quantity: 2,
          equipped: false,
          totalWeight: 1,
        ),
      ];

      final detail = CharacterDetailRowMapper.toCharacterDetail(
        row,
        raceNames: const {},
        subraceNames: const {},
        classNames: const {},
        backgroundNames: const {},
        alignmentNames: const {},
        inventory: inventory,
      );

      expect(detail.inventory, inventory);
    });

    test('un id nul (race_id/background_id/alignment_id) reste non résolu', () {
      final row = _row(raceId: null, backgroundId: null, alignmentId: null);
      final detail = CharacterDetailRowMapper.toCharacterDetail(
        row,
        raceNames: const {},
        subraceNames: const {},
        classNames: const {},
        backgroundNames: const {},
        alignmentNames: const {},
      );
      expect(detail.raceName, isNull);
      expect(detail.backgroundName, isNull);
      expect(detail.alignmentName, isNull);
    });

    test('les listes de l\'onglet Compétences sont transmises telles quelles '
        'quand fournies', () {
      final row = _row();
      final detail = CharacterDetailRowMapper.toCharacterDetail(
        row,
        raceNames: const {},
        subraceNames: const {},
        classNames: const {},
        backgroundNames: const {},
        alignmentNames: const {},
        toolProficiencyNames: const ['Outils de forgeron'],
        knownLanguageNames: const ['Nain'],
      );
      expect(detail.toolProficiencyNames, ['Outils de forgeron']);
      expect(detail.knownLanguageNames, ['Nain']);
    });

    test('armorProficiencyNames/weaponProficiencyNames sont calculés à '
        'partir des classes embarquées (fusion multiclasse dédupliquée), '
        'sans requête ni paramètre supplémentaire', () {
      final row = _row(
        characterClasses: [
          {
            'class_id': 1,
            'level': 3,
            'is_primary': true,
            'classes': {
              'armor_proficiencies': ['légère'],
              'weapon_proficiencies': <String>[],
            },
          },
          {
            'class_id': 2,
            'level': 2,
            'is_primary': false,
            'classes': {
              'armor_proficiencies': ['légère'],
              'weapon_proficiencies': ['courantes', 'martiales'],
            },
          },
        ],
      );

      final detail = CharacterDetailRowMapper.toCharacterDetail(
        row,
        raceNames: const {},
        subraceNames: const {},
        classNames: const {'1': 'Barde', '2': 'Guerrier'},
        backgroundNames: const {},
        alignmentNames: const {},
      );

      expect(detail.armorProficiencyNames, [
        'légère',
        'intermédiaire',
        'boucliers',
      ]);
      expect(detail.weaponProficiencyNames, ['courantes', 'martiales']);
    });
  });

  group('CharacterDetailRowMapper — onglet Compétences', () {
    test('collectClassIdsRaw collecte les class_id en Set<int>', () {
      final row = _row(
        characterClasses: const [
          {'class_id': 5, 'level': 3, 'is_primary': true},
          {'class_id': 7, 'level': 2, 'is_primary': false},
          {'class_id': 5, 'level': 3, 'is_primary': true},
        ],
      );
      expect(CharacterDetailRowMapper.collectClassIdsRaw(row), {5, 7});
    });

    test('collectClassLevels construit {class_id: level}', () {
      final row = _row(
        characterClasses: const [
          {'class_id': 5, 'level': 3, 'is_primary': true},
          {'class_id': 7, 'level': 2, 'is_primary': false},
        ],
      );
      expect(CharacterDetailRowMapper.collectClassLevels(row), {
        '5': 3,
        '7': 2,
      });
    });

    test('collectSubclassIdsRaw collecte les subclass_id en Set<int>, '
        'ignore les lignes sans sous-classe choisie', () {
      final row = _row(
        characterClasses: const [
          {'class_id': 5, 'subclass_id': 13, 'level': 3, 'is_primary': true},
          {'class_id': 7, 'subclass_id': null, 'level': 2, 'is_primary': false},
        ],
      );
      expect(CharacterDetailRowMapper.collectSubclassIdsRaw(row), {13});
    });

    test('collectSubclassLevels construit {subclass_id: level de la classe '
        'qui porte cette sous-classe} — pas un niveau de sous-classe '
        'séparé, qui n\'existe pas en base', () {
      final row = _row(
        characterClasses: const [
          {'class_id': 5, 'subclass_id': 13, 'level': 6, 'is_primary': true},
          {'class_id': 7, 'subclass_id': null, 'level': 2, 'is_primary': false},
        ],
      );
      expect(CharacterDetailRowMapper.collectSubclassLevels(row), {'13': 6});
    });

    test('collectToolIds/parseToolProficiencyNames : custom_text prioritaire '
        'sur le nom résolu via translations, tool_id sans traduction résolue '
        'retombe sur un libellé générique', () {
      final rows = [
        {'tool_id': 1, 'custom_text': null},
        {'tool_id': null, 'custom_text': 'Outils de bricolage improvisés'},
        {'tool_id': 99, 'custom_text': null},
      ];

      expect(CharacterDetailRowMapper.collectToolIds(rows), {1, 99});

      final names = CharacterDetailRowMapper.parseToolProficiencyNames(
        rows,
        toolNames: const {'1': 'Outils de forgeron'},
      );
      expect(names, [
        'Outils de forgeron',
        'Outils de bricolage improvisés',
        'Outil #99',
      ]);
    });

    test(
      'collectLanguageIds/parseLanguageNames résolvent les noms de langues',
      () {
        final rows = [
          {'language_id': 1},
          {'language_id': 2},
        ];

        expect(CharacterDetailRowMapper.collectLanguageIds(rows), {1, 2});

        final names = CharacterDetailRowMapper.parseLanguageNames(
          rows,
          languageNames: const {'1': 'Commun', '2': 'Nain'},
        );
        expect(names, ['Commun', 'Nain']);
      },
    );

    test('parseSpellSlots construit un CharacterSpellSlot par ligne', () {
      final row = _row();
      row['character_spell_slots'] = [
        {'slot_level': 1, 'slots_total': 4, 'slots_used': 1},
        {'slot_level': 2, 'slots_total': 3, 'slots_used': 3},
      ];

      final slots = CharacterDetailRowMapper.parseSpellSlots(row);

      expect(slots, hasLength(2));
      expect(slots[0].level, 1);
      expect(slots[0].total, 4);
      expect(slots[0].used, 1);
      expect(slots[1].remaining, 0);
    });

    test('une ligne character_spell_slots sans slot_level est ignorée', () {
      final row = _row();
      row['character_spell_slots'] = [
        {'slot_level': null, 'slots_total': 4, 'slots_used': 1},
      ];

      expect(CharacterDetailRowMapper.parseSpellSlots(row), isEmpty);
    });

    test('parsePactSpellSlot construit un CharacterSpellSlot(isPact: true) '
        'depuis un objet unique (forme JSON réelle PostgREST pour cette '
        'relation 1-1, vérifiée contre le stack Supabase local)', () {
      final row = _row();
      row['character_pact_slots'] = {
        'slot_level': 2,
        'slots_total': 2,
        'slots_used': 1,
      };

      final slot = CharacterDetailRowMapper.parsePactSpellSlot(row);

      expect(slot, isNotNull);
      expect(slot!.level, 2);
      expect(slot.total, 2);
      expect(slot.used, 1);
      expect(slot.isPact, isTrue);
    });

    test('parsePactSpellSlot accepte aussi un tableau à un seul élément '
        '(défensif, cardinalité potentiellement ambiguë selon la version de '
        'PostgREST)', () {
      final row = _row();
      row['character_pact_slots'] = [
        {'slot_level': 1, 'slots_total': 1, 'slots_used': 0},
      ];

      final slot = CharacterDetailRowMapper.parsePactSpellSlot(row);

      expect(slot, isNotNull);
      expect(slot!.level, 1);
      expect(slot.isPact, isTrue);
    });

    test('parsePactSpellSlot retourne null si character_pact_slots est '
        'absent (pas d\'Occultiste, ou jamais recalculée)', () {
      final row = _row();

      expect(CharacterDetailRowMapper.parsePactSpellSlot(row), isNull);
    });

    test('parsePactSpellSlot retourne null si character_pact_slots est un '
        'tableau vide', () {
      final row = _row();
      row['character_pact_slots'] = <Map<String, dynamic>>[];

      expect(CharacterDetailRowMapper.parsePactSpellSlot(row), isNull);
    });

    test('parsePactSpellSlot retourne null si slot_level est absent '
        '(défensif, ne devrait jamais arriver)', () {
      final row = _row();
      row['character_pact_slots'] = {'slots_total': 2, 'slots_used': 0};

      expect(CharacterDetailRowMapper.parsePactSpellSlot(row), isNull);
    });
  });

  group('CharacterDetailRowMapper — onglet Histoire (9 champs texte)', () {
    test(
      'résout les 9 champs directement depuis la ligne quand renseignés',
      () {
        final row = _row();
        row['appearance_text'] = 'Cheveux argentés.';
        row['traits_text'] = 'Curieuse.';
        row['ideals_text'] = 'Le savoir avant tout.';
        row['bonds_text'] = 'Recherche un grimoire.';
        row['flaws_text'] = 'Trop curieuse.';
        row['backstory_text'] = 'Élevée dans une enclave.';
        row['allies_text'] = "L'Ordre des Archivistes.";
        row['features_text'] = 'Une cicatrice.';
        row['treasure_text'] = 'Un grimoire scellé.';

        final detail = CharacterDetailRowMapper.toCharacterDetail(
          row,
          raceNames: const {},
          subraceNames: const {},
          classNames: const {},
          backgroundNames: const {},
          alignmentNames: const {},
        );

        expect(detail.appearanceText, 'Cheveux argentés.');
        expect(detail.traitsText, 'Curieuse.');
        expect(detail.idealsText, 'Le savoir avant tout.');
        expect(detail.bondsText, 'Recherche un grimoire.');
        expect(detail.flawsText, 'Trop curieuse.');
        expect(detail.backstoryText, 'Élevée dans une enclave.');
        expect(detail.alliesText, "L'Ordre des Archivistes.");
        expect(detail.featuresText, 'Une cicatrice.');
        expect(detail.treasureText, 'Un grimoire scellé.');
      },
    );

    test('les 9 champs replient sur une chaîne vide quand absents/nuls de la '
        'ligne (colonnes `not null default \'\'` en base, jamais nulles en '
        'pratique, mais un repli défensif comme sur xp/current_hp)', () {
      final row = _row();
      row['appearance_text'] = null;

      final detail = CharacterDetailRowMapper.toCharacterDetail(
        row,
        raceNames: const {},
        subraceNames: const {},
        classNames: const {},
        backgroundNames: const {},
        alignmentNames: const {},
      );

      expect(detail.appearanceText, '');
      expect(detail.traitsText, '');
      expect(detail.idealsText, '');
      expect(detail.bondsText, '');
      expect(detail.flawsText, '');
      expect(detail.backstoryText, '');
      expect(detail.alliesText, '');
      expect(detail.featuresText, '');
      expect(detail.treasureText, '');
    });
  });

  group('CharacterDetailRowMapper — carte "Apparence physique" (7 champs)', () {
    test(
      'résout les 7 champs directement depuis la ligne quand renseignés',
      () {
        final row = _row();
        row['sexe'] = 'Femme';
        row['age'] = '124 ans';
        row['height'] = '1m70';
        row['weight'] = '58 kg';
        row['eyes'] = 'Argentés';
        row['skin'] = 'Pâle';
        row['hair'] = 'Argentés, tressés';

        final detail = CharacterDetailRowMapper.toCharacterDetail(
          row,
          raceNames: const {},
          subraceNames: const {},
          classNames: const {},
          backgroundNames: const {},
          alignmentNames: const {},
        );

        expect(detail.sexe, 'Femme');
        expect(detail.age, '124 ans');
        expect(detail.height, '1m70');
        expect(detail.weight, '58 kg');
        expect(detail.eyes, 'Argentés');
        expect(detail.skin, 'Pâle');
        expect(detail.hair, 'Argentés, tressés');
      },
    );

    test('les 7 champs replient sur une chaîne vide quand absents/nuls de la '
        'ligne (colonnes `text` nullables sans défaut en base, à la '
        'différence des colonnes `*_text` de l\'onglet Histoire ci-dessus, '
        'mais même repli défensif côté modèle)', () {
      final row = _row();

      final detail = CharacterDetailRowMapper.toCharacterDetail(
        row,
        raceNames: const {},
        subraceNames: const {},
        classNames: const {},
        backgroundNames: const {},
        alignmentNames: const {},
      );

      expect(detail.sexe, '');
      expect(detail.age, '');
      expect(detail.height, '');
      expect(detail.weight, '');
      expect(detail.eyes, '');
      expect(detail.skin, '');
      expect(detail.hair, '');
    });
  });

  // Chantier "choix d'édition 2014/2024 par personnage".
  group('CharacterDetailRowMapper — edition', () {
    test('edition absente de la ligne -> \'2014\' (repli défensif pour un '
        'ancien cache hors-ligne écrit avant l\'introduction de cette '
        'colonne, même rationale que isDead/currencyGp)', () {
      final row = _row();

      final detail = CharacterDetailRowMapper.toCharacterDetail(
        row,
        raceNames: const {},
        subraceNames: const {},
        classNames: const {},
        backgroundNames: const {},
        alignmentNames: const {},
      );

      expect(detail.edition, '2014');
    });

    test('edition = \'2024\' en base est bien remontée telle quelle', () {
      final row = _row();
      row['edition'] = '2024';

      final detail = CharacterDetailRowMapper.toCharacterDetail(
        row,
        raceNames: const {},
        subraceNames: const {},
        classNames: const {},
        backgroundNames: const {},
        alignmentNames: const {},
      );

      expect(detail.edition, '2024');
    });
  });

  group('CharacterDetailRowMapper — is_dead/is_archived/inspiration/speed '
      '(onglet Personnage)', () {
    test('is_dead/is_archived/inspiration absents de la ligne -> false '
        '(repli sûr)', () {
      final row = _row();

      final detail = CharacterDetailRowMapper.toCharacterDetail(
        row,
        raceNames: const {},
        subraceNames: const {},
        classNames: const {},
        backgroundNames: const {},
        alignmentNames: const {},
      );

      expect(detail.isDead, isFalse);
      expect(detail.isArchived, isFalse);
      expect(detail.inspiration, isFalse);
    });

    test('is_dead/is_archived/inspiration à true sont bien remontés', () {
      final row = _row();
      row['is_dead'] = true;
      row['is_archived'] = true;
      row['inspiration'] = true;

      final detail = CharacterDetailRowMapper.toCharacterDetail(
        row,
        raceNames: const {},
        subraceNames: const {},
        classNames: const {},
        backgroundNames: const {},
        alignmentNames: const {},
      );

      expect(detail.isDead, isTrue);
      expect(detail.isArchived, isTrue);
      expect(detail.inspiration, isTrue);
    });

    test('armor_class_bonus absente de la ligne -> 0 (repli défensif pour '
        'un ancien cache hors-ligne écrit avant l\'introduction de cette '
        'colonne, même rationale qu\'edition)', () {
      final row = _row();

      final detail = CharacterDetailRowMapper.toCharacterDetail(
        row,
        raceNames: const {},
        subraceNames: const {},
        classNames: const {},
        backgroundNames: const {},
        alignmentNames: const {},
      );

      expect(detail.armorClassBonus, 0);
    });

    test('armor_class_bonus positif/négatif en base est bien remonté tel '
        'quel', () {
      final positiveRow = _row();
      positiveRow['armor_class_bonus'] = 2;
      final negativeRow = _row();
      negativeRow['armor_class_bonus'] = -3;

      final positiveDetail = CharacterDetailRowMapper.toCharacterDetail(
        positiveRow,
        raceNames: const {},
        subraceNames: const {},
        classNames: const {},
        backgroundNames: const {},
        alignmentNames: const {},
      );
      final negativeDetail = CharacterDetailRowMapper.toCharacterDetail(
        negativeRow,
        raceNames: const {},
        subraceNames: const {},
        classNames: const {},
        backgroundNames: const {},
        alignmentNames: const {},
      );

      expect(positiveDetail.armorClassBonus, 2);
      expect(negativeDetail.armorClassBonus, -3);
    });

    test('speed n\'est jamais lu depuis la ligne characters (colonne '
        'races.speed, résolue séparément par le dépôt) : toujours transmis '
        'tel quel via le paramètre [speed]', () {
      final row = _row();

      final withSpeed = CharacterDetailRowMapper.toCharacterDetail(
        row,
        raceNames: const {},
        subraceNames: const {},
        classNames: const {},
        backgroundNames: const {},
        alignmentNames: const {},
        speed: 9,
      );
      final withoutSpeed = CharacterDetailRowMapper.toCharacterDetail(
        row,
        raceNames: const {},
        subraceNames: const {},
        classNames: const {},
        backgroundNames: const {},
        alignmentNames: const {},
      );

      expect(withSpeed.speed, 9);
      expect(withoutSpeed.speed, isNull);
    });
  });

  group('CharacterDetailRowMapper.parseGalleryPhotos', () {
    test('mappe les lignes character_photos, triées du plus récent au plus '
        'ancien', () {
      final row = _row();
      row['character_photos'] = [
        {
          'id': 'photo-1',
          'url': 'https://example.com/1.png',
          'created_at': '2026-09-01T10:00:00Z',
        },
        {
          'id': 'photo-2',
          'url': 'https://example.com/2.png',
          'created_at': '2026-09-05T10:00:00Z',
        },
      ];

      final photos = CharacterDetailRowMapper.parseGalleryPhotos(row);

      expect(photos, hasLength(2));
      expect(photos[0].id, 'photo-2');
      expect(photos[1].id, 'photo-1');
    });

    test('absent de la ligne -> liste vide', () {
      expect(CharacterDetailRowMapper.parseGalleryPhotos(_row()), isEmpty);
    });

    test('une ligne sans id/url/created_at exploitable est ignorée', () {
      final row = _row();
      row['character_photos'] = [
        {'id': 'photo-1', 'url': null, 'created_at': '2026-09-01T10:00:00Z'},
        {
          'id': null,
          'url': 'https://example.com/2.png',
          'created_at': '2026-09-01T10:00:00Z',
        },
        {
          'id': 'photo-3',
          'url': 'https://example.com/3.png',
          'created_at': null,
        },
      ];

      expect(CharacterDetailRowMapper.parseGalleryPhotos(row), isEmpty);
    });

    test('toCharacterDetail expose bien galleryPhotos depuis la ligne', () {
      final row = _row();
      row['character_photos'] = [
        {
          'id': 'photo-1',
          'url': 'https://example.com/1.png',
          'created_at': '2026-09-01T10:00:00Z',
        },
      ];

      final detail = CharacterDetailRowMapper.toCharacterDetail(
        row,
        raceNames: const {},
        subraceNames: const {},
        classNames: const {},
        backgroundNames: const {},
        alignmentNames: const {},
      );

      expect(detail.galleryPhotos, hasLength(1));
      expect(detail.galleryPhotos.single.url, 'https://example.com/1.png');
    });
  });

  group('CharacterDetailRowMapper.parseJournalEntries', () {
    test('mappe les lignes character_journal_entries, triées du plus '
        'récent au plus ancien', () {
      final row = _row();
      row['character_journal_entries'] = [
        {
          'id': 'entry-1',
          'body': 'Première note.',
          'created_at': '2026-09-01T10:00:00Z',
        },
        {
          'id': 'entry-2',
          'body': 'Seconde note.',
          'created_at': '2026-09-05T10:00:00Z',
        },
      ];

      final entries = CharacterDetailRowMapper.parseJournalEntries(row);

      expect(entries, hasLength(2));
      expect(entries[0].id, 'entry-2');
      expect(entries[1].id, 'entry-1');
    });

    test('absent de la ligne -> liste vide', () {
      expect(CharacterDetailRowMapper.parseJournalEntries(_row()), isEmpty);
    });

    test('une ligne sans id/body/created_at exploitable est ignorée', () {
      final row = _row();
      row['character_journal_entries'] = [
        {'id': 'entry-1', 'body': null, 'created_at': '2026-09-01T10:00:00Z'},
        {'id': null, 'body': 'Note.', 'created_at': '2026-09-01T10:00:00Z'},
        {'id': 'entry-3', 'body': 'Note.', 'created_at': null},
      ];

      expect(CharacterDetailRowMapper.parseJournalEntries(row), isEmpty);
    });

    test('toCharacterDetail expose bien journalEntries depuis la ligne', () {
      final row = _row();
      row['character_journal_entries'] = [
        {
          'id': 'entry-1',
          'body': 'Première note.',
          'created_at': '2026-09-01T10:00:00Z',
        },
      ];

      final detail = CharacterDetailRowMapper.toCharacterDetail(
        row,
        raceNames: const {},
        subraceNames: const {},
        classNames: const {},
        backgroundNames: const {},
        alignmentNames: const {},
      );

      expect(detail.journalEntries, hasLength(1));
      expect(detail.journalEntries.single.body, 'Première note.');
    });
  });

  group('CharacterDetailRowMapper — gap de lecture (sous-classe/choix de '
      'classe/invocations/historique personnalisé, voir le README)', () {
    test('collectSubclassIds collecte les subclass_id non nuls des lignes '
        'character_classes', () {
      final row = _row(
        characterClasses: const [
          {'class_id': 5, 'subclass_id': 13, 'level': 3, 'is_primary': true},
          {'class_id': 7, 'subclass_id': null, 'level': 1, 'is_primary': false},
        ],
      );
      expect(CharacterDetailRowMapper.collectSubclassIds(row), {'13'});
    });

    test('parseClasses résout subclassName depuis subclassNames, null tant '
        'qu\'aucune sous-classe n\'est choisie (assistant de création ne le '
        'propose pas encore)', () {
      final row = _row(
        characterClasses: const [
          {'class_id': 5, 'subclass_id': 13, 'level': 3, 'is_primary': true},
          {'class_id': 7, 'subclass_id': null, 'level': 1, 'is_primary': false},
        ],
      );
      final classes = CharacterDetailRowMapper.parseClasses(
        row,
        classNames: const {'5': 'Barbare', '7': 'Guerrier'},
        subclassNames: const {'13': 'Guerrier totem'},
      );
      expect(classes[0].subclassName, 'Guerrier totem');
      expect(classes[1].subclassName, isNull);
    });

    test('parseClassChoices résout le nom de l\'aptitude (déjà présent dans '
        'featureNames, même map que la carte "APTITUDES DE CLASSE") + la '
        'valeur choisie telle quelle', () {
      final rows = [
        {'class_feature_id': 100, 'level': 1, 'chosen_value': 'Défense'},
        {'class_feature_id': 101, 'level': 1, 'chosen_value': 'Morts-vivants'},
      ];
      final choices = CharacterDetailRowMapper.parseClassChoices(
        rows,
        featureNames: const {'100': 'Style de combat', '101': 'Ennemi juré'},
      );
      expect(choices, hasLength(2));
      expect(choices[0].featureName, 'Style de combat');
      expect(choices[0].chosenValue, 'Défense');
      expect(choices[1].featureName, 'Ennemi juré');
      expect(choices[1].chosenValue, 'Morts-vivants');
    });

    test('parseClassChoices conserve la clé du pacte (utilisée pour les '
        'prérequis d\'invocations) et displayValue la traduit', () {
      final choices = CharacterDetailRowMapper.parseClassChoices(
        [
          {'class_feature_id': 261, 'level': 3, 'chosen_value': 'lame'},
        ],
        featureNames: const {'261': 'Faveur de pacte'},
      );
      expect(choices.single.featureName, 'Faveur de pacte');
      expect(choices.single.chosenValue, 'lame');
      expect(choices.single.displayValue, 'Pacte de la lame');
    });

    test('parseClassChoices ignore une ligne dont class_feature_id ne '
        'résout à aucun nom (ne devrait pas arriver)', () {
      final rows = [
        {'class_feature_id': 999, 'level': 1, 'chosen_value': 'Défense'},
      ];
      expect(
        CharacterDetailRowMapper.parseClassChoices(
          rows,
          featureNames: const {},
        ),
        isEmpty,
      );
    });

    test('collectInvocationIds/parseInvocationNames résolvent les noms '
        'd\'invocations occultistes connues', () {
      final rows = [
        {'invocation_id': 1},
        {'invocation_id': 2},
      ];
      expect(CharacterDetailRowMapper.collectInvocationIds(rows), {1, 2});

      final names = CharacterDetailRowMapper.parseInvocationNames(
        rows,
        invocationNames: const {
          '1': 'Décharge agonisante',
          '2': 'Vue démoniaque',
        },
      );
      expect(names, ['Décharge agonisante', 'Vue démoniaque']);
    });

    test('parseInvocationNames retombe sur un libellé générique pour un '
        'invocation_id sans traduction résolue', () {
      final names = CharacterDetailRowMapper.parseInvocationNames([
        {'invocation_id': 99},
      ], invocationNames: const {});
      expect(names, ['Invocation #99']);
    });

    test('raceChoiceRowsOf extrait la relation character_race_choices', () {
      final row = _row();
      row['character_race_choices'] = [
        {'kind': 'competence', 'skill_id': 5, 'tool_id': null},
      ];
      expect(CharacterDetailRowMapper.raceChoiceRowsOf(row), [
        {'kind': 'competence', 'skill_id': 5, 'tool_id': null},
      ]);
    });

    test('raceChoiceRowsOf : relation absente -> liste vide (ancien cache '
        'offline écrit avant cette carte)', () {
      expect(CharacterDetailRowMapper.raceChoiceRowsOf(_row()), isEmpty);
    });

    test('parseRaceSkillChoiceNames résout les noms via skillNames (même map '
        'que la carte "LES 18 COMPÉTENCES"), ignore les lignes kind=outil', () {
      final rows = [
        {'kind': 'competence', 'skill_id': 5, 'tool_id': null},
        {'kind': 'outil', 'skill_id': null, 'tool_id': 7},
      ];
      final names = CharacterDetailRowMapper.parseRaceSkillChoiceNames(
        rows,
        skillNames: const {'5': 'Persuasion'},
      );
      expect(names, ['Persuasion']);
    });

    test('parseRaceSkillChoiceNames ignore une ligne dont skill_id ne '
        'résout à aucun nom (ne devrait pas arriver)', () {
      final names = CharacterDetailRowMapper.parseRaceSkillChoiceNames([
        {'kind': 'competence', 'skill_id': 999, 'tool_id': null},
      ], skillNames: const {});
      expect(names, isEmpty);
    });

    test('parseRaceToolChoiceNames résout les noms via toolNames (même map '
        'que la carte "MAÎTRISES D\'OUTILS"), ignore les lignes kind='
        'competence', () {
      final rows = [
        {'kind': 'competence', 'skill_id': 5, 'tool_id': null},
        {'kind': 'outil', 'skill_id': null, 'tool_id': 7},
      ];
      final names = CharacterDetailRowMapper.parseRaceToolChoiceNames(
        rows,
        toolNames: const {'7': 'Outils de forgeron'},
      );
      expect(names, ['Outils de forgeron']);
    });

    test('parseRaceToolChoiceNames ignore une ligne dont tool_id ne résout à '
        'aucun nom (ne devrait pas arriver)', () {
      final names = CharacterDetailRowMapper.parseRaceToolChoiceNames([
        {'kind': 'outil', 'skill_id': null, 'tool_id': 999},
      ], toolNames: const {});
      expect(names, isEmpty);
    });

    test('toCharacterDetail expose raceSkillChoiceNames/raceToolChoiceNames '
        'tels quels quand fournis, listes vides par défaut (carte "CHOIX DE '
        'RACE")', () {
      final detail = CharacterDetailRowMapper.toCharacterDetail(
        _row(),
        raceNames: const {},
        subraceNames: const {},
        classNames: const {},
        backgroundNames: const {},
        alignmentNames: const {},
        raceSkillChoiceNames: const ['Persuasion', 'Tromperie'],
        raceToolChoiceNames: const ['Outils de forgeron'],
      );

      expect(detail.raceSkillChoiceNames, ['Persuasion', 'Tromperie']);
      expect(detail.raceToolChoiceNames, ['Outils de forgeron']);

      final withoutRaceChoices = CharacterDetailRowMapper.toCharacterDetail(
        _row(),
        raceNames: const {},
        subraceNames: const {},
        classNames: const {},
        backgroundNames: const {},
        alignmentNames: const {},
      );
      expect(withoutRaceChoices.raceSkillChoiceNames, isEmpty);
      expect(withoutRaceChoices.raceToolChoiceNames, isEmpty);
    });

    test('toCharacterDetail expose backgroundCustomText/classChoices/'
        'knownInvocationNames tels quels quand fournis, backgroundCustomText '
        'reste null par défaut', () {
      final row = _row();
      row['background_custom_text'] = 'Vagabond';

      final detail = CharacterDetailRowMapper.toCharacterDetail(
        row,
        raceNames: const {},
        subraceNames: const {},
        classNames: const {},
        backgroundNames: const {},
        alignmentNames: const {},
        classChoices: const [
          CharacterClassChoice(
            featureName: 'Style de combat',
            chosenValue: 'Défense',
          ),
        ],
        knownInvocationNames: const ['Vue démoniaque'],
      );

      expect(detail.backgroundCustomText, 'Vagabond');
      expect(detail.classChoices.single.chosenValue, 'Défense');
      expect(detail.knownInvocationNames, ['Vue démoniaque']);

      final withoutCustomText = CharacterDetailRowMapper.toCharacterDetail(
        _row(),
        raceNames: const {},
        subraceNames: const {},
        classNames: const {},
        backgroundNames: const {},
        alignmentNames: const {},
      );
      expect(withoutCustomText.backgroundCustomText, isNull);
      expect(withoutCustomText.classChoices, isEmpty);
      expect(withoutCustomText.knownInvocationNames, isEmpty);
    });
  });

  group('CharacterDetailRowMapper.parseRaceTraits', () {
    test('parse une liste de {name, description} en CharacterRacialTrait, '
        'ordre authored préservé (PAS de tri alphabétique)', () {
      final traits = CharacterDetailRowMapper.parseRaceTraits([
        {'name': 'Vision dans le noir', 'description': '12 mètres.'},
        {'name': 'Ancêtre draconique', 'description': 'Choisissez un type.'},
        {'name': 'Arme naturelle', 'description': 'Morsure 1d6.'},
      ]);

      expect(traits, hasLength(3));
      expect(traits[0].name, 'Vision dans le noir');
      expect(traits[1].name, 'Ancêtre draconique');
      expect(traits[2].name, 'Arme naturelle');
      expect(traits[2].description, 'Morsure 1d6.');
    });

    test('ignore une entrée sans "name" exploitable', () {
      final traits = CharacterDetailRowMapper.parseRaceTraits([
        {'description': 'Sans nom, ignorée.'},
        {'name': 'Résistance', 'description': 'Au poison.'},
      ]);

      expect(traits, hasLength(1));
      expect(traits.single.name, 'Résistance');
    });

    test('une description absente retombe sur une chaîne vide', () {
      final traits = CharacterDetailRowMapper.parseRaceTraits([
        {'name': 'Sans description'},
      ]);

      expect(traits.single.description, '');
    });

    test('null/type inattendu retombe sur une liste vide (race personnalisée '
        'ou sans trait)', () {
      expect(CharacterDetailRowMapper.parseRaceTraits(null), isEmpty);
      expect(
        CharacterDetailRowMapper.parseRaceTraits('pas une liste'),
        isEmpty,
      );
      expect(CharacterDetailRowMapper.parseRaceTraits(const []), isEmpty);
    });
  });

  group(
    'CharacterDetailRowMapper.parseRaceTraits — usage limité (ticket Project '
    '#7 #373)',
    () {
      test('un trait sans correspondance dans le catalogue reste passif '
          '(immense majorité des traits)', () {
        final traits = CharacterDetailRowMapper.parseRaceTraits(
          [
            {'name': 'Vision dans le noir', 'description': '12 mètres.'},
          ],
          limitedUseCatalog: const [
            {
              'id': 1,
              'trait_name': 'Mains guérisseuses',
              'uses_per_rest': {'amount': 1, 'rest_type': 'repos_long'},
              'counter_kind': 'repos',
              'min_level': null,
            },
          ],
        );

        expect(traits.single.isPassive, isTrue);
        expect(traits.single.id, 0);
      });

      test('"Mains guérisseuses" (Aasimar) : correspondance exacte de nom -> '
          'usesMax/restType/id résolus, minLevel nul', () {
        final traits = CharacterDetailRowMapper.parseRaceTraits(
          [
            {
              'name': 'Mains guérisseuses',
              'description': 'Vous pouvez soigner.',
            },
          ],
          limitedUseCatalog: const [
            {
              'id': 101,
              'trait_name': 'Mains guérisseuses',
              'uses_per_rest': {'amount': 1, 'rest_type': 'repos_long'},
              'counter_kind': 'repos',
              'min_level': null,
            },
          ],
        );

        final trait = traits.single;
        expect(trait.id, 101);
        expect(trait.usesMax, 1);
        expect(trait.restType, 'repos_long');
        expect(trait.minLevel, isNull);
        expect(trait.isPassive, isFalse);
      });

      test('"Révélation céleste" (Aasimar) : minLevel 3 résolu depuis le '
          'catalogue', () {
        final traits = CharacterDetailRowMapper.parseRaceTraits(
          [
            {
              'name': 'Révélation céleste',
              'description': 'À partir du niveau 3...',
            },
          ],
          limitedUseCatalog: const [
            {
              'id': 102,
              'trait_name': 'Révélation céleste',
              'uses_per_rest': {'amount': 1, 'rest_type': 'repos_long'},
              'counter_kind': 'repos',
              'min_level': 3,
            },
          ],
        );

        expect(traits.single.minLevel, 3);
        expect(traits.single.usesMax, 1);
      });

      test(
        'correspondance de nom insensible à la casse/aux espaces superflus',
        () {
          final traits = CharacterDetailRowMapper.parseRaceTraits(
            [
              {
                'name': '  mains guérisseuses  ',
                'description': 'Vous pouvez soigner.',
              },
            ],
            limitedUseCatalog: const [
              {
                'id': 101,
                'trait_name': 'Mains guérisseuses',
                'uses_per_rest': {'amount': 1, 'rest_type': 'repos_long'},
                'counter_kind': 'repos',
                'min_level': null,
              },
            ],
          );

          expect(traits.single.usesMax, 1);
        },
      );

      test('counter_kind != "repos" (ex. futur plafond_concurrence) : trait '
          'ignoré par ce rattachement, reste passif', () {
        final traits = CharacterDetailRowMapper.parseRaceTraits(
          [
            {
              'name': 'Mains guérisseuses',
              'description': 'Vous pouvez soigner.',
            },
          ],
          limitedUseCatalog: const [
            {
              'id': 101,
              'trait_name': 'Mains guérisseuses',
              'uses_per_rest': {'amount': 1, 'rest_type': 'repos_long'},
              'counter_kind': 'plafond_concurrence',
              'min_level': null,
            },
          ],
        );

        expect(traits.single.isPassive, isTrue);
      });

      test('usesRemaining résolu depuis la map {race_trait_limited_use_id: '
          'uses_remaining} par id, jamais par nom', () {
        final traits = CharacterDetailRowMapper.parseRaceTraits(
          [
            {
              'name': 'Mains guérisseuses',
              'description': 'Vous pouvez soigner.',
            },
          ],
          limitedUseCatalog: const [
            {
              'id': 101,
              'trait_name': 'Mains guérisseuses',
              'uses_per_rest': {'amount': 1, 'rest_type': 'repos_long'},
              'counter_kind': 'repos',
              'min_level': null,
            },
          ],
          usesRemaining: const {'101': 0},
        );

        expect(traits.single.usesRemaining, 0);
      });

      test('un trait passif (sans correspondance) n\'expose jamais de '
          'usesRemaining, même si la map en contient un pour son id par '
          'coïncidence', () {
        final traits = CharacterDetailRowMapper.parseRaceTraits(
          [
            {'name': 'Vision dans le noir', 'description': '12 mètres.'},
          ],
          usesRemaining: const {'0': 7},
        );

        expect(traits.single.usesRemaining, isNull);
      });
    },
  );

  group('CharacterDetailRowMapper.raceTraitUsesRowsOf/'
      'parseRaceTraitUsesRemaining (ticket Project #7 #373)', () {
    test('raceTraitUsesRowsOf : liste vide pour un ancien cache sans cette '
        'relation', () {
      expect(CharacterDetailRowMapper.raceTraitUsesRowsOf({}), isEmpty);
    });

    test('parseRaceTraitUsesRemaining : {race_trait_limited_use_id: '
        'uses_remaining}, une ligne sans id/uses_remaining exploitable est '
        'ignorée', () {
      final result = CharacterDetailRowMapper.parseRaceTraitUsesRemaining([
        {'race_trait_limited_use_id': 101, 'uses_remaining': 0},
        {'race_trait_limited_use_id': 102, 'uses_remaining': 1},
        {'uses_remaining': 5},
      ]);

      expect(result, {'101': 0, '102': 1});
    });
  });

  group('CharacterDetailRowMapper.preferredTraitsRaw (chantier différenciation '
      '2014/2024 pour les races, 24/10/2026)', () {
    test('entityRow null -> null (personnage sans race/sous-race)', () {
      expect(
        CharacterDetailRowMapper.preferredTraitsRaw(null, edition: '2024'),
        isNull,
      );
    });

    test('édition 2014 : traits (jamais traits_2024, même présent)', () {
      final row = {
        'traits': [
          {'name': '2014', 'description': '...'},
        ],
        'traits_2024': [
          {'name': '2024', 'description': '...'},
        ],
      };

      final raw = CharacterDetailRowMapper.preferredTraitsRaw(
        row,
        edition: '2014',
      );

      expect(CharacterDetailRowMapper.parseRaceTraits(raw).single.name, '2014');
    });

    test(
      'édition 2024, traits_2024 non nul : traits_2024 préféré à traits',
      () {
        final row = {
          'traits': [
            {'name': '2014', 'description': '...'},
          ],
          'traits_2024': [
            {'name': '2024', 'description': '...'},
          ],
        };

        final raw = CharacterDetailRowMapper.preferredTraitsRaw(
          row,
          edition: '2024',
        );

        expect(
          CharacterDetailRowMapper.parseRaceTraits(raw).single.name,
          '2024',
        );
      },
    );

    test('édition 2024, traits_2024 null (ex. Orc/Aasimar/Goliath, pas de '
        'contenu 2024 distinct) : retombe sur traits', () {
      final row = {
        'traits': [
          {'name': 'Seul contenu', 'description': '...'},
        ],
      };

      final raw = CharacterDetailRowMapper.preferredTraitsRaw(
        row,
        edition: '2024',
      );

      expect(
        CharacterDetailRowMapper.parseRaceTraits(raw).single.name,
        'Seul contenu',
      );
    });
  });

  group('CharacterDetailRowMapper.toCharacterDetail — racialTraits', () {
    test('race seule (sans sous-race) : traits de la race de base tels '
        'quels', () {
      final detail = CharacterDetailRowMapper.toCharacterDetail(
        _row(),
        raceNames: const {},
        subraceNames: const {},
        classNames: const {},
        backgroundNames: const {},
        alignmentNames: const {},
        racialTraits: const [
          CharacterRacialTrait(
            name: 'Vision dans le noir',
            description: '12 mètres.',
          ),
        ],
      );

      expect(detail.racialTraits, hasLength(1));
      expect(detail.racialTraits.single.name, 'Vision dans le noir');
    });

    test('race + sous-race : traits de la race de base d\'abord, puis ceux '
        'de la sous-race à la suite (ordre de concaténation à la charge de '
        'l\'appelant, voir SupabaseCharacterRepository._mapCharacterDetailPayload)', () {
      const baseTrait = CharacterRacialTrait(
        name: 'Résilience naine',
        description: 'Résistance au poison.',
      );
      const subraceTrait = CharacterRacialTrait(
        name: 'Nain des collines',
        description: '+1 point de vie par niveau.',
      );

      final detail = CharacterDetailRowMapper.toCharacterDetail(
        _row(subraceId: 5),
        raceNames: const {},
        subraceNames: const {},
        classNames: const {},
        backgroundNames: const {},
        alignmentNames: const {},
        racialTraits: const [baseTrait, subraceTrait],
      );

      expect(detail.racialTraits, [baseTrait, subraceTrait]);
    });

    test('absent -> liste vide (race personnalisée, ou ancien cache '
        'hors-ligne écrit avant ce champ)', () {
      final detail = CharacterDetailRowMapper.toCharacterDetail(
        _row(),
        raceNames: const {},
        subraceNames: const {},
        classNames: const {},
        backgroundNames: const {},
        alignmentNames: const {},
      );

      expect(detail.racialTraits, isEmpty);
    });
  });

  group('CharacterDetailRowMapper.parseFeatPrerequisiteTexts', () {
    test('extrait prerequisites->>\'text\' par id de don', () {
      final texts = CharacterDetailRowMapper.parseFeatPrerequisiteTexts([
        {
          'id': 10,
          'prerequisites': {'text': 'Force 13 ou plus.'},
        },
        {'id': 20, 'prerequisites': <String, dynamic>{}},
      ]);

      expect(texts, {'10': 'Force 13 ou plus.'});
    });

    test('ignore une ligne sans id, ou sans prerequisites exploitable', () {
      final texts = CharacterDetailRowMapper.parseFeatPrerequisiteTexts([
        {
          'prerequisites': {'text': 'Sans id, ignorée.'},
        },
        {'id': 30, 'prerequisites': null},
        {'id': 40},
      ]);

      expect(texts, isEmpty);
    });
  });

  group('CharacterDetailRowMapper.parseFeatActivations', () {
    test('extrait activation par id de don, ignore une ligne sans id/'
        'activation exploitable', () {
      final activations = CharacterDetailRowMapper.parseFeatActivations([
        {'id': 10, 'activation': 'action_bonus'},
        {'id': 20, 'activation': null},
        {'activation': 'reaction'},
      ]);

      expect(activations, {'10': 'action_bonus'});
    });
  });

  group('CharacterDetailRowMapper.parseFeatReactionTriggers', () {
    test('extrait reaction_trigger par id de don', () {
      final triggers = CharacterDetailRowMapper.parseFeatReactionTriggers([
        {'id': 10, 'reaction_trigger': 'Tu es touché par une attaque.'},
        {'id': 20, 'reaction_trigger': null},
      ]);

      expect(triggers, {'10': 'Tu es touché par une attaque.'});
    });
  });

  group('CharacterDetailRowMapper.parseFeatRanges', () {
    test('extrait range par id de don', () {
      final ranges = CharacterDetailRowMapper.parseFeatRanges([
        {'id': 10, 'range': '9 mètres'},
        {'id': 20, 'range': ''},
      ]);

      expect(ranges, {'10': '9 mètres'});
    });
  });

  group(
    'CharacterDetailRowMapper.parseFeatUsesMax (ticket Project #7 #372)',
    () {
      test('extrait uses_per_rest->>amount par id de don, ignore une ligne '
          'sans id/uses_per_rest/amount exploitable', () {
        final usesMax = CharacterDetailRowMapper.parseFeatUsesMax([
          {
            'id': 10,
            'uses_per_rest': {'amount': 3, 'rest_type': 'repos_long'},
          },
          {'id': 20, 'uses_per_rest': null},
          {
            'id': 30,
            'uses_per_rest': {'rest_type': 'repos_court'},
          },
          {
            'uses_per_rest': {'amount': 1},
          },
        ]);

        expect(usesMax, {'10': 3});
      });
    },
  );

  group('CharacterDetailRowMapper.parseFeatRestTypes (ticket Project #7 '
      '#372)', () {
    test('extrait uses_per_rest->>rest_type par id de don', () {
      final restTypes = CharacterDetailRowMapper.parseFeatRestTypes([
        {
          'id': 10,
          'uses_per_rest': {'amount': 1, 'rest_type': 'repos_court'},
        },
        {'id': 20, 'uses_per_rest': null},
      ]);

      expect(restTypes, {'10': 'repos_court'});
    });
  });

  group('CharacterDetailRowMapper.featUsesRowsOf/parseFeatUsesRemaining '
      '(ticket Project #7 #372)', () {
    test('featUsesRowsOf : relation absente -> liste vide (ancien cache '
        'hors-ligne écrit avant character_feat_uses)', () {
      expect(CharacterDetailRowMapper.featUsesRowsOf(const {}), isEmpty);
    });

    test('parseFeatUsesRemaining : extrait uses_remaining par feat_id, '
        'ignore une ligne sans feat_id/uses_remaining exploitable', () {
      final remaining = CharacterDetailRowMapper.parseFeatUsesRemaining([
        {'feat_id': 10, 'uses_remaining': 1},
        {'feat_id': 20, 'uses_remaining': null},
        {'uses_remaining': 3},
      ]);

      expect(remaining, {'10': 1});
    });
  });

  group('CharacterDetailRowMapper.parseFeats', () {
    test('construit un CharacterFeatSummary par don possédé, nom/'
        'description/prérequis résolus via les maps fournies', () {
      final feats = CharacterDetailRowMapper.parseFeats(
        [
          {'feat_id': 1, 'level_taken': 4},
        ],
        names: const {'1': 'Robuste'},
        descriptions: const {'1': '+2 PV par niveau.'},
        prerequisiteTexts: const {'1': 'Aucun.'},
      );

      expect(feats, hasLength(1));
      expect(feats.single.name, 'Robuste');
      expect(feats.single.description, '+2 PV par niveau.');
      expect(feats.single.prerequisiteText, 'Aucun.');
    });

    test('trie par niveau d\'acquisition (level_taken) croissant', () {
      final feats = CharacterDetailRowMapper.parseFeats(
        [
          {'feat_id': 2, 'level_taken': 8},
          {'feat_id': 1, 'level_taken': 4},
          {'feat_id': 3, 'level_taken': 12},
        ],
        names: const {
          '1': 'Don niveau 4',
          '2': 'Don niveau 8',
          '3': 'Don niveau 12',
        },
        descriptions: const {},
        prerequisiteTexts: const {},
      );

      expect(feats.map((feat) => feat.name).toList(), [
        'Don niveau 4',
        'Don niveau 8',
        'Don niveau 12',
      ]);
    });

    test('un don sans level_taken connu (ancien cache hors-ligne) est '
        'repoussé en fin de liste plutôt que de faire planter le tri', () {
      final feats = CharacterDetailRowMapper.parseFeats(
        [
          {'feat_id': 1, 'level_taken': null},
          {'feat_id': 2, 'level_taken': 4},
        ],
        names: const {'1': 'Sans niveau connu', '2': 'Avec niveau'},
        descriptions: const {},
        prerequisiteTexts: const {},
      );

      expect(feats.map((feat) => feat.name).toList(), [
        'Avec niveau',
        'Sans niveau connu',
      ]);
    });

    test('un id sans nom résolu retombe sur un libellé générique ("Don '
        '#id") plutôt que de crasher', () {
      final feats = CharacterDetailRowMapper.parseFeats(
        [
          {'feat_id': 99, 'level_taken': 4},
        ],
        names: const {},
        descriptions: const {},
        prerequisiteTexts: const {},
      );

      expect(feats.single.name, 'Don #99');
      expect(feats.single.description, '');
      expect(feats.single.prerequisiteText, isNull);
    });

    test('ignore une ligne sans feat_id exploitable', () {
      final feats = CharacterDetailRowMapper.parseFeats(
        [
          {'level_taken': 4},
        ],
        names: const {},
        descriptions: const {},
        prerequisiteTexts: const {},
      );

      expect(feats, isEmpty);
    });

    test('ticket #371 : résout activation/reaction_trigger/range depuis les '
        'maps fournies, activation retombe sur "passive" si absente', () {
      final feats = CharacterDetailRowMapper.parseFeats(
        [
          {'feat_id': 1, 'level_taken': 4},
          {'feat_id': 2, 'level_taken': 4},
        ],
        names: const {'1': 'Esquive bondissante', '2': 'Robuste'},
        descriptions: const {},
        prerequisiteTexts: const {},
        activations: const {'1': 'reaction'},
        reactionTriggers: const {'1': 'Tu subis des dégâts de chute.'},
        ranges: const {'1': 'Personnelle'},
      );

      final withActivation = feats.firstWhere(
        (f) => f.name == 'Esquive bondissante',
      );
      expect(withActivation.activation, 'reaction');
      expect(withActivation.reactionTrigger, 'Tu subis des dégâts de chute.');
      expect(withActivation.range, 'Personnelle');

      final withoutActivation = feats.firstWhere((f) => f.name == 'Robuste');
      expect(withoutActivation.activation, 'passive');
      expect(withoutActivation.reactionTrigger, isNull);
      expect(withoutActivation.range, isNull);
    });

    test('ticket #372 : résout usesMax/restType/usesRemaining depuis les '
        'maps fournies, usesMax absent -> don passif (usesRemaining jamais '
        'lu dans ce cas)', () {
      final feats = CharacterDetailRowMapper.parseFeats(
        [
          {'feat_id': 1, 'level_taken': 4},
          {'feat_id': 2, 'level_taken': 4},
        ],
        names: const {'1': 'Chanceux', '2': 'Robuste'},
        descriptions: const {},
        prerequisiteTexts: const {},
        usesMax: const {'1': 3},
        restTypes: const {'1': 'repos_long'},
        usesRemaining: const {'1': 1, '2': 0},
      );

      final limited = feats.firstWhere((f) => f.name == 'Chanceux');
      expect(limited.usesMax, 3);
      expect(limited.restType, 'repos_long');
      expect(limited.usesRemaining, 1);
      expect(limited.isPassive, isFalse);

      final passive = feats.firstWhere((f) => f.name == 'Robuste');
      expect(passive.usesMax, isNull);
      expect(passive.restType, isNull);
      expect(
        passive.usesRemaining,
        isNull,
        reason:
            'usesRemaining ne doit jamais être lu pour un don sans '
            'usesMax, même si une entrée existe dans la map (même '
            'convention que ClassFeatureRowMapper.toCharacterClassFeature).',
      );
      expect(passive.isPassive, isTrue);
    });

    test('ticket #372 : sans les nouveaux paramètres (ancien appelant), un '
        'don reste passif — comportement historique inchangé', () {
      final feats = CharacterDetailRowMapper.parseFeats(
        [
          {'feat_id': 1, 'level_taken': 4},
        ],
        names: const {'1': 'Chanceux'},
        descriptions: const {},
        prerequisiteTexts: const {},
      );

      expect(feats.single.usesMax, isNull);
      expect(feats.single.isPassive, isTrue);
    });
  });

  group('CharacterDetailRowMapper.toCharacterDetail — feats', () {
    test('expose feats tel quel quand fourni', () {
      final detail = CharacterDetailRowMapper.toCharacterDetail(
        _row(),
        raceNames: const {},
        subraceNames: const {},
        classNames: const {},
        backgroundNames: const {},
        alignmentNames: const {},
        feats: const [
          CharacterFeatSummary(name: 'Robuste', description: '+2 PV.'),
        ],
      );

      expect(detail.feats, hasLength(1));
      expect(detail.feats.single.name, 'Robuste');
    });

    test('absent -> liste vide (personnage sans don, ou ancien cache '
        'hors-ligne écrit avant ce champ)', () {
      final detail = CharacterDetailRowMapper.toCharacterDetail(
        _row(),
        raceNames: const {},
        subraceNames: const {},
        classNames: const {},
        backgroundNames: const {},
        alignmentNames: const {},
      );

      expect(detail.feats, isEmpty);
    });
  });

  group('CharacterDetailRowMapper.infusedItemRowsOf/parseKnownInfusions '
      '(ticket Project #7 #375, lève D93)', () {
    test('infusedItemRowsOf : lignes brutes character_infused_items, liste '
        'vide si absente', () {
      final row = {
        'character_infused_items': [
          {'character_class_option_id': 'cco-1', 'inventory_id': 'inv-1'},
        ],
      };
      expect(CharacterDetailRowMapper.infusedItemRowsOf(row), [
        {'character_class_option_id': 'cco-1', 'inventory_id': 'inv-1'},
      ]);
      expect(CharacterDetailRowMapper.infusedItemRowsOf({}), isEmpty);
    });

    test('parseKnownInfusions : infusionFeatureId null -> liste vide '
        '(ligne class_features introuvable, même convention que '
        'fetchKnownInfusionNames)', () {
      final result = CharacterDetailRowMapper.parseKnownInfusions(
        [
          {
            'id': 'cco-1',
            'class_feature_id': 1296,
            'chosen_value': 'Armure renforcée',
          },
        ],
        const [],
        infusionFeatureId: null,
      );
      expect(result, isEmpty);
    });

    test('parseKnownInfusions : ne garde que les lignes dont '
        'class_feature_id correspond (ignore les autres choix de classe, '
        "ex. Style de combat/Ennemi juré)", () {
      final result = CharacterDetailRowMapper.parseKnownInfusions(
        [
          {
            'id': 'cco-style',
            'class_feature_id': 10,
            'chosen_value': 'Arme à deux mains',
          },
          {
            'id': 'cco-1',
            'class_feature_id': 1296,
            'chosen_value': 'Armure renforcée',
            'class_option_id': 501,
          },
        ],
        const [],
        infusionFeatureId: 1296,
      );

      expect(result, hasLength(1));
      expect(result.single.characterClassOptionId, 'cco-1');
      expect(result.single.name, 'Armure renforcée');
      expect(result.single.classOptionId, 501);
      expect(result.single.assignedInventoryItemId, isNull);
      expect(result.single.isAssigned, isFalse);
    });

    test('parseKnownInfusions : joint character_infused_items par '
        'character_class_option_id pour résoudre assignedInventoryItemId', () {
      final result = CharacterDetailRowMapper.parseKnownInfusions(
        [
          {
            'id': 'cco-1',
            'class_feature_id': 1296,
            'chosen_value': 'Armure renforcée',
          },
          {
            'id': 'cco-2',
            'class_feature_id': 1296,
            'chosen_value': "Œil de l'aigle",
          },
        ],
        [
          {'character_class_option_id': 'cco-1', 'inventory_id': 'inv-1'},
        ],
        infusionFeatureId: 1296,
      );

      expect(result, hasLength(2));
      final assigned = result.firstWhere(
        (infusion) => infusion.characterClassOptionId == 'cco-1',
      );
      final unassigned = result.firstWhere(
        (infusion) => infusion.characterClassOptionId == 'cco-2',
      );
      expect(assigned.assignedInventoryItemId, 'inv-1');
      expect(assigned.isAssigned, isTrue);
      expect(unassigned.assignedInventoryItemId, isNull);
      expect(unassigned.isAssigned, isFalse);
    });

    test('parseKnownInfusions : ligne sans id ou sans chosen_value ignorée '
        '(ne devrait pas arriver)', () {
      final result = CharacterDetailRowMapper.parseKnownInfusions(
        [
          {'id': null, 'class_feature_id': 1296, 'chosen_value': 'X'},
          {'id': 'cco-1', 'class_feature_id': 1296, 'chosen_value': null},
        ],
        const [],
        infusionFeatureId: 1296,
      );
      expect(result, isEmpty);
    });
  });
}
