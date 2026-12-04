/// Filtre d'édition appliqué aux catalogues qui mélangent plusieurs
/// catégories `items.category` — ticket Project #7 « Nexus : objets filtrés
/// par édition et armes classées par donnée (avant les objets 2024) ».
///
/// Seules les catégories 'arme'/'armure'/'bouclier' sont concernées par la
/// distinction d'édition d'un personnage (`characters.edition`,
/// `'2014'`/`'2024'`) : ce sont les seules où une future arme/armure 2024
/// pourrait un jour porter le même nom qu'un objet 2014 déjà au catalogue
/// (doublon visible dans la sheet d'ajout, le catalogue de création, le
/// panneau "Infos" de maîtrise ou la feuille « FORME DE L'ARME »).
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
/// Repli par CATÉGORIE sur l'édition '2014' quand aucune ligne de cette
/// catégorie n'existe pour l'édition du personnage — correctif D… (relevé
/// par `regles-dnd` en revue de cette PR) : aucune arme/armure/bouclier 2024
/// n'existe encore en base aujourd'hui, alors que `characters.edition`/
/// `CharacterCreationDraft.edition` peuvent déjà valoir `'2024'` en
/// production (étape "Édition" de la création, dette D118, aucun blocage).
/// Sans ce repli, un personnage 2024 verrait un catalogue d'armes/armures/
/// boucliers totalement VIDE (correspondance stricte sur une édition qui
/// n'existe nulle part dans ces 3 catégories) à chacun des 4 sites câblés —
/// régression bloquante, pas seulement une préparation sans effet. Avec ce
/// repli, un personnage 2024 voit aujourd'hui le catalogue 2014 (tout ce qui
/// existe), exactement comme avant ce chantier ; dès qu'une ligne 2024
/// existera pour une catégorie (prochain ticket DeepCore), il bascule
/// naturellement sur elle SEULE pour cette catégorie (jamais de doublon
/// 2014/2024 du même objet) — voir [filterByEdition].
///
/// [itemEdition] `null` (dans [filterByEdition]) : seulement possible pour
/// une ligne lue d'un cache local écrit avant ce chantier (colonne absente
/// du payload mis en cache) — jamais une vraie valeur de `items.edition`,
/// `not null` en base. Dans ce cas précis, traité comme `'2014'` : toute
/// arme/armure/bouclier en cache avant ce chantier est forcément 2014
/// (aucune donnée 2024 n'existait).
abstract final class ItemEditionFilter {
  static const Set<String> editionSensitiveCategories = {
    'arme',
    'armure',
    'bouclier',
  };

  /// Filtre [items] (catalogue hétérogène : plusieurs catégories possibles,
  /// ou un seul objet par appel des 4 sites câblés par ce ticket) pour
  /// l'édition [characterEdition] du personnage, catégorie SENSIBLE par
  /// catégorie sensible — voir la doc de classe pour le repli sur '2014'
  /// quand une catégorie n'a aucune ligne de l'édition du personnage.
  ///
  /// [categoryOf]/[editionOf] extraient respectivement `items.category` et
  /// `items.edition` de chaque élément de [items] — pur (aucun accès
  /// réseau), appelé deux fois par élément (une passe pour déterminer
  /// l'édition effective de chaque catégorie, une pour filtrer) : sans
  /// incidence pratique, ces catalogues restent de taille modeste (quelques
  /// centaines de lignes au plus).
  static List<T> filterByEdition<T>(
    Iterable<T> items, {
    required String? Function(T item) categoryOf,
    required String? Function(T item) editionOf,
    required String characterEdition,
  }) {
    final editionsSeenByCategory = <String, Set<String>>{};
    for (final item in items) {
      final category = categoryOf(item);
      if (!editionSensitiveCategories.contains(category)) continue;
      editionsSeenByCategory
          .putIfAbsent(category!, () => <String>{})
          .add(editionOf(item) ?? '2014');
    }
    final effectiveEditionByCategory = <String, String>{
      for (final entry in editionsSeenByCategory.entries)
        entry.key: entry.value.contains(characterEdition)
            ? characterEdition
            : '2014',
    };
    return [
      for (final item in items)
        if (_keep(
          category: categoryOf(item),
          itemEdition: editionOf(item),
          effectiveEditionByCategory: effectiveEditionByCategory,
        ))
          item,
    ];
  }

  static bool _keep({
    required String? category,
    required String? itemEdition,
    required Map<String, String> effectiveEditionByCategory,
  }) {
    if (!editionSensitiveCategories.contains(category)) return true;
    // Toujours présente ici : une catégorie sensible n'atteint ce point que
    // si au moins une ligne de [items] l'a déjà renseignée dans la première
    // passe de [filterByEdition] — `?? '2014'` est un filet défensif, non
    // atteignable en pratique.
    final effectiveEdition = effectiveEditionByCategory[category] ?? '2014';
    return (itemEdition ?? '2014') == effectiveEdition;
  }
}
