import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/domain/non_magical_inventory_items.dart';

/// `NonMagicalInventoryItems` — filtre RAW partagé par "Bricolage magique"
/// (ticket Project #7 #374, voir `magical_tinkering_eligible_items_test.dart`
/// qui vérifie que la délégation préserve le même comportement) et "Infusion
/// d'objets" (ticket Project #7 #375, lève D93) : seuls les objets NON
/// magiques peuvent recevoir l'une ou l'autre.
void main() {
  CharacterInventoryItem itemAt({
    String id = 'item-1',
    String? category,
    bool requiresAttunement = false,
    int magicBonus = 0,
    String? rarity,
    bool equipped = false,
  }) => CharacterInventoryItem(
    id: id,
    name: 'Objet de test',
    category: category,
    quantity: 1,
    equipped: equipped,
    requiresAttunement: requiresAttunement,
    magicBonus: magicBonus,
    rarity: rarity,
  );

  group('NonMagicalInventoryItems.isEligible', () {
    test('objet ordinaire du catalogue (équipement général) : éligible', () {
      expect(
        NonMagicalInventoryItems.isEligible(
          itemAt(category: 'equipement_general'),
        ),
        isTrue,
      );
    });

    test('objet personnalisé sans aucun signal magique : éligible', () {
      expect(NonMagicalInventoryItems.isEligible(itemAt()), isTrue);
    });

    test('non équipé : éligible (RAW, ticket #375 — aucun filtre équipé)', () {
      expect(
        NonMagicalInventoryItems.isEligible(itemAt(equipped: false)),
        isTrue,
      );
    });

    test('équipé : éligible aussi (aucun filtre équipé, dans un sens comme '
        "dans l'autre)", () {
      expect(
        NonMagicalInventoryItems.isEligible(itemAt(equipped: true)),
        isTrue,
      );
    });

    test('catégorie objet_magique : non éligible', () {
      expect(
        NonMagicalInventoryItems.isEligible(itemAt(category: 'objet_magique')),
        isFalse,
      );
    });

    test('nécessite une harmonisation : non éligible', () {
      expect(
        NonMagicalInventoryItems.isEligible(itemAt(requiresAttunement: true)),
        isFalse,
      );
    });

    test('bonus magique personnalisé posé : non éligible', () {
      expect(
        NonMagicalInventoryItems.isEligible(itemAt(magicBonus: 1)),
        isFalse,
      );
    });

    test('rareté renseignée : non éligible', () {
      expect(
        NonMagicalInventoryItems.isEligible(itemAt(rarity: 'rare')),
        isFalse,
      );
    });
  });

  group('NonMagicalInventoryItems.filter', () {
    test('ne garde que les objets éligibles, ordre conservé', () {
      final eligible = itemAt(id: 'item-eligible');
      final magical = itemAt(id: 'item-magique', category: 'objet_magique');
      final result = NonMagicalInventoryItems.filter([magical, eligible]);

      expect(result.map((item) => item.id), ['item-eligible']);
    });
  });
}
