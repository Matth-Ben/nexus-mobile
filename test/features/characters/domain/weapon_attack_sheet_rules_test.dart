// Ticket Project #7 #378 (Fiche V3, jet d'attaque d'arme) : correctifs du
// calcul partagé (E1 à E6) et formule de dégâts selon les options de la
// feuille (deux mains, main secondaire, critique). Cas chiffrés T1-T23 de la
// spec regles-dnd du 23/12/2026 qui relèvent du calcul (PB = bonus de
// maîtrise). Propriétés des armes : celles du catalogue DeepCore
// (`20260825091000_seed_items_equipment.sql`).

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/character_class_choice.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/domain/known_infusion.dart';
import 'package:personnages/features/characters/domain/weapon_attack_calculator.dart';
import 'package:personnages/features/characters/domain/weapon_attack_profile.dart';

const _fighterTokens = ['courantes', 'martiales'];
const _rogueTokens = [
  'courantes',
  'arbalètes de poing',
  'épées longues',
  'rapières',
  'épées courtes',
];
// Jetons réels du Druide (DeepCore), au pluriel en « x » pour « épieux ».
const _druidTokens = [
  'gourdins',
  'dagues',
  'dards',
  'javelines',
  'masses d\'armes',
  'bâtons de combat',
  'cimeterres',
  'faucilles',
  'frondes',
  'épieux',
];

CharacterInventoryItem _catalog(
  String name, {
  required String? dice,
  String? type = 'perforant',
  List<String> properties = const [],
  String? category,
  String id = 'inv-1',
}) => CharacterInventoryItem(
  id: id,
  itemId: 1,
  name: name,
  category: 'arme',
  quantity: 1,
  equipped: true,
  weaponProperties: CharacterInventoryWeaponProperties(
    damageDice: dice,
    damageType: type,
    properties: properties,
    weaponCategory: category,
  ),
);

CharacterInventoryItem _custom({
  required String dice,
  String category = 'courante',
  String? range = 'melee',
  int magic = 0,
  bool requiresAttunement = false,
  bool attuned = false,
  List<String> properties = const [],
}) => CharacterInventoryItem(
  id: 'c-1',
  name: 'Arme maison',
  quantity: 1,
  equipped: true,
  customKind: 'arme',
  magicBonus: magic,
  requiresAttunement: requiresAttunement,
  customRequiresAttunement: requiresAttunement,
  isAttuned: attuned,
  customWeaponCategory: category,
  customWeaponRange: range,
  weaponProperties: CharacterInventoryWeaponProperties(
    damageDice: dice,
    damageType: 'perforant',
    properties: properties,
  ),
);

const _longsword = ('Épée longue', '1d8', ['polyvalente(1d10)']);
const _rapier = ('Rapière', '1d8', ['finesse']);
const _dagger = ('Dague', '1d4', ['finesse', 'légère', 'lancer']);
const _heavyCrossbow = (
  'Arbalète lourde',
  '1d10',
  ['munitions', 'lourde', 'chargement', 'à deux mains'],
);
const _handaxe = ('Hachette', '1d6', ['légère', 'lancer']);
const _spear = ('Épieu', '1d6', ['polyvalente(1d8)', 'lancer']);
const _quarterstaff = ('Bâton de combat', '1d6', ['polyvalente(1d8)']);
const _blowgun = ('Sarbacane', '1', ['munitions', 'chargement']);
const _longbow = ('Arc long', '1d8', ['munitions', 'lourde', 'à deux mains']);
const _dart = ('Dard', '1d4', ['finesse', 'lancer']);
const _net = ('Filet', null, ['spéciale', 'lancer']);
const _greatsword = ('Épée à deux mains', '2d6', ['lourde', 'à deux mains']);
const _club = ('Gourdin', '1d4', ['légère']);
const _shortsword = ('Épée courte', '1d6', ['finesse', 'légère']);
const _javelin = ('Javeline', '1d6', ['lancer']);
const _greatclub = ('Gourdin à deux mains', '1d8', ['à deux mains']);

