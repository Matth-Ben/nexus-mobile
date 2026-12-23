// Tests unitaires du calcul pur du bonus d'attaque/modificateur de dégâts
// d'une arme (`domain/weapon_attack_calculator.dart`).

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/domain/weapon_attack_calculator.dart';

/// Les 37 armes 2014 courantes/de guerre du catalogue (`items.category =
/// 'arme'`), hors armes naturelles — voir la migration DeepCore
/// `20261124091998_items_2014_weapon_category_courante_guerre.sql`. Hissée
/// au niveau fichier (plutôt que locale à un groupe) : réutilisée par le
/// groupe `'weaponCategory (donnée) prend le pas sur le nom'` pour vérifier
/// la non-régression de la classification par donnée contre celle par nom.
const catalogNames = <String>[
  'Gourdin',
  'Dague',
  'Gourdin à deux mains',
  'Hachette',
  'Javeline',
  'Marteau léger',
  "Masse d'armes",
  'Faucille',
  'Épieu',
  'Bâton de combat',
  'Arc court',
  'Arbalète légère',
  'Dard',
  'Fronde',
  "Hache d'armes",
  "Fléau d'armes",
  'Glaive',
  'Grande hache',
  'Épée à deux mains',
  'Hallebarde',
  'Lance de cavalerie',
  'Épée longue',
  'Maillet',
  'Morgenstern',
  'Pique',
  'Rapière',
  'Cimeterre',
  'Épée courte',
  'Trident',
  'Pic de guerre',
  'Marteau de guerre',
  'Fouet',
  'Sarbacane',
  'Arbalète de poing',
  'Arbalète lourde',
  'Arc long',
  'Filet',
];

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

int _attackBonusFor({
  required String weaponName,
  required List<String> weaponProperties,
  required Map<String, int> abilityScores,
  required List<String> proficiencyTokens,
  required int proficiencyBonus,
  String? weaponCategory,
}) => _testStats(
  weaponName: weaponName,
  weaponProperties: weaponProperties,
  abilityScores: abilityScores,
  proficiencyTokens: proficiencyTokens,
  proficiencyBonus: proficiencyBonus,
  weaponCategory: weaponCategory,
).attackBonus;

