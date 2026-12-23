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
  String edition = '2014',
  Map<String, int> abilityScores = const {},
}) => CharacterDetail(
  id: 'c',
  name: 'Test',
  currentHp: 10,
  maxHp: 10,
  temporaryHp: 0,
  abilityScores: abilityScores,
  edition: edition,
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

    test(
      'bouclier non maîtrisé (Magicien) détecté ; vue partagée : jamais',
      () {
        expect(
          WeaponAttackSituation.fromDetail(_detail(inventory: [_shield]))
              .wearsNonProficientShield,
          isTrue,
        );
        expect(
          WeaponAttackSituation.fromDetail(
            _detail(inventory: [_shield]),
            evaluateArmorProficiency: false,
          ).wearsNonProficientShield,
          isFalse,
        );
      },
    );

    test(
      'édition et Force/Dextérité reprises de la fiche, taille inconnue',
      () {
        final situation = WeaponAttackSituation.fromDetail(
          _detail(edition: '2024', abilityScores: const {'str': 8, 'dex': 15}),
        );
        expect(situation.is2024, isTrue);
        expect(situation.strengthScore, 8);
        expect(situation.dexterityScore, 15);
        expect(situation.isSmall, isFalse);
      },
    );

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

    const heavyRanged = WeaponAttackStats(
      attackBonus: 5,
      damageModifier: 3,
      isHeavy: true,
      isRanged: true,
    );

    group('arme lourde', () {
      test("2014, taille inconnue (cas de l'app) : aucun rappel", () {
        expect(WeaponAttackSituation.none.remindersFor(heavyMelee), isEmpty);
      });

      test('2014, taille P : rappel « taille P »', () {
        expect(
          const WeaponAttackSituation(isSmall: true).remindersFor(heavyMelee),
          [WeaponAttackReminder.heavyWeaponSmall],
        );
      });

      test('2024, corps à corps : seulement si FOR < 13', () {
        expect(
          const WeaponAttackSituation(
            edition: '2024',
            strengthScore: 12,
            dexterityScore: 8,
          ).remindersFor(heavyMelee),
          [WeaponAttackReminder.heavyWeaponLowStrength],
        );
        expect(
          const WeaponAttackSituation(
            edition: '2024',
            strengthScore: 13,
            dexterityScore: 8,
          ).remindersFor(heavyMelee),
          isEmpty,
        );
      });

      test('2024, à distance : seulement si DEX < 13', () {
        const low = WeaponAttackSituation(
          edition: '2024',
          strengthScore: 8,
          dexterityScore: 12,
        );
        expect(low.remindersFor(heavyRanged), [
          WeaponAttackReminder.heavyWeaponLowDexterity,
          WeaponAttackReminder.beyondNormalRange,
          WeaponAttackReminder.enemyWithinFiveFeet,
        ]);
        const ok = WeaponAttackSituation(
          edition: '2024',
          strengthScore: 8,
          dexterityScore: 13,
        );
        expect(
          ok.remindersFor(heavyRanged),
          isNot(contains(WeaponAttackReminder.heavyWeaponLowDexterity)),
        );
      });

      test('2024, scores inconnus : aucun rappel', () {
        expect(
          const WeaponAttackSituation(edition: '2024').remindersFor(heavyMelee),
          isEmpty,
        );
      });

      test('2024 : jamais le rappel « taille P »', () {
        expect(
          const WeaponAttackSituation(
            edition: '2024',
            isSmall: true,
            strengthScore: 15,
          ).remindersFor(heavyMelee),
          isEmpty,
        );
      });
    });

    test('bouclier non maîtrisé : 2014 seulement, jamais en 2024', () {
      expect(
        const WeaponAttackSituation(wearsNonProficientShield: true)
            .remindersFor(melee),
        [WeaponAttackReminder.nonProficientShield],
      );
      expect(
        const WeaponAttackSituation(
          wearsNonProficientShield: true,
          edition: '2024',
        ).remindersFor(melee),
        isEmpty,
      );
    });

    test('arme lancée (V2) : portée ET ennemi à 1,5 m', () {
      expect(WeaponAttackSituation.none.remindersFor(thrown), [
        WeaponAttackReminder.beyondNormalRange,
        WeaponAttackReminder.enemyWithinFiveFeet,
      ]);
    });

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
