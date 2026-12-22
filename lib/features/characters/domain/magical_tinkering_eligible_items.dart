import 'character_inventory_item.dart';

/// Objets d'inventaire éligibles à recevoir une propriété "Bricolage
/// magique" (RAW : un objet NON magique, ticket Project #7 #374) — filtre
/// consommé par `presentation/widgets/magical_tinkering_item_picker_sheet.dart`.
///
/// Exclut tout objet déjà "magique" au sens déjà modélisé par ce dépôt
/// plutôt que d'inventer un nouveau signal :
/// - `items.category == 'objet_magique'` (catégorie dédiée du catalogue) ;
/// - `items.requires_attunement`/`character_inventory.custom_requires_attunement`
///   ([CharacterInventoryItem.requiresAttunement]) : en pratique, tout objet
///   magique nécessitant une harmonisation en 5e ;
/// - un bonus magique personnalisé déjà posé ([CharacterInventoryItem
///   .magicBonus] > 0) ;
/// - `items.rarity` renseignée ([CharacterInventoryItem.rarity] non nul) —
///   colonne réservée aux objets magiques, voir sa documentation de classe.
///
/// Un objet personnalisé (`isCustom`) sans aucun de ces signaux (ex. "Objet
/// simple" ou "Arme"/"Armure" personnalisée non magique) reste éligible.
abstract final class MagicalTinkeringEligibleItems {
  static bool isEligible(CharacterInventoryItem item) {
    if (item.category == 'objet_magique') return false;
    if (item.requiresAttunement) return false;
    if (item.magicBonus > 0) return false;
    if (item.rarity != null) return false;
    return true;
  }

  /// [items] filtrée à [isEligible], ordre conservé.
  static List<CharacterInventoryItem> filter(
    List<CharacterInventoryItem> items,
  ) => items.where(isEligible).toList();
}
