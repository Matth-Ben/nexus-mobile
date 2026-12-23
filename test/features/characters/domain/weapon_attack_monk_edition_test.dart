// Ticket Project #7 #378, passe de corrections (vérification RAW regles-dnd
// et décisions de Matthias du 23/12/2026) :
// - V1 : Arts martiaux seulement sans armure ni bouclier équipé ;
// - armes de moine selon l'édition (2014 : liste historique ; 2024 : armes
//   courantes de corps à corps + armes de guerre de corps à corps légères).

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/domain/weapon_attack_calculator.dart';
import 'package:personnages/features/characters/domain/weapon_attack_profile.dart';

CharacterInventoryItem _weapon(
  String name,
  String dice,
  List<String> properties,
) => CharacterInventoryItem(
  id: 'w-$name',
  itemId: 1,
  name: name,
  category: 'arme',
  quantity: 1,
  equipped: true,
  weaponProperties: CharacterInventoryWeaponProperties(
    damageDice: dice,
    damageType: 'contondant',
    properties: properties,
  ),
);

CharacterInventoryItem _gear(String category, String acDexBonus) =>
    CharacterInventoryItem(
      id: 'g-$category',
      itemId: 2,
      name: category,
      category: category,
      quantity: 1,
      equipped: true,
      armorProperties: CharacterInventoryArmorProperties(
        acBase: 2,
        acDexBonus: acDexBonus,
        stealthDisadvantage: false,
      ),
    );

final _quarterstaff = _weapon('Bâton de combat', '1d6', ['polyvalente(1d8)']);
final _scimitar = _weapon('Cimeterre', '1d6', ['finesse', 'légère']);
final _greatclub = _weapon('Gourdin à deux mains', '1d8', ['à deux mains']);
final _handaxe = _weapon('Hachette', '1d6', ['légère', 'lancer']);
final _flail = _weapon('Fléau', '1d8', []);
final _leather = _gear('armure', 'illimite');
final _shield = _gear('bouclier', 'illimite');

/// Moine niv1 FOR10 DEX16 PB+2 (T9), maîtrise des armes courantes et de
/// guerre pour isoler le choix de caractéristique.
WeaponAttackStats _stats(
  CharacterInventoryItem item,
  WeaponAttackProfile profile,
) => WeaponAttackCalculator.statsFor(
  item: item,
  abilityScores: const {'str': 10, 'dex': 16},
  proficiencyTokens: const ['courantes', 'martiales'],
  proficiencyBonus: 2,
  profile: profile,
)!;

CharacterDetail _monk({
  List<CharacterInventoryItem> inventory = const [],
  String edition = '2014',
}) => CharacterDetail(
  id: 'c',
  name: 'Moine',
  currentHp: 8,
  maxHp: 8,
  temporaryHp: 0,
  abilityScores: const {'str': 10, 'dex': 16},
  edition: edition,
  classes: const [
    CharacterDetailClassRow(
      classId: 6,
      className: 'Moine',
      level: 1,
      isPrimary: true,
      savingThrowProficiencies: [],
      hitDie: 8,
    ),
  ],
  inventory: inventory,
);

