// Ticket Project #7 #378 (Fiche V3, passe 2) : situation d'attaque lue sur
// la fiche (bouclier équipé, armure non maîtrisée, états actifs) et rappels
// de désavantage affichés en simple texte par la feuille de jet d'attaque.

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/domain/condition_type.dart';
import 'package:personnages/features/characters/domain/weapon_attack_calculator.dart';
import 'package:personnages/features/characters/domain/weapon_attack_situation.dart';

CharacterInventoryItem _gear(
  String id, {
  required String category,
  required String acDexBonus,
  bool equipped = true,
}) => CharacterInventoryItem(
  id: id,
  itemId: 1,
  name: id,
  category: category,
  quantity: 1,
  equipped: equipped,
  armorProperties: CharacterInventoryArmorProperties(
    acBase: 2,
    acDexBonus: acDexBonus,
    stealthDisadvantage: false,
  ),
);

final _shield = _gear('Bouclier', category: 'bouclier', acDexBonus: 'illimite');
final _chainMail = _gear(
  'Cotte de mailles',
  category: 'armure',
  acDexBonus: 'aucun',
);

CharacterDetail _detail({
  List<CharacterInventoryItem> inventory = const [],
  List<ConditionType> conditions = const [],
  String className = 'Magicien',
  List<String> armorTokens = const [],
}) => CharacterDetail(
  id: 'c',
  name: 'Test',
  currentHp: 10,
  maxHp: 10,
  temporaryHp: 0,
  abilityScores: const {},
  classes: [
    CharacterDetailClassRow(
      classId: 1,
      className: className,
      level: 1,
      isPrimary: true,
      savingThrowProficiencies: const [],
      hitDie: 6,
    ),
  ],
  inventory: inventory,
  conditions: conditions,
  armorProficiencyNames: armorTokens,
);

void main() {
  group('WeaponAttackSituation.fromDetail', () {
    test('bouclier équipé détecté ; bouclier non équipé ignoré', () {
      expect(
        WeaponAttackSituation.fromDetail(_detail(inventory: [_shield]))
            .shieldEquipped,
        isTrue,
      );
      expect(
        WeaponAttackSituation.fromDetail(
          _detail(
            inventory: [
              _gear(
                'Bouclier',
                category: 'bouclier',
                acDexBonus: 'illimite',
                equipped: false,
              ),
            ],
          ),
        ).shieldEquipped,
        isFalse,
      );
    });

    test('armure non maîtrisée (Magicien en cotte de mailles) ; maîtrisée '
        '(Guerrier) : aucun rappel', () {
      expect(
        WeaponAttackSituation.fromDetail(_detail(inventory: [_chainMail]))
            .wearsNonProficientArmor,
        isTrue,
      );
      expect(
        WeaponAttackSituation.fromDetail(
          _detail(
            inventory: [_chainMail],
            className: 'Guerrier',
            armorTokens: const ['légère', 'intermédiaire', 'lourde'],
          ),
        ).wearsNonProficientArmor,
        isFalse,
      );
    });

    test('vue partagée (evaluateArmorProficiency: false) : jamais évaluée', () {
      expect(
        WeaponAttackSituation.fromDetail(
          _detail(inventory: [_chainMail]),
          evaluateArmorProficiency: false,
        ).wearsNonProficientArmor,
        isFalse,
      );
    });

    test('états actifs repris de la fiche', () {
      final situation = WeaponAttackSituation.fromDetail(
        _detail(conditions: const [ConditionType.poisoned]),
      );
      expect(situation.conditions, {ConditionType.poisoned});
    });
  });

  group('remindersFor', () {
    const melee = WeaponAttackStats(attackBonus: 5, damageModifier: 3);
    const heavyMelee = WeaponAttackStats(
      attackBonus: 5,
      damageModifier: 3,
      isHeavy: true,
    );
    const thrown = WeaponAttackStats(
      attackBonus: 5,
      damageModifier: 3,
      isThrown: true,
    );
    const ranged = WeaponAttackStats(
      attackBonus: 5,
      damageModifier: 3,
      isRanged: true,
    );

    test('arme de corps à corps simple, aucun état : aucun rappel', () {
      expect(WeaponAttackSituation.none.remindersFor(melee), isEmpty);
    });

    test('arme lourde', () {
      expect(WeaponAttackSituation.none.remindersFor(heavyMelee), [
        WeaponAttackReminder.heavyWeapon,
      ]);
    });

    test(
      'arme lancée : portée seulement (pas le rappel « ennemi à 1,5 m »)',
      () {
        expect(WeaponAttackSituation.none.remindersFor(thrown), [
          WeaponAttackReminder.beyondNormalRange,
        ]);
      },
    );

    test('arme à distance : portée + ennemi à 1,5 m', () {
      expect(WeaponAttackSituation.none.remindersFor(ranged), [
        WeaponAttackReminder.beyondNormalRange,
        WeaponAttackReminder.enemyWithinFiveFeet,
      ]);
    });

    test('états qui donnent un désavantage, dans l\'ordre de la spec ; les '
        'autres (charmé, assourdi...) ne donnent rien', () {
      const situation = WeaponAttackSituation(
        wearsNonProficientArmor: true,
        conditions: {
          ConditionType.frightened,
          ConditionType.restrained,
          ConditionType.blinded,
          ConditionType.prone,
          ConditionType.poisoned,
          ConditionType.charmed,
          ConditionType.deafened,
        },
      );
      expect(situation.remindersFor(melee), [
        WeaponAttackReminder.nonProficientArmor,
        WeaponAttackReminder.poisoned,
        WeaponAttackReminder.prone,
        WeaponAttackReminder.blinded,
        WeaponAttackReminder.restrained,
        WeaponAttackReminder.frightened,
      ]);
    });
  });
}
