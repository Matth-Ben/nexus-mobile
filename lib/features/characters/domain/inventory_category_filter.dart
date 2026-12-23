import 'character_inventory_item.dart';

/// Filtre "Tout"/"Armes"/"Armures"/"Consommables"/"Trésor"/"Divers" de l'onglet
/// Inventaire — voir `docs/cahier-des-charges/11-fonctionnalites-a-ajouter.md`
/// section 3, "Tri / filtre de l'inventaire par type", et la maquette
/// "Fiche — Inventaire" (`09-maquettes-captures.md`).
///
/// Rendu en rangée de puces défilante (`core/widgets/pill_filter_chips.dart`,
/// ticket Project #7 #377) : toutes les catégories du cahier des charges
/// ("armes, armures, consommables, divers"), pas seulement les 3 montrées
/// par la maquette, chacune avec son libellé complet.
///
/// [treasure] ajouté par le ticket Project #7 "Icônes par catégorie d'objet +
/// catégories manquantes" (11/12/2026) — objet personnalisé de type
/// `tresor` seulement (voir [CharacterInventoryItem.isTreasure]), jamais un
/// objet du catalogue (hors périmètre de ce ticket).
enum InventoryCategoryFilter {
  all('Tout'),
  weapons('Armes'),
  armor('Armures'),
  // Libellé complet depuis les puces de filtre en ligne (ticket #377) :
  // l'abréviation « Consomm. » ne servait qu'à l'ancienne bascule segmentée à
  // largeur égale.
  consumables('Consommables'),
  treasure('Trésor'),
  misc('Divers');

  const InventoryCategoryFilter(this.label);

  final String label;

  /// [CharacterInventoryItem.isWeapon] (`items.category == 'arme'` ou objet
  /// personnalisé de type arme) pour [weapons] ; `category` ∈
  /// {'armure', 'bouclier'} pour [armor] ;
  /// `CharacterInventoryItem.consumable` pour [consumables] ;
  /// [CharacterInventoryItem.isTreasure] pour [treasure] ; ce qui ne
  /// correspond à aucun des quatre précédents pour [misc] (`outil`,
  /// `equipement_general`, `objet_magique` non consommable,
  /// `monture_vehicule`, et tout objet personnalisé ni consommable ni
  /// trésor) — chaque segment applique son propre test indépendamment (sauf
  /// [misc], qui exclut explicitement les quatre autres) : un objet
  /// consommable ET de catégorie 'arme' (aucun cas réel connu à ce jour)
  /// apparaîtrait alors sous [weapons] ET [consumables], jamais sous [misc],
  /// aucune hiérarchie de priorité n'étant nécessaire puisqu'un seul segment
  /// est actif à la fois (bascule à choix unique).
  bool matches(CharacterInventoryItem item) => switch (this) {
    InventoryCategoryFilter.all => true,
    InventoryCategoryFilter.weapons => item.isWeapon,
    InventoryCategoryFilter.armor => item.isArmorOrShield,
    InventoryCategoryFilter.consumables => item.consumable,
    InventoryCategoryFilter.treasure => item.isTreasure,
    InventoryCategoryFilter.misc =>
      !item.isWeapon &&
          !item.isArmorOrShield &&
          !item.consumable &&
          !item.isTreasure,
  };

  static List<CharacterInventoryItem> apply(
    List<CharacterInventoryItem> items,
    InventoryCategoryFilter filter,
  ) {
    if (filter == InventoryCategoryFilter.all) return items;
    return items.where(filter.matches).toList(growable: false);
  }
}
