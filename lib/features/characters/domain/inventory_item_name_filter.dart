import '../../../core/utils/french_text_normalizer.dart';
import 'character_inventory_item.dart';

/// Recherche par nom de l'onglet Sac (ticket Project #7 #416), sans tenir
/// compte des accents, de la casse ni de la forme de l'apostrophe (les claviers
/// iOS écrivent « ’ »). Se cumule avec `InventoryCategoryFilter`.
abstract final class InventoryItemNameFilter {
  /// `true` si [query] filtre quelque chose (une saisie d'espaces, non).
  static bool isActive(String query) => query.trim().isNotEmpty;

  /// Objets de [items] dont le nom contient [query], ordre conservé ; [items]
  /// tel quel si la recherche est vide.
  static List<CharacterInventoryItem> apply(
    List<CharacterInventoryItem> items,
    String query,
  ) {
    if (!isActive(query)) return items;
    final needle = _normalize(query);
    return items
        .where((item) => _normalize(item.name).contains(needle))
        .toList(growable: false);
  }

  static String _normalize(String value) =>
      FrenchTextNormalizer.normalize(value.replaceAll('’', "'"));
}
