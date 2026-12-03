/// Filtre d'édition appliqué aux catalogues qui mélangent plusieurs
/// catégories `items.category` — ticket Project #7 « Nexus : objets filtrés
/// par édition et armes classées par donnée (avant les objets 2024) ».
///
/// Seules les catégories 'arme'/'armure'/'bouclier' sont concernées par la
/// distinction d'édition d'un personnage (`characters.edition`,
/// `'2014'`/`'2024'`) : ce sont les seules où une future arme/armure 2024
/// pourrait un jour porter le même nom qu'un objet 2014 déjà au catalogue
/// (doublon visible dans la sheet d'ajout, le catalogue de création, le
/// panneau "Infos" de maîtrise ou la feuille « FORME DE L'ARME »). Aucune
/// arme/armure 2024 n'existe encore en base au moment de ce chantier — ce
/// filtre ne change donc aucun résultat aujourd'hui, il prépare seulement
/// l'app à ne pas dupliquer l'affichage une fois ces objets ajoutés.
///
/// Les AUTRES catégories ('outil'/'equipement_general'/'objet_magique'/
/// 'monture_vehicule'...) ne sont PAS filtrées par ce helper : `items.edition`
/// y est déjà renseigné ('2014'/'2024' selon la source du texte, voir la
/// migration DeepCore `20261124090000_catalog_slug_edition_creatures_items
/// .sql`) mais Nexus propose délibérément ces objets aux personnages des
/// deux éditions depuis cette migration (son commentaire : « Nexus ne la lit
/// pas et propose ces objets aux personnages des deux éditions ») — ce
/// chantier ne change pas ce comportement pour elles, seulement pour les
/// armes/armures/boucliers.
///
/// [itemEdition] `null` : seulement possible pour une ligne lue d'un cache
/// local écrit avant ce chantier (colonne absente du payload mis en cache) —
/// jamais une vraie valeur de `items.edition`, `not null` en base. Dans ce
/// cas précis, traité comme `'2014'` : toute arme/armure/bouclier en cache
/// avant ce chantier est forcément 2014 (aucune donnée 2024 n'existait).
abstract final class ItemEditionFilter {
  static const Set<String> editionSensitiveCategories = {
    'arme',
    'armure',
    'bouclier',
  };

  /// `true` si la ligne de catégorie [category] doit être retenue pour un
  /// personnage de l'édition [characterEdition].
  static bool keep({
    required String? category,
    required String? itemEdition,
    required String characterEdition,
  }) {
    if (!editionSensitiveCategories.contains(category)) return true;
    return (itemEdition ?? '2014') == characterEdition;
  }
}
