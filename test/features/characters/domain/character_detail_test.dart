import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/rules/spell_status.dart';
import 'package:personnages/features/characters/domain/character_class_choice.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';
import 'package:personnages/features/characters/domain/weapon_slot.dart';

CharacterInventoryItem _equippedArmor({
  required int acBase,
  required String acDexBonus,
}) => CharacterInventoryItem(
  id: 'armor-1',
  itemId: 1,
  name: 'Armure',
  category: 'armure',
  quantity: 1,
  equipped: true,
  armorProperties: CharacterInventoryArmorProperties(
    acBase: acBase,
    acDexBonus: acDexBonus,
    stealthDisadvantage: false,
  ),
);

CharacterDetail _detail({
  List<CharacterDetailClassRow> classes = const [],
  int currentHp = 10,
  int maxHp = 10,
  int temporaryHp = 0,
  Map<String, int> abilityScores = const {},
  List<CharacterInventoryItem> inventory = const [],
  List<CharacterSpellEntry> spells = const [],
  List<CharacterClassChoice> classChoices = const [],
}) {
  return CharacterDetail(
    id: '1',
    name: 'Test',
    classes: classes,
    currentHp: currentHp,
    maxHp: maxHp,
    temporaryHp: temporaryHp,
    abilityScores: abilityScores,
    inventory: inventory,
    spells: spells,
    classChoices: classChoices,
  );
}

CharacterDetailClassRow _classRow(String name, int level, {Object? classId}) =>
    CharacterDetailClassRow(
      classId: classId ?? name.hashCode,
      className: name,
      level: level,
      isPrimary: true,
      savingThrowProficiencies: const [],
      hitDie: 8,
    );

