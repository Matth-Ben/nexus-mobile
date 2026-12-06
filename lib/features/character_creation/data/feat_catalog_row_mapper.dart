/// Fonction de mapping pure minimale pour résoudre les noms/descriptions de
/// `feats` via `translations` au catalogue de dons de l'écran "Dons &
/// augmentations" (ticket Project #7 PR 3/6,
/// `data/character_creation_repository.dart::fetchFeatCatalog`).
///
/// Le reste du mapping (identifiants à résoudre, construction des
/// `LevelUpFeatOption`) est déjà couvert par
/// `characters/data/level_up_feat_row_mapper.dart::LevelUpFeatRowMapper`,
/// réutilisé tel quel (même structure `feats`/`translations` que la montée
/// de niveau) : seule cette conversion `{entity_id: value}` manque encore
/// côté `character_creation`, dupliquée depuis
/// `ClassRowMapper.parseTranslatedValues` par la même convention que le
/// reste de ce dossier (ne jamais coupler deux mappers entre eux pour ce
/// bout de logique partagée).
abstract final class FeatCatalogRowMapper {
  /// Parse les lignes brutes de `translations` (colonnes réelles
  /// `entity_id`/`value`, PAS `name`) en `{entity_id: value}`. Une ligne
  /// sans `entity_id`/`value` exploitable est ignorée plutôt que de faire
  /// échouer tout le mapping.
  static Map<String, String> parseTranslatedValues(
    List<Map<String, dynamic>> rawRows,
  ) {
    final values = <String, String>{};
    for (final row in rawRows) {
      final entityId = row['entity_id'] as String?;
      final value = row['value'] as String?;
      if (entityId != null && value != null) {
        values[entityId] = value;
      }
    }
    return values;
  }
}
