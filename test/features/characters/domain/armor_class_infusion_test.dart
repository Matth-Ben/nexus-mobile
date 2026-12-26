// Infusions d'Artificier dans la CA (ticket Nexus #400, D371) : règle de
// `regles-dnd` (TCE) et cas T1 à T18, au niveau de `ArmorClassCalculator`
// (états d'harmonisation posés directement, T9 et T12 « invalide » compris)
// et de la reconnaissance des noms (`ArtificerInfusion.recognize`). La parité
// avec DeepCore est portée par `armor_class_deepcore_parity_test.dart`.

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/data/character_inventory_row_mapper.dart';
import 'package:personnages/features/characters/domain/armor_class_calculator.dart';
import 'package:personnages/features/characters/domain/armor_class_resolver.dart';
import 'package:personnages/features/characters/domain/artificer_infusion.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/domain/weapon_attack_calculator.dart';

const _dex14 = {'dex': 14};

Map<String, dynamic> _armorItems(String category, int base, String dex) => {
  'category': category,
  'requires_attunement': false,
  'armor_properties': {'ac_base': base, 'ac_dex_bonus': dex},
};

final _leather = _armorItems('armure', 11, 'illimite');
final _studded = _armorItems('armure', 12, 'illimite');
final _scale = _armorItems('armure', 14, 'max_2');
final _halfPlate = _armorItems('armure', 15, 'max_2');
final _chainMail = _armorItems('armure', 16, 'aucun');
final _shield = _armorItems('bouclier', 2, 'illimite');
const _rope = {'category': 'equipement', 'requires_attunement': false};

/// Objet du catalogue [id] équipé (par défaut), avec l'état d'harmonisation
/// résolu tel que `AttunementRules.resolve` le poserait.
CharacterInventoryItem _item(
  String id,
  Map<String, dynamic> items, {
  bool equipped = true,
  bool attuned = false,
  bool infusionRequiresAttunement = false,
  bool attunementInvalid = false,
}) {
  final item = CharacterInventoryRowMapper.toCharacterInventoryItems(
    [
      {
        'id': id,
        'item_id': id.hashCode,
        'quantity': 1,
        'equipped': equipped,
        'is_attuned': attuned,
        'items': items,
      },
    ],
    names: const {},
    descriptions: const {},
  ).single;
  return item.copyWithAttunementResolution(
    infusionRequiresAttunement: infusionRequiresAttunement,
    attunementInvalid: attunementInvalid,
  );
}

int _ac(
  List<CharacterInventoryItem> inventory, {
  Map<String, ArtificerInfusion> infusions = const {},
  int artificerLevel = 3,
  Map<String, int> scores = _dex14,
  Set<String> classNames = const {'Artificier'},
  Set<String> fightingStyles = const {},
}) => ArmorClassCalculator.compute(
  abilityScores: scores,
  inventory: inventory,
  classNames: classNames,
  fightingStyles: fightingStyles,
  infusions: infusions,
  artificerLevel: artificerLevel,
);

const _ed = ArtificerInfusion.enhancedDefense;
const _rs = ArtificerInfusion.repulsionShield;

