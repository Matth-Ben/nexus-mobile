// Part du bouclier dans la CA (ticket Project #7 #416, pastille « +2 CA » de
// la carte « ARMES ÉQUIPÉES ») : `ArmorClassCalculator.breakdown` et
// `CharacterDetail.armorClassBreakdown`. La CA elle-même est figée par les
// tests existants (caractérisation, infusions, parité DeepCore).

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/armor_class_calculator.dart';
import 'package:personnages/features/characters/domain/artificer_infusion.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';

CharacterInventoryItem _armor(
  String id, {
  int acBase = 2,
  String dex = 'aucun',
  String category = 'bouclier',
  bool equipped = true,
  int? acBonus,
  String? acBonusKind,
  bool requiresAttunement = false,
}) => CharacterInventoryItem(
  id: id,
  itemId: id.hashCode,
  name: id,
  category: category,
  quantity: 1,
  equipped: equipped,
  acBonus: acBonus,
  acBonusKind: acBonusKind,
  requiresAttunement: requiresAttunement,
  armorProperties: CharacterInventoryArmorProperties(
    acBase: acBase,
    acDexBonus: dex,
    stealthDisadvantage: false,
  ),
);

final _leather = _armor(
  'cuir',
  acBase: 11,
  dex: 'illimite',
  category: 'armure',
);

ArmorClassBreakdown _breakdown(
  List<CharacterInventoryItem> inventory, {
  Map<String, int> scores = const {'dex': 14},
  Set<String> classNames = const {},
  Map<String, ArtificerInfusion> infusions = const {},
  int artificerLevel = 0,
}) => ArmorClassCalculator.breakdown(
  abilityScores: scores,
  inventory: inventory,
  classNames: classNames,
  infusions: infusions,
  artificerLevel: artificerLevel,
);

void main() {
  test('sans bouclier équipé : aucune part', () {
    for (final inventory in [
      <CharacterInventoryItem>[],
      [_leather],
      [_leather, _armor('rangé', equipped: false)],
    ]) {
      final result = _breakdown(inventory);
      expect(result.shieldId, isNull);
      expect(result.shieldBonus, 0);
      expect(result.shieldBonusOf('rangé'), 0);
    }
  });

  test('bouclier ordinaire : +2, avec ou sans armure', () {
    final withArmor = _breakdown([_leather, _armor('b')]);
    expect(withArmor.total, 15);
    expect(withArmor.shieldId, 'b');
    expect(withArmor.shieldBonusOf('b'), 2);

    final bare = _breakdown([_armor('b')]);
    expect(bare.total, 14);
    expect(bare.shieldBonusOf('b'), 2);
  });

  test('bouclier magique du catalogue (`ac_bonus` toujours) : +3, ou +2 tant '
      'qu’il attend une harmonisation', () {
    final magic = _breakdown([
      _leather,
      _armor('b', acBonus: 1, acBonusKind: 'toujours'),
    ]);
    expect(magic.total, 16);
    expect(magic.shieldBonusOf('b'), 3);

    final suspended = _breakdown([
      _leather,
      _armor(
        'b',
        acBonus: 1,
        acBonusKind: 'toujours',
        requiresAttunement: true,
      ),
    ]);
    expect(suspended.total, 15);
    expect(suspended.shieldBonusOf('b'), 2);
  });

  test('bouclier personnalisé (`magicBonus`) : son bonus est dans sa part, '
      'sauf tant qu’il attend une harmonisation', () {
    for (final (requires, attuned, share) in [
      (false, false, 3),
      (true, true, 3),
      (true, false, 2),
    ]) {
      final result = _breakdown([
        _leather,
        CharacterInventoryItem(
          id: 'perso',
          name: 'Targe runique',
          quantity: 1,
          equipped: true,
          customKind: 'bouclier',
          magicBonus: 1,
          requiresAttunement: requires,
          isAttuned: attuned,
          // Comme le mapper (`custom_armor_properties.dart`).
          armorProperties: const CharacterInventoryArmorProperties(
            slot: 'bouclier',
            acBase: 2,
            acDexBonus: 'aucun',
            stealthDisadvantage: false,
          ),
        ),
      ]);
      expect(result.total, 13 + share, reason: '$requires $attuned');
      expect(
        result.shieldBonusOf('perso'),
        share,
        reason: '$requires $attuned',
      );
    }
  });

  test('infusion Défense améliorée sur le bouclier : comptée dans sa part ; '
      'sur l’armure : non', () {
    for (final (target, share) in [('b', 3), ('cuir', 2)]) {
      final result = _breakdown(
        [_leather, _armor('b')],
        classNames: const {'Artificier'},
        infusions: {target: ArtificerInfusion.enhancedDefense},
        artificerLevel: 3,
      );
      expect(result.total, 16, reason: target);
      expect(result.shieldBonusOf('b'), share, reason: target);
    }
  });

  test('Moine : le bouclier apporte +2 même s’il fait perdre la Défense sans '
      'armure', () {
    final result = _breakdown(
      [_armor('b')],
      scores: const {'dex': 16, 'wis': 16},
      classNames: const {'Moine'},
    );
    // 10 + 3 (Dex) + 2, contre 16 sans bouclier.
    expect(result.total, 15);
    expect(result.shieldBonusOf('b'), 2);
  });

  test('deux boucliers équipés (fiche ancienne) : le meilleur est retenu, '
      'l’autre n’apporte rien', () {
    final result = _breakdown([
      _armor('b1'),
      _armor('b2', acBonus: 1, acBonusKind: 'toujours'),
    ]);
    expect(result.total, 15);
    expect(result.shieldId, 'b2');
    expect(result.shieldBonusOf('b2'), 3);
    expect(result.shieldBonusOf('b1'), 0);
  });

  test('`ac_bonus` « base sans armure » du bouclier : ce qu’il ajoute à la '
      'meilleure autre base, jamais négatif', () {
    for (final (own, total, share) in [(13, 17, 5), (9, 14, 2)]) {
      final result = _breakdown([
        _armor('b', acBonus: own, acBonusKind: 'base_sans_armure'),
      ]);
      // 2 (Dex) + max(10, own) + 2 (bouclier).
      expect(result.total, total, reason: '$own');
      expect(result.shieldBonusOf('b'), share, reason: '$own');
    }
  });

  test('CharacterDetail : même CA que `armorClass`', () {
    final detail = CharacterDetail(
      id: 'c',
      name: 'Magnus',
      classes: const [],
      currentHp: 1,
      maxHp: 1,
      temporaryHp: 0,
      abilityScores: const {'dex': 14},
      inventory: [_leather, _armor('b')],
    );
    expect(detail.armorClassBreakdown.total, detail.armorClass);
    expect(detail.armorClass, 15);
    expect(detail.armorClassBreakdown.shieldBonusOf('b'), 2);
  });
}