CharacterInventoryItem _item((String, String?, List<String>) weapon) =>
    _catalog(weapon.$1, dice: weapon.$2, properties: weapon.$3);

WeaponAttackStats _stats(
  CharacterInventoryItem item, {
  required Map<String, int> scores,
  required List<String> tokens,
  required int pb,
  WeaponAttackProfile profile = WeaponAttackProfile.none,
}) => WeaponAttackCalculator.statsFor(
  item: item,
  abilityScores: scores,
  proficiencyTokens: tokens,
  proficiencyBonus: pb,
  profile: profile,
)!;

/// Formule lisible « 2d8+3 » / « 1d4 » / « 1d6-1 » / « fixe 3 ».
String _formula(WeaponDamageFormula? formula) {
  if (formula == null) return 'aucun';
  if (formula.isFixed) return 'fixe ${formula.fixedTotal}';
  final mod = formula.modifier;
  final suffix = mod == 0 ? '' : (mod > 0 ? '+$mod' : '$mod');
  return '${formula.notation}$suffix';
}

String _damage(
  WeaponAttackStats stats, {
  bool twoHanded = false,
  bool offHand = false,
  bool critical = false,
}) => _formula(
  WeaponAttackCalculator.damageFormula(
    stats,
    twoHanded: twoHanded,
    offHand: offHand,
    critical: critical,
  ),
);

/// Remplace les anciens `WeaponAttackCalculator.abilityModifierFor` /
/// `attackBonus` (supprimés au ticket #378, revue de code) : même calcul,
/// passé par [WeaponAttackCalculator.statsFor] sur une arme du catalogue
/// minimale (dé 1d6), sans style de combat ni Arts martiaux.
WeaponAttackStats _testStats({
  required String weaponName,
  required List<String> weaponProperties,
  required Map<String, int> abilityScores,
  List<String> proficiencyTokens = const [],
  int proficiencyBonus = 2,
  String? weaponCategory,
}) => WeaponAttackCalculator.statsFor(
  item: CharacterInventoryItem(
    id: 'test',
    itemId: 1,
    name: weaponName,
    category: 'arme',
    quantity: 1,
    equipped: true,
    weaponProperties: CharacterInventoryWeaponProperties(
      damageDice: '1d6',
      damageType: 'perforant',
      properties: weaponProperties,
      weaponCategory: weaponCategory,
    ),
  ),
  abilityScores: abilityScores,
  proficiencyTokens: proficiencyTokens,
  proficiencyBonus: proficiencyBonus,
)!;

int _modifierFor({
  required List<String> weaponProperties,
  required Map<String, int> abilityScores,
  String weaponName = 'Arme de test',
}) => _testStats(
  weaponName: weaponName,
  weaponProperties: weaponProperties,
  abilityScores: abilityScores,
).abilityModifier;

