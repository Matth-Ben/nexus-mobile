import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/domain/magical_tinkering_eligible_items.dart';

/// `MagicalTinkeringEligibleItems` — ticket Project #7 #374 : seuls les
/// objets NON magiques (RAW) peuvent recevoir une propriété "Bricolage
/// magique".
void main() {
  CharacterInventoryItem itemAt({
    String id = 'item-1',
    String? category,
    bool requiresAttunement = false,
    int magicBonus = 0,
    String? rarity,
  }) => CharacterInventoryItem(
    id: id,
    name: 'Objet de test',
    category: category,
    quantity: 1,
    equipped: false,
    requiresAttunement: requiresAttunement,
    magicBonus: magicBonus,
    rarity: rarity,
  );

  group('MagicalTinkeringEligibleItems.isEligible', () {
    test('objet ordinaire du catalogue (équipement général) : éligible', () {
      expect(
        MagicalTinkeringEligibleItems.isEligible(
          itemAt(category: 'equipement_general'),
        ),
        isTrue,
      );
    });

    test('objet personnalisé sans aucun signal magique : éligible', () {
      expect(MagicalTinkeringEligibleItems.isEligible(itemAt()), isTrue);
    });

    test('catégorie objet_magique : non éligible', () {
      expect(
        MagicalTinkeringEligibleItems.isEligible(
          itemAt(category: 'objet_magique'),
        ),
        isFalse,
      );
    });

    test('nécessite une harmonisation : non éligible', () {
      expect(
        MagicalTinkeringEligibleItems.isEligible(
          itemAt(requiresAttunement: true),
        ),
        isFalse,
      );
    });

    test('bonus magique personnalisé posé : non éligible', () {
      expect(
        MagicalTinkeringEligibleItems.isEligible(itemAt(magicBonus: 1)),
        isFalse,
      );
    });

    test('rareté renseignée : non éligible', () {
      expect(
        MagicalTinkeringEligibleItems.isEligible(itemAt(rarity: 'rare')),
        isFalse,
      );
    });
  });

  group('MagicalTinkeringEligibleItems.filter', () {
    test('ne garde que les objets éligibles, ordre conservé', () {
      final eligible = itemAt(id: 'item-eligible');
      final magical = itemAt(id: 'item-magique', category: 'objet_magique');
      final result = MagicalTinkeringEligibleItems.filter([magical, eligible]);

      expect(result.map((item) => item.id), ['item-eligible']);
    });
  });
}
