import '../domain/magical_tinkering_property.dart';

/// Mapping pur entre les lignes brutes `character_magical_tinkering_properties`
/// (`inventory_item_id`, `created_at`) renvoyées par PostgREST et
/// [MagicalTinkeringProperty] — ticket Project #7 #374, "Fiche V3".
///
/// Suit la même convention défensive que
/// `class_feature_row_mapper.dart::ClassFeatureRowMapper.parseUsesRemaining` :
/// une ligne sans champ exploitable est ignorée plutôt que de faire
/// crasher la lecture de toute la fiche.
abstract final class MagicalTinkeringRowMapper {
  /// Lignes converties et triées par [MagicalTinkeringProperty.createdAt]
  /// CROISSANT (le plus ancien en premier) — contrat consommé par
  /// `MagicalTinkeringState.oldestInventoryItemId`, qui suppose ce tri déjà
  /// fait plutôt que de le refaire lui-même.
  static List<MagicalTinkeringProperty> parse(List<Map<String, dynamic>> rows) {
    final properties = <MagicalTinkeringProperty>[];
    for (final row in rows) {
      final inventoryItemId = row['inventory_item_id'];
      final createdAtRaw = row['created_at'];
      if (inventoryItemId == null || createdAtRaw is! String) continue;
      final createdAt = DateTime.tryParse(createdAtRaw);
      if (createdAt == null) continue;
      properties.add(
        MagicalTinkeringProperty(
          inventoryItemId: inventoryItemId.toString(),
          createdAt: createdAt,
        ),
      );
    }
    properties.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return properties;
  }
}