void main() {
  group('CharacterDetail.totalLevel', () {
    test('somme les niveaux de toutes les classes (multiclassage)', () {
      final detail = _detail(
        classes: const [
          CharacterDetailClassRow(
            classId: 1,
            hitDie: 8,
            className: 'Guerrier',
            level: 3,
            isPrimary: true,
            savingThrowProficiencies: [],
          ),
          CharacterDetailClassRow(
            classId: 2,
            hitDie: 8,
            className: 'Magicien',
            level: 2,
            isPrimary: false,
            savingThrowProficiencies: [],
          ),
        ],
      );
      expect(detail.totalLevel, 5);
    });

    test('vaut 0 pour un personnage sans classe enregistrée', () {
      expect(_detail().totalLevel, 0);
    });
  });

  group('CharacterDetail.primaryClass / primarySavingThrowProficiencies', () {
    test(
      'retient la classe marquée is_primary, pas la première de la liste',
      () {
        final detail = _detail(
          classes: const [
            CharacterDetailClassRow(
              classId: 1,
              hitDie: 8,
              className: 'Guerrier',
              level: 1,
              isPrimary: false,
              savingThrowProficiencies: ['str', 'con'],
            ),
            CharacterDetailClassRow(
              classId: 2,
              hitDie: 8,
              className: 'Magicien',
              level: 4,
              isPrimary: true,
              savingThrowProficiencies: ['int', 'wis'],
            ),
          ],
        );

        expect(detail.primaryClass?.className, 'Magicien');
        expect(detail.primarySavingThrowProficiencies, {'int', 'wis'});
      },
    );

    test('retombe sur la première classe si aucune n\'est is_primary', () {
      final detail = _detail(
        classes: const [
          CharacterDetailClassRow(
            classId: 1,
            hitDie: 8,
            className: 'Guerrier',
            level: 1,
            isPrimary: false,
            savingThrowProficiencies: ['str', 'con'],
          ),
        ],
      );
      expect(detail.primaryClass?.className, 'Guerrier');
    });

    test('null/vide sans classe enregistrée', () {
      final detail = _detail();
      expect(detail.primaryClass, isNull);
      expect(detail.primarySavingThrowProficiencies, isEmpty);
    });
  });

  group('CharacterDetail.hpRatio', () {
    test('exclut les PV temporaires du ratio', () {
      final detail = _detail(currentHp: 15, maxHp: 30, temporaryHp: 20);
      expect(detail.hpRatio, 0.5);
    });

    test('vaut 0 si max_hp est nul ou négatif (robustesse)', () {
      expect(_detail(currentHp: 0, maxHp: 0).hpRatio, 0);
    });
  });

  group(
    'CharacterDetail.inventoryWeight / carryingCapacity / isOverloaded',
    () {
      test('capacité = Force x 7,5 kg, Force par défaut 10 (absente)', () {
        expect(_detail().carryingCapacity, 75);
      });

      test('capacité dérivée du score de Force réel', () {
        expect(_detail(abilityScores: const {'str': 16}).carryingCapacity, 120);
      });

      test('poids total agrège CharacterInventoryItem.totalWeight', () {
        final detail = _detail(
          inventory: const [
            CharacterInventoryItem(
              id: '1',
              name: 'A',
              quantity: 1,
              equipped: false,
              totalWeight: 3,
            ),
            CharacterInventoryItem(
              id: '2',
              name: 'B',
              quantity: 1,
              equipped: false,
              totalWeight: 4,
            ),
          ],
        );
        expect(detail.inventoryWeight, 7);
      });

      test('isOverloaded faux quand le poids reste sous la capacité', () {
        final detail = _detail(
          abilityScores: const {'str': 10}, // capacité 75
          inventory: const [
            CharacterInventoryItem(
              id: '1',
              name: 'A',
              quantity: 1,
              equipped: false,
              totalWeight: 50,
            ),
          ],
        );
        expect(detail.isOverloaded, isFalse);
      });

      test('isOverloaded vrai quand le poids dépasse la capacité', () {
        final detail = _detail(
          abilityScores: const {'str': 8}, // capacité 60
          inventory: const [
            CharacterInventoryItem(
              id: '1',
              name: 'A',
              quantity: 1,
              equipped: false,
              totalWeight: 100,
            ),
          ],
        );
        expect(detail.isOverloaded, isTrue);
      });
    },
  );

  group('CharacterDetail.attunedItemCount / attunementCap', () {
    test('attunementCap vaut 3 sans Artificier (RAW 5e)', () {
      expect(_detail().attunementCap, 3);
    });

    test('compte uniquement les objets isAttuned', () {
      final detail = _detail(
        inventory: const [
          CharacterInventoryItem(
            id: '1',
            name: 'Anneau',
            quantity: 1,
            equipped: false,
            requiresAttunement: true,
            isAttuned: true,
          ),
          CharacterInventoryItem(
            id: '2',
            name: 'Amulette',
            quantity: 1,
            equipped: false,
            requiresAttunement: true,
            isAttuned: false,
          ),
          CharacterInventoryItem(
            id: '3',
            name: 'Bâton',
            quantity: 1,
            equipped: false,
            requiresAttunement: true,
            isAttuned: true,
          ),
        ],
      );
      expect(detail.attunedItemCount, 2);
    });

    test('vaut 0 sur un inventaire vide', () {
      expect(_detail().attunedItemCount, 0);
    });
  });

  group('CharacterDetail.preparedSpellsByClass / preparedSpellLimit '
      '(ventilation par classe, chantier du 13/10/2026)', () {
    test('aucune classe qui prépare : liste vide, preparedSpellLimit null', () {
      final detail = _detail(classes: [_classRow('Barde', 3)]);
      expect(detail.preparedSpellsByClass, isEmpty);
      expect(detail.preparedSpellLimit, isNull);
    });

    test('une seule classe qui prépare : un élément, preparedSpellLimit '
        'reflète son unique limite (rendu mono-classe historique)', () {
      final detail = _detail(
        classes: [_classRow('Clerc', 3)],
        abilityScores: const {'wis': 14},
        spells: const [
          CharacterSpellEntry(
            id: 1,
            name: 'Soins',
            level: 1,
            school: '',
            status: SpellStatus.prepared,
          ),
        ],
      );
      expect(detail.preparedSpellsByClass, hasLength(1));
      expect(detail.preparedSpellsByClass.single.className, 'Clerc');
      expect(detail.preparedSpellsByClass.single.limit, 5);
      expect(detail.preparedSpellsByClass.single.preparedCount, 1);
      expect(detail.preparedSpellLimit, 5);
    });

    test('plusieurs classes qui préparent : un élément par classe, '
        'preparedSpellLimit redevient null (RAW : pas de total fusionné)', () {
      final clerc = _classRow('Clerc', 3, classId: 10);
      final paladin = _classRow('Paladin', 2, classId: 20);
      final detail = _detail(
        classes: [clerc, paladin],
        abilityScores: const {'wis': 14, 'cha': 14},
        spells: const [
          CharacterSpellEntry(
            id: 1,
            name: 'Soins',
            level: 1,
            school: '',
            status: SpellStatus.prepared,
            sourceClassIds: {10},
          ),
        ],
      );
      expect(detail.preparedSpellsByClass, hasLength(2));
      expect(detail.preparedSpellLimit, isNull);
      final clercLimit = detail.preparedSpellsByClass.firstWhere(
        (c) => c.className == 'Clerc',
      );
      expect(clercLimit.preparedCount, 1);
      final paladinLimit = detail.preparedSpellsByClass.firstWhere(
        (c) => c.className == 'Paladin',
      );
      expect(paladinLimit.preparedCount, 0);
    });
  });

  group(
    'CharacterDetail.spellcastingStatsByClass (ticket Project #7 #369)',
    () {
      test('aucune classe lanceuse : liste vide', () {
        final detail = _detail(classes: [_classRow('Guerrier', 5)]);
        expect(detail.spellcastingStatsByClass, isEmpty);
      });

      test('mono-classe : calcule le bonus de maîtrise depuis totalLevel '
          'lui-même (sans paramètre supplémentaire à fournir)', () {
        final detail = _detail(
          classes: [_classRow('Magicien', 5)],
          abilityScores: const {'int': 16},
        );
        expect(detail.spellcastingStatsByClass, hasLength(1));
        final stats = detail.spellcastingStatsByClass.single;
        // Niveau 5 total -> bonus de maîtrise +3 ; mod. INT 16 = +3.
        expect(stats.attackBonus, 6);
        expect(stats.saveDc, 14);
      });

      test(
        'multiclassé Magicien/Occultiste : 2 DD/bonus d\'attaque distincts',
        () {
          final detail = _detail(
            classes: [
              _classRow('Magicien', 2, classId: 1),
              _classRow('Occultiste', 1, classId: 2),
            ],
            abilityScores: const {'int': 16, 'cha': 14},
          );
          expect(detail.spellcastingStatsByClass, hasLength(2));
        },
      );
    },
  );

  group('CharacterDetail.activeWeaponSlot', () {
    test('défaut WeaponSlot.principal (même défaut que la colonne DB)', () {
      expect(_detail().activeWeaponSlot, WeaponSlot.principal);
    });
  });

  group('CharacterDetail.draconicAncestryDamageType', () {
    test('lit le type de dégâts depuis classChoices (même mécanisme que '
        'fightingStyles/hasBladePact)', () {
      final detail = _detail(
        classChoices: const [
          CharacterClassChoice(
            featureName: 'Ancêtre draconique',
            chosenValue: 'feu',
          ),
        ],
      );
      expect(detail.draconicAncestryDamageType, 'feu');
    });

    test('null si le personnage n\'a pas fait ce choix', () {
      final detail = _detail();
      expect(detail.draconicAncestryDamageType, isNull);
    });

    test('null si classChoices porte un autre choix de classe', () {
      final detail = _detail(
        classChoices: const [
          CharacterClassChoice(
            featureName: 'Style de combat',
            chosenValue: 'Défense',
          ),
        ],
      );
      expect(detail.draconicAncestryDamageType, isNull);
    });
  });

  group('CharacterDetail.armorClass — filtrage de fightingStyles', () {
    // Régression : fightingStyles agrégeait autrefois le chosenValue de TOUS
    // les classChoices sans filtrer par featureName (même table
    // `character_class_options` que Métamagie/Ancêtre draconique/Outils de
    // voleur/types de dégâts) avant d'alimenter
    // `ArmorClassCalculator.compute`, qui cherche littéralement 'Défense'.
    test("n'accorde PAS le bonus de Défense si 'Défense' vient d'un choix "
        'autre que Style de combat', () {
      final detail = _detail(
        abilityScores: const {'dex': 14},
        inventory: [_equippedArmor(acBase: 12, acDexBonus: 'max_2')],
        classChoices: const [
          CharacterClassChoice(
            featureName: 'Métamagie',
            chosenValue: 'Défense',
          ),
          CharacterClassChoice(
            featureName: 'Ancêtre draconique',
            chosenValue: 'Défense',
          ),
        ],
      );
      // 12 (base) + 2 (dex, plafonné) — PAS +1 de Défense.
      expect(detail.armorClass, 14);
    });

    test('accorde le bonus de Défense quand il vient de Style de combat', () {
      final detail = _detail(
        abilityScores: const {'dex': 14},
        inventory: [_equippedArmor(acBase: 12, acDexBonus: 'max_2')],
        classChoices: const [
          CharacterClassChoice(
            featureName: 'Métamagie',
            chosenValue: 'Défense',
          ),
          CharacterClassChoice(
            featureName: 'Style de combat',
            chosenValue: 'Défense',
          ),
        ],
      );
      // 12 (base) + 2 (dex, plafonné) + 1 (Défense).
      expect(detail.armorClass, 15);
    });
  });
}