void main() {
  group('isProficient', () {
    test('token de catégorie "courantes" avec une arme simple -> true', () {
      expect(
        WeaponAttackCalculator.isProficient(
          weaponName: 'Dague',
          proficiencyTokens: ['courantes'],
        ),
        isTrue,
      );
    });

    test('token de catégorie "martiales" avec une arme martiale -> true', () {
      expect(
        WeaponAttackCalculator.isProficient(
          weaponName: 'Épée longue',
          proficiencyTokens: ['martiales'],
        ),
        isTrue,
      );
    });

    test('token "courantes" avec une arme martiale -> false', () {
      expect(
        WeaponAttackCalculator.isProficient(
          weaponName: 'Épée longue',
          proficiencyTokens: ['courantes'],
        ),
        isFalse,
      );
    });

    test('nom spécifique exact ("dague") -> true', () {
      expect(
        WeaponAttackCalculator.isProficient(
          weaponName: 'Dague',
          proficiencyTokens: ['dague'],
        ),
        isTrue,
      );
    });

    test('nom spécifique au pluriel ("épées courtes") contre l\'arme catalogue '
        '"Épée courte" -> true (singularisation)', () {
      expect(
        WeaponAttackCalculator.isProficient(
          weaponName: 'Épée courte',
          proficiencyTokens: ['épées courtes'],
        ),
        isTrue,
      );
    });

    test('aucun token pertinent -> false', () {
      expect(
        WeaponAttackCalculator.isProficient(
          weaponName: 'Épée longue',
          proficiencyTokens: ['dague', 'courantes'],
        ),
        isFalse,
      );
    });

    test('liste de tokens vide -> false', () {
      expect(
        WeaponAttackCalculator.isProficient(
          weaponName: 'Dague',
          proficiencyTokens: [],
        ),
        isFalse,
      );
    });

    test('weaponProperties contient "naturelle" -> toujours true, même sans '
        'aucun token de maîtrise pertinent (griffes/cornes/sabots...)', () {
      expect(
        WeaponAttackCalculator.isProficient(
          weaponName: 'Griffes félines',
          proficiencyTokens: const [],
          weaponProperties: const ['à deux mains', 'naturelle'],
        ),
        isTrue,
      );
    });

    test('weaponProperties contient "naturelle" malgré des tokens de '
        'maîtrise sans rapport -> reste true', () {
      expect(
        WeaponAttackCalculator.isProficient(
          weaponName: 'Cornes',
          proficiencyTokens: const ['dague'],
          weaponProperties: const ['à deux mains', 'naturelle'],
        ),
        isTrue,
      );
    });

    test('une arme normale (sans "naturelle") suit la vérification de '
        'maîtrise habituelle, inchangée', () {
      expect(
        WeaponAttackCalculator.isProficient(
          weaponName: 'Épée longue',
          proficiencyTokens: const ['courantes'],
          weaponProperties: const ['lourde', 'à deux mains'],
        ),
        isFalse,
      );
    });
  });

  group('abilityModifierFor', () {
    test(
      'arme à distance (munitions) -> Dextérité même si Force plus élevée',
      () {
        final modifier = _modifierFor(
          weaponProperties: const ['munitions(24/96)'],
          abilityScores: const {'str': 18, 'dex': 12},
        );
        expect(modifier, 1); // Dex 12 -> +1 (pas Force 18 -> +4).
      },
    );

    test(
      'arme corps à corps "finesse" -> meilleur des deux (Force > Dext)',
      () {
        final modifier = _modifierFor(
          weaponProperties: const ['finesse'],
          abilityScores: const {'str': 16, 'dex': 12},
        );
        expect(modifier, 3); // Force 16 -> +3, supérieur à Dext 12 -> +1.
      },
    );

    test(
      'arme corps à corps "finesse" -> meilleur des deux (Dext > Force)',
      () {
        final modifier = _modifierFor(
          weaponProperties: const ['finesse'],
          abilityScores: const {'str': 10, 'dex': 18},
        );
        expect(modifier, 4); // Dext 18 -> +4, supérieur à Force 10 -> +0.
      },
    );

    test('arme corps à corps sans "finesse" (même avec "lancer") -> Force '
        'uniquement', () {
      final modifier = _modifierFor(
        weaponProperties: const ['lancer', 'légère'],
        abilityScores: const {'str': 8, 'dex': 18},
      );
      expect(modifier, -1); // Force 8 -> -1, jamais Dext malgré "lancer".
    });

    test(
      'caractéristique absente de la map -> repli sur 10 (modificateur 0)',
      () {
        final modifier = _modifierFor(
          weaponProperties: const [],
          abilityScores: const {},
        );
        expect(modifier, 0);
      },
    );
  });

  group('attackBonus', () {
    test('compétent -> modificateur + bonus de maîtrise', () {
      final bonus = _attackBonusFor(
        weaponName: 'Dague',
        weaponProperties: const ['finesse', 'légère'],
        abilityScores: const {'str': 10, 'dex': 16},
        proficiencyTokens: const ['courantes'],
        proficiencyBonus: 2,
      );
      expect(bonus, 5); // Dext +3 (finesse, meilleur des deux) + maîtrise +2.
    });

    test('non compétent -> modificateur seul (pas de bonus de maîtrise)', () {
      final bonus = _attackBonusFor(
        weaponName: 'Épée longue',
        weaponProperties: const [],
        abilityScores: const {'str': 16, 'dex': 10},
        proficiencyTokens: const ['courantes'],
        proficiencyBonus: 2,
      );
      expect(bonus, 3); // Force +3 uniquement (pas martiale -> pas maîtrisé).
    });

    test('modificateur négatif géré correctement', () {
      final bonus = _attackBonusFor(
        weaponName: 'Dague',
        weaponProperties: const [],
        abilityScores: const {'str': 6, 'dex': 8},
        proficiencyTokens: const [],
        proficiencyBonus: 2,
      );
      expect(bonus, -2); // Force 6 -> -2, non compétent (aucun token).
    });

    test('arme naturelle (« naturelle ») -> toujours le bonus de maîtrise, '
        'même sans aucun token de maîtrise pertinent', () {
      final bonus = _attackBonusFor(
        weaponName: 'Griffes félines',
        weaponProperties: const ['à deux mains', 'naturelle'],
        abilityScores: const {'str': 14, 'dex': 10},
        proficiencyTokens: const [],
        proficiencyBonus: 2,
      );
      expect(bonus, 4); // Force +2 + maîtrise +2 (toujours compétent).
    });
  });

  group('catalogue réel des armes (items.category = arme)', () {
    test('le catalogue de référence compte 37 armes', () {
      expect(catalogNames, hasLength(37));
    });

    for (final name in catalogNames) {
      test('"$name" est classée courante ou martiale (jamais inconnue)', () {
        final common = WeaponAttackCalculator.isProficient(
          weaponName: name,
          proficiencyTokens: const ['courantes'],
        );
        final martial = WeaponAttackCalculator.isProficient(
          weaponName: name,
          proficiencyTokens: const ['martiales'],
        );
        expect(common != martial, isTrue, reason: '$name: exactement une');
      });
    }

    test('Barbare FOR 16 (+3), maîtrise +2, martiales, Grande hache -> +5', () {
      expect(
        _attackBonusFor(
          weaponName: 'Grande hache',
          weaponProperties: const ['lourde', 'à deux mains'],
          abilityScores: const {'str': 16, 'dex': 10},
          proficiencyTokens: const ['courantes', 'martiales'],
          proficiencyBonus: 2,
        ),
        5,
      );
    });

    test('Faucille avec "courantes" -> compétent (maîtrise ajoutée)', () {
      expect(
        _attackBonusFor(
          weaponName: 'Faucille',
          weaponProperties: const ['légère'],
          abilityScores: const {'str': 10, 'dex': 10},
          proficiencyTokens: const ['courantes'],
          proficiencyBonus: 2,
        ),
        2,
      );
    });
  });

  // Décision de Matthias du 03/12/2026 (ticket Project #7, volet 2b) :
  // `weaponCategory` (donnée `weapon_properties.weapon_category`), quand
  // fourni, prend le pas sur `WeaponProficiencyCategoryRules` (nom
  // français) — `null` (arme personnalisée au nom libre, sans ligne
  // catalogue) retombe sur le nom, inchangé.
  group('weaponCategory (donnée) prend le pas sur le nom', () {
    test('weaponCategory opposé au nom : la donnée décide, pas le nom '
        '("Dague" est courante par nom, reclassée "guerre" par la donnée)', () {
      expect(
        WeaponAttackCalculator.isProficient(
          weaponName: 'Dague',
          proficiencyTokens: const ['martiales'],
          weaponCategory: 'guerre',
        ),
        isTrue,
        reason: 'guerre + martiales doit matcher malgré le nom "Dague"',
      );
      expect(
        WeaponAttackCalculator.isProficient(
          weaponName: 'Dague',
          proficiencyTokens: const ['courantes'],
          weaponCategory: 'guerre',
        ),
        isFalse,
        reason: 'courantes ne doit plus matcher une fois reclassée "guerre"',
      );
    });

    test('attackBonus : le bonus de maîtrise vient de weaponCategory, pas du '
        'nom ("Épée longue", de guerre par nom, reclassée "courante" par la '
        'donnée -> maîtrisée avec "courantes" seul)', () {
      final bonus = _attackBonusFor(
        weaponName: 'Épée longue',
        weaponProperties: const [],
        abilityScores: const {'str': 16, 'dex': 10},
        proficiencyTokens: const ['courantes'],
        proficiencyBonus: 2,
        weaponCategory: 'courante',
      );
      expect(bonus, 5); // Force +3 + maîtrise +2 (aurait été +3 seul par nom).
    });

    test('weaponCategory non fourni (null) : repli sur le nom, inchangé', () {
      expect(
        WeaponAttackCalculator.isProficient(
          weaponName: 'Dague',
          proficiencyTokens: const ['courantes'],
        ),
        isTrue,
      );
    });

    test(
      'arme personnalisée au nom libre (jamais de weaponCategory, aucune '
      'ligne catalogue) : repli par nom inchangé, même nom libre inconnu',
      () {
        expect(
          WeaponAttackCalculator.isProficient(
            weaponName: 'Excalibur',
            proficiencyTokens: const ['courantes', 'martiales'],
          ),
          isFalse,
        );
      },
    );

    test('non-régression : les 37 armes 2014 classées obtiennent exactement '
        'le même résultat via weaponCategory (donnée) que via le nom', () {
      const categoryByName = <String, String>{
        'Gourdin': 'courante',
        'Dague': 'courante',
        'Gourdin à deux mains': 'courante',
        'Hachette': 'courante',
        'Javeline': 'courante',
        'Marteau léger': 'courante',
        "Masse d'armes": 'courante',
        'Bâton de combat': 'courante',
        'Faucille': 'courante',
        'Épieu': 'courante',
        'Arbalète légère': 'courante',
        'Dard': 'courante',
        'Arc court': 'courante',
        'Fronde': 'courante',
        "Hache d'armes": 'guerre',
        "Fléau d'armes": 'guerre',
        'Glaive': 'guerre',
        'Grande hache': 'guerre',
        'Épée à deux mains': 'guerre',
        'Hallebarde': 'guerre',
        'Lance de cavalerie': 'guerre',
        'Épée longue': 'guerre',
        'Maillet': 'guerre',
        'Morgenstern': 'guerre',
        'Pique': 'guerre',
        'Rapière': 'guerre',
        'Cimeterre': 'guerre',
        'Épée courte': 'guerre',
        'Trident': 'guerre',
        'Pic de guerre': 'guerre',
        'Marteau de guerre': 'guerre',
        'Fouet': 'guerre',
        'Sarbacane': 'guerre',
        'Arbalète de poing': 'guerre',
        'Arbalète lourde': 'guerre',
        'Arc long': 'guerre',
        'Filet': 'guerre',
      };
      expect(categoryByName, hasLength(37));
      expect(categoryByName.keys.toSet(), catalogNames.toSet());

      for (final entry in categoryByName.entries) {
        for (final token in const ['courantes', 'martiales']) {
          final byName = WeaponAttackCalculator.isProficient(
            weaponName: entry.key,
            proficiencyTokens: [token],
          );
          final byData = WeaponAttackCalculator.isProficient(
            weaponName: entry.key,
            proficiencyTokens: [token],
            weaponCategory: entry.value,
          );
          expect(
            byData,
            byName,
            reason:
                '${entry.key}/$token : la donnée doit donner exactement '
                'le même résultat que le nom',
          );
        }
      }
    });
  });

  group(
    'statsFor : pipeline complet (arme du catalogue, fiche de personnage)',
    () {
      test("l'arme équipée réelle de la fiche utilise weaponCategory (donnée) "
          'pour le bonus de maîtrise affiché/utilisé en jeu, pas le nom '
          '("Épée longue" reclassée "courante" par la donnée)', () {
        const item = CharacterInventoryItem(
          id: 'inv-1',
          itemId: 42, // Arme du catalogue (pas personnalisée).
          name: 'Épée longue',
          category: 'arme',
          quantity: 1,
          equipped: true,
          weaponProperties: CharacterInventoryWeaponProperties(
            damageDice: '1d8',
            damageType: 'tranchant',
            properties: [],
            weaponCategory: 'courante',
          ),
        );

        final stats = WeaponAttackCalculator.statsFor(
          item: item,
          abilityScores: const {'str': 16, 'dex': 10},
          proficiencyTokens: const ['courantes'],
          proficiencyBonus: 2,
        );

        // Force +3 + maîtrise +2 : sans la donnée (par le nom, "Épée
        // longue" est de guerre), le token "courantes" seul n'aurait
        // donné que +3.
        expect(stats!.attackBonus, 5);
      });

      test('sans weaponCategory (armes non encore migrées, ou cache antérieur) '
          ': repli sur le nom, comportement inchangé', () {
        const item = CharacterInventoryItem(
          id: 'inv-2',
          itemId: 42,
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

        final stats = WeaponAttackCalculator.statsFor(
          item: item,
          abilityScores: const {'str': 16, 'dex': 10},
          proficiencyTokens: const ['courantes'],
          proficiencyBonus: 2,
        );

        expect(stats!.attackBonus, 3); // Force +3 seul (pas martiale).
      });
    },
  );
}