void main() {
  group('V1 : Arts martiaux sans armure ni bouclier', () {
    test(
      'Moine sans armure : Bâton de combat en Dextérité (arts martiaux)',
      () {
        final stats = _stats(
          _quarterstaff,
          WeaponAttackProfile.fromDetail(_monk(inventory: [_quarterstaff])),
        );
        expect(stats.ability, WeaponAttackAbility.dexterity);
        expect(stats.abilityReason, WeaponAbilityReason.martialArts);
        expect(stats.attackBonus, 5);
      },
    );

    test('Moine en armure : Force, aucune raison', () {
      final profile = WeaponAttackProfile.fromDetail(
        _monk(inventory: [_quarterstaff, _leather]),
      );
      expect(profile.wearsArmorOrShield, isTrue);
      expect(profile.hasMartialArts, isFalse);
      final stats = _stats(_quarterstaff, profile);
      expect(stats.ability, WeaponAttackAbility.strength);
      expect(stats.abilityReason, WeaponAbilityReason.none);
      expect(stats.attackBonus, 2);
    });

    test('Moine avec un bouclier : Force, aucune raison', () {
      final stats = _stats(
        _quarterstaff,
        WeaponAttackProfile.fromDetail(
          _monk(inventory: [_quarterstaff, _shield]),
        ),
      );
      expect(stats.ability, WeaponAttackAbility.strength);
      expect(stats.abilityReason, WeaponAbilityReason.none);
    });

    test('armure non équipée : sans effet', () {
      final profile = WeaponAttackProfile.fromDetail(
        _monk(
          inventory: [
            CharacterInventoryItem(
              id: 'g',
              itemId: 2,
              name: 'Armure de cuir',
              category: 'armure',
              quantity: 1,
              equipped: false,
              armorProperties: const CharacterInventoryArmorProperties(
                acBase: 11,
                acDexBonus: 'illimite',
                stealthDisadvantage: false,
              ),
            ),
          ],
        ),
      );
      expect(profile.hasMartialArts, isTrue);
    });
  });

  group('armes de moine selon l\'édition', () {
    const monk2014 = WeaponAttackProfile(monkLevel: 1);
    const monk2024 = WeaponAttackProfile(monkLevel: 1, edition: '2024');

    test('fromDetail reprend l\'édition de la fiche', () {
      expect(
        WeaponAttackProfile.fromDetail(_monk(edition: '2024')).is2024,
        isTrue,
      );
      expect(WeaponAttackProfile.fromDetail(_monk()).is2024, isFalse);
    });

    test(
      'Hachette (courante, légère) : arme de moine dans les deux éditions',
      () {
        expect(
          _stats(_handaxe, monk2014).abilityReason,
          WeaponAbilityReason.martialArts,
        );
        expect(
          _stats(_handaxe, monk2024).abilityReason,
          WeaponAbilityReason.martialArts,
        );
      },
    );

    test(
      'Gourdin à deux mains (courante, à deux mains) : 2014 non, 2024 oui',
      () {
        expect(
          _stats(_greatclub, monk2014).ability,
          WeaponAttackAbility.strength,
        );
        final stats = _stats(_greatclub, monk2024);
        expect(stats.ability, WeaponAttackAbility.dexterity);
        expect(stats.abilityReason, WeaponAbilityReason.martialArts);
      },
    );

    test('Fléau (de guerre, non légère) : jamais une arme de moine', () {
      expect(_stats(_flail, monk2014).ability, WeaponAttackAbility.strength);
      expect(_stats(_flail, monk2024).ability, WeaponAttackAbility.strength);
    });

    test('Cimeterre (de guerre, légère, finesse) : Dextérité dans les deux '
        'cas (finesse prioritaire sur arts martiaux)', () {
      expect(
        _stats(_scimitar, monk2024).ability,
        WeaponAttackAbility.dexterity,
      );
    });

    test('arme de guerre légère sans finesse (arme perso 2024) : arts '
        'martiaux seulement en 2024', () {
      const custom = CharacterInventoryItem(
        id: 'c',
        name: 'Hachette de guerre',
        quantity: 1,
        equipped: true,
        customKind: 'arme',
        customWeaponCategory: 'guerre',
        customWeaponRange: 'melee',
        weaponProperties: CharacterInventoryWeaponProperties(
          damageDice: '1d6',
          damageType: 'tranchant',
          properties: ['légère'],
        ),
      );
      expect(_stats(custom, monk2014).ability, WeaponAttackAbility.strength);
      expect(
        _stats(custom, monk2024).abilityReason,
        WeaponAbilityReason.martialArts,
      );
    });
  });

  group("main secondaire selon l'édition (revue de code, point 3)", () {
    final handCrossbow = _weapon('Arbalète de poing', '1d6', [
      'munitions',
      'légère',
      'chargement',
    ]);

    test('Arbalète de poing (légère, à distance) : 2014 non, 2024 oui', () {
      const p2014 = WeaponAttackProfile();
      const p2024 = WeaponAttackProfile(edition: '2024');
      expect(_stats(handCrossbow, p2014).offHandEligible, isFalse);
      final stats = _stats(handCrossbow, p2024);
      expect(stats.offHandEligible, isTrue);
      // Dégâts sans le modificateur de Dextérité positif (+3).
      final formula = WeaponAttackCalculator.damageFormula(
        stats,
        offHand: true,
      )!;
      expect(formula.modifier, 0);
      expect(
        WeaponAttackCalculator.damageFormula(
          _stats(handCrossbow, p2014),
          offHand: true,
        )!.modifier,
        3,
        reason: 'main secondaire ignorée en 2014 pour une arme à distance',
      );
    });

    test(
      'Hachette (légère, corps à corps) : éligible dans les deux éditions',
      () {
        expect(
          _stats(_handaxe, const WeaponAttackProfile()).offHandEligible,
          isTrue,
        );
        expect(
          _stats(
            _handaxe,
            const WeaponAttackProfile(edition: '2024'),
          ).offHandEligible,
          isTrue,
        );
      },
    );

    test('Fléau (non légère) : jamais éligible', () {
      expect(
        _stats(
          _flail,
          const WeaponAttackProfile(edition: '2024'),
        ).offHandEligible,
        isFalse,
      );
    });
  });
}
