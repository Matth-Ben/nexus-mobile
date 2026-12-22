import 'character_inventory_item.dart';

/// Objets d'inventaire NON magiques — filtre RAW partagé par deux
/// mécaniques de l'Artificier qui ciblent toutes les deux un objet non
/// magique du personnage :
/// - "Bricolage magique" (ticket Project #7 #374,
///   `domain/magical_tinkering_eligible_items.dart`, qui délègue ici) ;
/// - "Infusion d'objets" (ticket Project #7 #375, lève D93,
///   `presentation/widgets/infusion_item_picker_sheet.dart`).
///
/// Factorisé ici plutôt que dupliqué (revue du ticket #375) : les deux
/// mécaniques excluent exactement les mêmes signaux "objet déjà magique"
/// déjà modélisés par ce dépôt :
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
///
/// **Aucun filtre "équipé"** pour aucune des deux mécaniques : RAW permet
/// de bricoler/infuser un objet non équipé (ex. pour le donner à un allié,
/// confirmé par `regles-dnd` pour l'infusion, ticket #375).
abstract final class NonMagicalInventoryItems {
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