void main() {
  group('T1 Guerrier niv5 PB+3 FOR16 DEX14, Épée longue', () {
    final stats = _stats(
      _item(_longsword),
      scores: const {'str': 16, 'dex': 14},
      tokens: _fighterTokens,
      pb: 3,
    );

    test('+6, détail Force +3 · maîtrise +3', () {
      expect(stats.attackBonus, 6);
      expect(stats.ability, WeaponAttackAbility.strength);
      expect(stats.abilityModifier, 3);
      expect(stats.abilityReason, WeaponAbilityReason.none);
      expect(stats.proficiency, WeaponProficiencyStatus.proficient);
      expect(stats.proficiencyBonusApplied, 3);
      expect(stats.archeryBonus, 0);
      expect(stats.infusionBonus, 0);
    });

    test('1d8+3 ; deux mains 1d10+3', () {
      expect(_damage(stats), '1d8+3');
      expect(_damage(stats, twoHanded: true), '1d10+3');
    });

    test('critique 2d8+3 / 2d10+3', () {
      expect(_damage(stats, critical: true), '2d8+3');
      expect(_damage(stats, twoHanded: true, critical: true), '2d10+3');
      final formula = WeaponAttackCalculator.damageFormula(
        stats,
        critical: true,
      )!;
      expect(formula.diceDoubled, isTrue);
      expect(formula.rollSpec!.count, 2);
      expect(formula.rollSpec!.sides, 8);
      expect(formula.rollSpec!.modifier, 3);
      expect(formula.rollSpec!.damageType, 'perforant');
    });

    test('arme polyvalente, pas légère : ni main secondaire ni distance', () {
      expect(stats.versatileDice, (count: 1, sides: 10));
      expect(stats.offHandEligible, isFalse);
      expect(stats.isRanged, isFalse);
      // La main secondaire est ignorée pour une arme non éligible.
      expect(_damage(stats, offHand: true), '1d8+3');
    });
  });

  group('Roublard niv1 PB+2 FOR8 DEX16', () {
    const scores = {'str': 8, 'dex': 16};

    test('T2 Rapière : +5 (Dextérité, finesse), 1d8+3 ; critique 2d8+3', () {
      final stats = _stats(
        _item(_rapier),
        scores: scores,
        tokens: _rogueTokens,
        pb: 2,
      );
      expect(stats.attackBonus, 5);
      expect(stats.ability, WeaponAttackAbility.dexterity);
      expect(stats.abilityReason, WeaponAbilityReason.finesse);
      expect(_damage(stats), '1d8+3');
      expect(_damage(stats, critical: true), '2d8+3');
    });

    test('T3 Dague lancée : +5, 1d4+3, jamais Archerie', () {
      final stats = _stats(
        _item(_dagger),
        scores: scores,
        tokens: _rogueTokens,
        pb: 2,
        profile: const WeaponAttackProfile(fightingStyles: {'Archerie'}),
      );
      expect(stats.attackBonus, 5);
      expect(stats.archeryBonus, 0);
      expect(stats.isRanged, isFalse);
      expect(stats.isThrown, isTrue);
      expect(_damage(stats), '1d4+3');
    });

    test('T4 Arbalète lourde non maîtrisée : +3, 1d10+3, « non maîtrisé » '
        '(E6 : vrai statut, plus « maîtrisé » par défaut)', () {
      final stats = _stats(
        _item(_heavyCrossbow),
        scores: scores,
        tokens: _rogueTokens,
        pb: 2,
      );
      expect(stats.attackBonus, 3);
      expect(stats.proficiency, WeaponProficiencyStatus.notProficient);
      expect(stats.proficiencyBonusApplied, 0);
      expect(stats.isRanged, isTrue);
      expect(stats.isHeavy, isTrue);
      expect(_damage(stats), '1d10+3');
    });

    test('T5 Dague en main secondaire : +5, dégâts 1d4', () {
      final stats = _stats(
        _item(_dagger),
        scores: scores,
        tokens: _rogueTokens,
        pb: 2,
      );
      expect(stats.offHandEligible, isTrue);
      expect(stats.attackBonus, 5);
      expect(_damage(stats, offHand: true), '1d4');
      expect(
        WeaponAttackCalculator.damageFormula(stats, offHand: true)!.offHand,
        isTrue,
      );
    });

    test('T5 bis : style Combat à deux armes, modificateur conservé 1d4+3', () {
      final stats = _stats(
        _item(_dagger),
        scores: scores,
        tokens: _rogueTokens,
        pb: 2,
        profile: const WeaponAttackProfile(
          fightingStyles: {'Combat à deux armes'},
        ),
      );
      expect(stats.hasTwoWeaponFighting, isTrue);
      expect(_damage(stats, offHand: true), '1d4+3');
    });
  });

  test('T6 FOR8 PB+2 Hachette en main secondaire : +1, 1d6-1 (modificateur '
      'négatif conservé)', () {
    final stats = _stats(
      _item(_handaxe),
      scores: const {'str': 8, 'dex': 10},
      tokens: _fighterTokens,
      pb: 2,
    );
    expect(stats.attackBonus, 1);
    expect(_damage(stats, offHand: true), '1d6-1');
  });

  test('T7 Dague +1 personnalisée en main secondaire DEX16 PB+2 : +6, '
      '1d4+1 (bonus magique conservé)', () {
    final stats = _stats(
      _custom(dice: '1d4', magic: 1, properties: const ['finesse', 'légère']),
      scores: const {'str': 10, 'dex': 16},
      tokens: const ['courantes'],
      pb: 2,
    );
    expect(stats.attackBonus, 6);
    expect(stats.magicBonus, 1);
    expect(_damage(stats, offHand: true), '1d4+1');
  });

  test('T8 Druide niv1 FOR10 DEX14 Épieu : +2 (E1 : jeton « épieux » '
      'maîtrisé), 1d6 ; deux mains 1d8', () {
    final stats = _stats(
      _item(_spear),
      scores: const {'str': 10, 'dex': 14},
      tokens: _druidTokens,
      pb: 2,
    );
    expect(stats.proficiency, WeaponProficiencyStatus.proficient);
    expect(stats.attackBonus, 2);
    expect(_damage(stats), '1d6');
    expect(_damage(stats, twoHanded: true), '1d8');
  });

  test('E1 : isProficient singularise aussi le pluriel en « x »', () {
    expect(
      WeaponAttackCalculator.isProficient(
        weaponName: 'Épieu',
        proficiencyTokens: const ['épieux'],
      ),
      isTrue,
    );
  });

  group('T9 Moine niv1 FOR10 DEX16 (E2, Arts martiaux)', () {
    const scores = {'str': 10, 'dex': 16};
    const monk = WeaponAttackProfile(monkLevel: 1);

    test('Bâton de combat : +5, 1d6+3, raison « arts martiaux »', () {
      final stats = _stats(
        _item(_quarterstaff),
        scores: scores,
        tokens: const ['courantes', 'épées courtes'],
        pb: 2,
        profile: monk,
      );
      expect(stats.attackBonus, 5);
      expect(stats.ability, WeaponAttackAbility.dexterity);
      expect(stats.abilityReason, WeaponAbilityReason.martialArts);
      expect(_damage(stats), '1d6+3');
    });

    test('sans niveau de Moine : Force (+2, 1d6)', () {
      final stats = _stats(
        _item(_quarterstaff),
        scores: scores,
        tokens: const ['courantes'],
        pb: 2,
      );
      expect(stats.attackBonus, 2);
      expect(_damage(stats), '1d6');
    });

    test('Javeline (courante, corps à corps lancée) : arme de moine', () {
      final stats = _stats(
        _item(_javelin),
        scores: scores,
        tokens: const ['courantes'],
        pb: 2,
        profile: monk,
      );
      expect(stats.attackBonus, 5);
    });

    test('Épée courte (de guerre, finesse) : Dextérité, raison finesse', () {
      final stats = _stats(
        _item(_shortsword),
        scores: scores,
        tokens: const ['courantes', 'épées courtes'],
        pb: 2,
        profile: monk,
      );
      expect(stats.attackBonus, 5);
      expect(stats.abilityReason, WeaponAbilityReason.finesse);
    });

    test('Gourdin à deux mains (« à deux mains ») : pas une arme de moine', () {
      final stats = _stats(
        _item(_greatclub),
        scores: scores,
        tokens: const ['courantes'],
        pb: 2,
        profile: monk,
      );
      expect(stats.ability, WeaponAttackAbility.strength);
      expect(stats.attackBonus, 2);
    });

    test('Épée longue (de guerre) : pas une arme de moine', () {
      final stats = _stats(
        _item(_longsword),
        scores: scores,
        tokens: const ['courantes'],
        pb: 2,
        profile: monk,
      );
      expect(stats.ability, WeaponAttackAbility.strength);
    });

    test('Force supérieure : Force retenue, aucune raison affichée', () {
      final stats = _stats(
        _item(_quarterstaff),
        scores: const {'str': 18, 'dex': 12},
        tokens: const ['courantes'],
        pb: 2,
        profile: monk,
      );
      expect(stats.ability, WeaponAttackAbility.strength);
      expect(stats.abilityReason, WeaponAbilityReason.none);
      expect(stats.attackBonus, 6);
    });

    test('arme personnalisée courante de corps à corps : arme de moine ; '
        'portée non précisée : jamais devinée', () {
      final melee = _stats(
        _custom(dice: '1d6'),
        scores: scores,
        tokens: const ['courantes'],
        pb: 2,
        profile: monk,
      );
      expect(melee.abilityReason, WeaponAbilityReason.martialArts);
      expect(melee.attackBonus, 5);

      final unspecified = _stats(
        _custom(dice: '1d6', range: null),
        scores: scores,
        tokens: const ['courantes'],
        pb: 2,
        profile: monk,
      );
      expect(unspecified.ability, WeaponAttackAbility.strength);
      expect(unspecified.rangeUnspecified, isTrue);
      expect(unspecified.attackBonus, 2);
    });
  });

  group('T10 DEX14 PB+2 Sarbacane (dégâts fixes)', () {
    final stats = _stats(
      _item(_blowgun),
      scores: const {'str': 10, 'dex': 14},
      tokens: _fighterTokens,
      pb: 2,
    );

    test('+4, dégâts fixes 3, critique 3 (jamais doublé)', () {
      expect(stats.attackBonus, 4);
      expect(stats.fixedDamage, 1);
      expect(stats.damageDice, isNull);
      expect(stats.isAttackOnly, isFalse);
      expect(_damage(stats), 'fixe 3');
      expect(_damage(stats, critical: true), 'fixe 3');
      final formula = WeaponAttackCalculator.damageFormula(
        stats,
        critical: true,
      )!;
      expect(formula.diceDoubled, isFalse);
      expect(formula.rollSpec, isNull);
    });

    test('Dextérité négative : total fixe jamais sous 0', () {
      final weak = _stats(
        _item(_blowgun),
        scores: const {'dex': 4},
        tokens: _fighterTokens,
        pb: 2,
      );
      expect(_damage(weak), 'fixe 0');
    });
  });

  group('T11/T12 arme personnalisée +2 courante à distance, DEX16 PB+2', () {
    test('T11 : +7, 1d8+5 ; critique 2d8+5', () {
      final stats = _stats(
        _custom(dice: '1d8', range: 'distance', magic: 2),
        scores: const {'str': 10, 'dex': 16},
        tokens: const ['courantes'],
        pb: 2,
      );
      expect(stats.attackBonus, 7);
      expect(stats.magicBonus, 2);
      expect(stats.isRanged, isTrue);
      expect(_damage(stats), '1d8+5');
      expect(_damage(stats, critical: true), '2d8+5');
    });

    test('T12 : harmonisation requise non faite -> +5, 1d8+3, bonus +2 '
        'suspendu', () {
      final stats = _stats(
        _custom(
          dice: '1d8',
          range: 'distance',
          magic: 2,
          requiresAttunement: true,
        ),
        scores: const {'str': 10, 'dex': 16},
        tokens: const ['courantes'],
        pb: 2,
      );
      expect(stats.attackBonus, 5);
      expect(stats.magicBonus, 0);
      expect(stats.magicBonusSuspended, isTrue);
      expect(stats.suspendedMagicBonus, 2);
      expect(_damage(stats), '1d8+3');
    });
  });

  test('T13 Tabaxi FOR12 DEX18 PB+2 Griffes félines : +3, 1d6+1 (Force, '
      'arme naturelle toujours maîtrisée)', () {
    final stats = _stats(
      _catalog(
        'Griffes félines',
        dice: '1d6',
        type: 'tranchant',
        properties: const ['naturelle'],
      ),
      scores: const {'str': 12, 'dex': 18},
      tokens: const [],
      pb: 2,
    );
    expect(stats.attackBonus, 3);
    expect(stats.ability, WeaponAttackAbility.strength);
    expect(_damage(stats), '1d6+1');
  });

  test('T15 critique 1d4-2 -> 2d4-2', () {
    final stats = _stats(
      _item(_club),
      scores: const {'str': 6},
      tokens: _fighterTokens,
      pb: 2,
    );
    expect(_damage(stats), '1d4-2');
    expect(_damage(stats, critical: true), '2d4-2');
  });

  group('T21 Archerie DEX16 PB+2 (E4)', () {
    const scores = {'str': 10, 'dex': 16};
    const archery = WeaponAttackProfile(fightingStyles: {'Archerie'});

    WeaponAttackStats archer((String, String?, List<String>) weapon) => _stats(
      _item(weapon),
      scores: scores,
      tokens: _fighterTokens,
      pb: 2,
      profile: archery,
    );

    test('Arc long +7 (munitions)', () {
      final stats = archer(_longbow);
      expect(stats.attackBonus, 7);
      expect(stats.archeryBonus, 2);
      // Archerie ne touche jamais aux dégâts.
      expect(_damage(stats), '1d8+3');
    });

    test('Dard +7 (arme à distance par son nom)', () {
      final stats = archer(_dart);
      expect(stats.attackBonus, 7);
      expect(stats.archeryBonus, 2);
      expect(stats.isRanged, isTrue);
      expect(stats.offHandEligible, isFalse);
    });

    test('Dague lancée +5 (corps à corps lancée : pas d\'Archerie)', () {
      expect(archer(_dagger).attackBonus, 5);
    });

    test('Filet +7 (attaque seule, arme à distance par son nom)', () {
      expect(archer(_net).attackBonus, 7);
    });

    test('style comparé sans accents ni casse', () {
      expect(
        const WeaponAttackProfile(fightingStyles: {'ARCHERIE'}).hasArchery,
        isTrue,
      );
    });
  });

  group('T22 Filet DEX14 maîtrisé PB+2 (E5)', () {
    final stats = _stats(
      _item(_net),
      scores: const {'str': 18, 'dex': 14},
      tokens: _fighterTokens,
      pb: 2,
    );

    test('+4 en Dextérité, même avec une meilleure Force', () {
      expect(stats.attackBonus, 4);
      expect(stats.ability, WeaponAttackAbility.dexterity);
      expect(stats.isNet, isTrue);
      expect(stats.isRanged, isTrue);
    });

    test('attaque seule : aucun jet de dégâts', () {
      expect(stats.isAttackOnly, isTrue);
      expect(WeaponAttackCalculator.damageFormula(stats), isNull);
      expect(
        WeaponAttackCalculator.damageFormula(stats, critical: true),
        isNull,
      );
    });

    test('abilityModifierFor avec le nom du Filet : Dextérité', () {
      expect(
        _modifierFor(
          weaponProperties: const ['spéciale', 'lancer'],
          abilityScores: const {'str': 18, 'dex': 14},
          weaponName: 'Filet',
        ),
        2,
      );
    });

    test('une autre arme sans dé de dégâts reste exclue (null)', () {
      expect(
        WeaponAttackCalculator.statsFor(
          item: _catalog('Lance de joute', dice: null),
          abilityScores: const {},
          proficiencyTokens: const [],
          proficiencyBonus: 2,
        ),
        isNull,
      );
    });
  });

  test('T23 Épée à deux mains critique : 4d6 + modificateur une fois', () {
    final stats = _stats(
      _item(_greatsword),
      scores: const {'str': 16},
      tokens: _fighterTokens,
      pb: 2,
    );
    expect(stats.isHeavy, isTrue);
    expect(stats.versatileDice, isNull);
    expect(_damage(stats, critical: true), '4d6+3');
    // Deux mains demandé sur une arme non polyvalente : ignoré.
    expect(_damage(stats, twoHanded: true), '2d6+3');
  });

  group('E3 infusions d\'Artificier', () {
    const scores = {'str': 16, 'dex': 10};

    WeaponAttackStats infused(String name, {int level = 2}) => _stats(
      _item(_longsword),
      scores: scores,
      tokens: _fighterTokens,
      pb: 2,
      profile: WeaponAttackProfile(
        artificerLevel: level,
        infusedItemNames: {'inv-1': name},
      ),
    );

    test('Arme améliorée : +1 attaque et dégâts', () {
      final stats = infused('Arme améliorée');
      expect(stats.attackBonus, 6);
      expect(stats.infusionName, 'Arme améliorée');
      expect(stats.infusionBonus, 1);
      expect(stats.magicBonus, 0);
      expect(_damage(stats), '1d8+4');
    });

    test('Arme améliorée dès Artificier niveau 10 : +2', () {
      expect(infused('Arme améliorée', level: 9).infusionBonus, 1);
      expect(infused('Arme améliorée', level: 10).infusionBonus, 2);
      expect(infused('Arme améliorée', level: 10).attackBonus, 7);
    });

    test('Arme radieuse/rayonnante, boomerang/de retour, Tir répété : +1', () {
      for (final name in const [
        'Arme radieuse',
        'Arme rayonnante',
        'Arme boomerang',
        'Arme de retour',
        'Tir répété',
      ]) {
        expect(infused(name, level: 12).infusionBonus, 1, reason: name);
      }
    });

    test('infusion sans bonus d\'arme : ignorée (aucun libellé)', () {
      final stats = infused('Défense améliorée');
      expect(stats.infusionBonus, 0);
      expect(stats.infusionName, isNull);
      expect(stats.attackBonus, 5);
    });

    test('infusion posée sur un autre objet : sans effet', () {
      final stats = _stats(
        _item(_longsword),
        scores: scores,
        tokens: _fighterTokens,
        pb: 2,
        profile: const WeaponAttackProfile(
          infusedItemNames: {'autre-objet': 'Arme améliorée'},
        ),
      );
      expect(stats.infusionBonus, 0);
    });

    test('main secondaire : le bonus d\'infusion reste', () {
      final stats = _stats(
        _item(_dagger),
        scores: const {'str': 10, 'dex': 16},
        tokens: _fighterTokens,
        pb: 2,
        profile: const WeaponAttackProfile(
          infusedItemNames: {'inv-1': 'Arme améliorée'},
        ),
      );
      expect(_damage(stats, offHand: true), '1d4+1');
    });
  });

  group('WeaponAttackProfile.fromDetail', () {
    test('styles de combat, niveaux de Moine/Artificier, infusions posées', () {
      const detail = CharacterDetail(
        id: 'c',
        name: 'Test',
        currentHp: 10,
        maxHp: 10,
        temporaryHp: 0,
        abilityScores: {},
        classes: [
          CharacterDetailClassRow(
            classId: 6,
            className: 'Moine',
            level: 3,
            isPrimary: true,
            savingThrowProficiencies: [],
            hitDie: 8,
          ),
          CharacterDetailClassRow(
            classId: 13,
            className: 'Artificier',
            level: 4,
            isPrimary: false,
            savingThrowProficiencies: [],
            hitDie: 8,
          ),
        ],
        classChoices: [
          CharacterClassChoice(
            featureName: 'Style de combat',
            chosenValue: 'Archerie',
          ),
          CharacterClassChoice(
            featureName: 'Ennemi juré',
            chosenValue: 'Dragons',
          ),
        ],
        knownInfusions: [
          KnownInfusion(
            characterClassOptionId: 'o1',
            name: 'Arme améliorée',
            assignedInventoryItemId: 'inv-9',
          ),
          KnownInfusion(characterClassOptionId: 'o2', name: 'Tir répété'),
        ],
      );
      final profile = WeaponAttackProfile.fromDetail(detail);
      expect(profile.fightingStyles, {'Archerie'});
      expect(profile.hasArchery, isTrue);
      expect(profile.hasTwoWeaponFighting, isFalse);
      expect(profile.monkLevel, 3);
      expect(profile.artificerLevel, 4);
      expect(profile.infusedItemNames, {'inv-9': 'Arme améliorée'});
    });
  });
}
