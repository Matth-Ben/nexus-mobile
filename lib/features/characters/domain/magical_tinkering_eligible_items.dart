import 'character_inventory_item.dart';
import 'non_magical_inventory_items.dart';

/// Objets d'inventaire éligibles à recevoir une propriété "Bricolage
/// magique" (RAW : un objet NON magique, ticket Project #7 #374) — filtre
/// consommé par `presentation/widgets/magical_tinkering_item_picker_sheet.dart`.
///
/// Délègue entièrement à [NonMagicalInventoryItems] (ticket Project #7
/// #375 — lève D93, qui réutilise exactement le même filtre pour "Infusion
/// d'objets" plutôt que de le dupliquer) : voir sa documentation de classe
/// pour le détail des signaux exclus. Clé dédiée conservée pour ce site
/// d'appel historique (jamais de régression de comportement : même filtre
/// qu'avant cette factorisation).
abstract final class MagicalTinkeringEligibleItems {
  static bool isEligible(CharacterInventoryItem item) =>
      NonMagicalInventoryItems.isEligible(item);

  /// [items] filtrée à [isEligible], ordre conservé.
  static List<CharacterInventoryItem> filter(
    List<CharacterInventoryItem> items,
  ) => NonMagicalInventoryItems.filter(items);
}