void main() {
  group('Défense améliorée', () {
    test('T1 : cotte de mailles infusée, Artificier 3 -> 17', () {
      expect(_ac([_item('a', _chainMail)], infusions: {'a': _ed}), 17);
    });

    test('T2 : Artificier 10 -> 18 ; Artificier 9 -> 17 (seuil exact)', () {
      final armor = [_item('a', _chainMail)];
      expect(_ac(armor, infusions: {'a': _ed}, artificerLevel: 10), 18);
      expect(_ac(armor, infusions: {'a': _ed}, artificerLevel: 9), 17);
    });

    test('T3 : Artificier 9 / Guerrier 5 (niveau d\'Artificier 9) -> 17', () {
      expect(
        _ac(
          [_item('a', _chainMail)],
          infusions: {'a': _ed},
          artificerLevel: 9,
          classNames: {'Artificier', 'Guerrier'},
        ),
        17,
      );
    });

    test('T4 : cuir + bouclier infusé -> 16', () {
      expect(
        _ac([_item('a', _leather), _item('s', _shield)], infusions: {'s': _ed}),
        16,
      );
    });

    test('T5 : bouclier infusé non équipé -> 13', () {
      expect(
        _ac(
          [_item('a', _leather), _item('s', _shield, equipped: false)],
          infusions: {'s': _ed},
        ),
        13,
      );
    });

    test('T6 : infusion posée sur une corde -> 13', () {
      expect(
        _ac([_item('a', _leather), _item('r', _rope)], infusions: {'r': _ed}),
        13,
      );
    });

    test('T12 : armure marquée harmonisation invalide -> bonus conservé', () {
      expect(
        _ac(
          [
            _item(
              'a',
              _chainMail,
              attuned: true,
              infusionRequiresAttunement: true,
              attunementInvalid: true,
            ),
          ],
          infusions: {'a': _ed},
        ),
        17,
      );
    });

    test('T13 : cuir infusé (14) contre cotte de mailles (16) -> 16', () {
      expect(
        _ac(
          [_item('a', _leather), _item('b', _chainMail)],
          infusions: {'a': _ed},
        ),
        16,
      );
    });

    test('T14 : cuir clouté infusé +2 (16) contre écailles (16) -> 16', () {
      expect(
        _ac(
          [_item('a', _studded), _item('b', _scale)],
          infusions: {'a': _ed},
          artificerLevel: 10,
        ),
        16,
      );
    });

    test(
      'T14 bis : l\'infusion d\'un bouclier non retenu ne s\'ajoute pas',
      () {
        final shieldPlus2 = _armorItems('objet_magique', 4, 'illimite')
          ..['armor_properties'] = {
            'ac_base': 4,
            'ac_dex_bonus': 'illimite',
            'slot': 'bouclier',
          };
        expect(
          _ac(
            [
              _item('a', _leather),
              _item('s', _shield),
              _item('p', shieldPlus2),
            ],
            infusions: {'s': _ed},
          ),
          17,
        );
      },
    );

    test('T16 : Moine 5 / Artificier 2 sans armure, bouclier infusé -> 15', () {
      expect(
        _ac(
          [_item('s', _shield)],
          infusions: {'s': _ed},
          artificerLevel: 2,
          classNames: {'Moine', 'Artificier'},
          scores: {'dex': 14, 'wis': 16},
        ),
        15,
      );
    });

    test('T17 : armure personnalisée +1 infusée -> base + 1 + 1', () {
      final custom = CharacterInventoryRowMapper.toCharacterInventoryItems(
        [
          {
            'id': 'c',
            'item_id': null,
            'custom_name': 'Armure perso',
            'quantity': 1,
            'equipped': true,
            'is_attuned': false,
            'custom_kind': 'armure',
            'custom_ac_base': 16,
            'custom_armor_category': 'lourde',
            'custom_magic_bonus': 1,
          },
        ],
        names: const {},
        descriptions: const {},
      );
      expect(_ac(custom), 17);
      expect(_ac(custom, infusions: {'c': _ed}), 18);
    });
  });

  group('Bouclier de répulsion', () {
    CharacterInventoryItem shield({
      required bool attuned,
      bool invalid = false,
    }) => _item(
      's',
      _shield,
      attuned: attuned,
      infusionRequiresAttunement: true,
      attunementInvalid: invalid,
    );

    test('T7 : harmonisé valablement -> 16', () {
      expect(
        _ac(
          [_item('a', _leather), shield(attuned: true)],
          infusions: {'s': _rs},
          artificerLevel: 6,
        ),
        16,
      );
    });

    test('T8 : non harmonisé -> 15 (base du bouclier comptée)', () {
      expect(
        _ac(
          [_item('a', _leather), shield(attuned: false)],
          infusions: {'s': _rs},
          artificerLevel: 6,
        ),
        15,
      );
    });

    test(
      'T9 : harmonisation invalide -> 15 (exception de parité DeepCore)',
      () {
        expect(
          _ac(
            [_item('a', _leather), shield(attuned: true, invalid: true)],
            infusions: {'s': _rs},
            artificerLevel: 6,
          ),
          15,
        );
      },
    );

    test('T10 : Artificier 10 -> 16 (+1 fixe, jamais +2)', () {
      expect(
        _ac(
          [_item('a', _leather), shield(attuned: true)],
          infusions: {'s': _rs},
          artificerLevel: 10,
        ),
        16,
      );
    });

    test('posé sur une armure harmonisée -> aucun effet', () {
      expect(
        _ac(
          [
            _item(
              'a',
              _leather,
              attuned: true,
              infusionRequiresAttunement: true,
            ),
          ],
          infusions: {'a': _rs},
          artificerLevel: 6,
        ),
        13,
      );
    });

    test('T11 : demi-plate infusée + bouclier de répulsion harmonisé, '
        'Défense -> 23', () {
      expect(
        _ac(
          [_item('a', _halfPlate), shield(attuned: true)],
          infusions: {'a': _ed, 's': _rs},
          artificerLevel: 10,
          fightingStyles: {'Défense'},
        ),
        23,
      );
    });
  });

  group('T15 : infusions sans effet de CA', () {
    test('armure résistante, arme améliorée, réplique : CA inchangée', () {
      final inventory = [_item('a', _chainMail), _item('s', _shield)];
      final base = _ac(inventory);
      for (final infusion in [
        ArtificerInfusion.enhancedWeapon,
        ArtificerInfusion.radiantWeapon,
        ArtificerInfusion.returningWeapon,
        ArtificerInfusion.repeatingShot,
        ArtificerInfusion.replicateMagicItem,
      ]) {
        expect(
          _ac(inventory, infusions: {'a': infusion, 's': infusion}),
          base,
          reason: infusion.name,
        );
      }
      // Non reconnue (Armure résistante) : jamais dans la map.
      expect(
        ArmorClassResolver.recognizeInfusions({'a': 'Armure résistante'}),
        isEmpty,
      );
    });
  });

  group('T18 : reconnaissance des noms', () {
    test('Défense améliorée : FR, EN, sans accents, casse, espaces', () {
      for (final name in [
        'Défense améliorée',
        'Enhanced Defense',
        'defense amelioree',
        '  DÉFENSE   Améliorée ',
        'enhanced defense',
      ]) {
        expect(ArtificerInfusion.recognize(name), _ed, reason: name);
      }
    });

    test('Bouclier de répulsion : FR, EN, sans accents', () {
      for (final name in [
        'Bouclier de répulsion',
        'Bouclier de repulsion',
        'Repulsion Shield',
        'REPULSION shield',
      ]) {
        expect(ArtificerInfusion.recognize(name), _rs, reason: name);
      }
    });

    test('recognizeInfusions ne garde que les infusions reconnues', () {
      expect(
        ArmorClassResolver.recognizeInfusions({
          'a': 'Enhanced Defense',
          'b': 'Bouclier de repulsion',
          'c': 'Armure résistante',
        }),
        {'a': _ed, 'b': _rs},
      );
    });

    test('bonus d\'arme inchangé par la factorisation des noms', () {
      int bonus(String name, [int level = 3]) =>
          WeaponAttackCalculator.infusionBonusFor(name, artificerLevel: level);
      expect(bonus('Arme améliorée'), 1);
      expect(bonus('Enhanced Weapon', 10), 2);
      expect(bonus('Arme rayonnante'), 1);
      expect(bonus('Returning Weapon'), 1);
      expect(bonus('Tir répété'), 1);
      expect(bonus('Défense améliorée'), 0);
      expect(bonus('Bouclier de répulsion'), 0);
      expect(bonus('Armure résistante'), 0);
    });
  });
}
