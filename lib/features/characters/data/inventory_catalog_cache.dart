import '../../../core/cache/reference_data_cache.dart';
import 'character_row_mapper.dart';

/// Colonnes `items` du catalogue d'inventaire : tout ce qu'il faut pour
/// construire une ligne d'inventaire complète (mêmes colonnes `items` que le
/// détail de fiche, `SupabaseCharacterRepository.fetchCharacterDetail`).
/// Partagées par le catalogue (`fetchInventoryCatalog`) et la fiche d'un objet
/// du butin de groupe (`GroupRepository.fetchTreasureItemDetails`).
///
/// `attunement_prerequisites` (ticket Nexus #379, migration DeepCore
/// `20261223100000`) : sur une base où la colonne n'existe pas encore
/// (42703/PGRST204), les deux appelants relisent avec
/// [inventoryCatalogItemColumnsWithoutPrerequisites].
const String inventoryCatalogItemColumns = '''
    id, category, weight, cost, rarity, requires_attunement, consumable,
    ac_bonus, ac_bonus_kind, edition, is_wearable_accessory, attunement_prerequisites,
    weapon_properties(damage_dice, damage_type, properties, range),
    armor_properties(ac_base, ac_dex_bonus, strength_requirement, stealth_disadvantage, slot)
  ''';

/// [inventoryCatalogItemColumns] sans `attunement_prerequisites` : repli
/// pour une base DeepCore antérieure à la migration `20261223100000`.
const String inventoryCatalogItemColumnsWithoutPrerequisites = '''
    id, category, weight, cost, rarity, requires_attunement, consumable,
    ac_bonus, ac_bonus_kind, edition, is_wearable_accessory,
    weapon_properties(damage_dice, damage_type, properties, range),
    armor_properties(ac_base, ac_dex_bonus, strength_requirement, stealth_disadvantage, slot)
  ''';

/// `true` si [code] (SQLSTATE/PostgREST) signale une colonne inconnue.
bool isMissingColumnErrorCode(String? code) =>
    code == '42703' || code == 'PGRST204';

/// Forme et lecture du cache du catalogue d'objets de l'onglet « Inventaire »
/// (`SupabaseCharacterRepository.fetchInventoryCatalog`, T5b-2/F20), rangé
/// dans [ReferenceDataCache] sous [key].
///
/// Le payload garde les lignes `items` **brutes** (catégorie, poids, coût,
/// rareté, harmonisation, consommable, bonus de CA, propriétés d'arme et
/// d'armure) et les lignes `translations` brutes (noms et descriptions) : c'est
/// exactement ce qu'il faut pour construire, hors ligne, une ligne
/// d'inventaire **complète** (même mapper que pour une ligne du serveur,
/// `CharacterInventoryRowMapper`) pour un objet ajouté hors ligne.
///
/// Donnée de référence publique : jamais purgée à la déconnexion par un
/// cloisonnement par compte (la purge totale de `ReferenceDataCache.clear`
/// la vide comme tout le reste, sans conséquence au-delà d'un re-fetch).
abstract final class InventoryCatalogCache {
  /// Clé unique (le catalogue est le même pour tous les comptes ; la langue de
  /// l'app est fixe, comme pour `item_catalog`).
  static const String key = 'inventory_catalog';

  /// Version du payload : 2 = champs élargis de T5b-2 (rareté, CA, propriétés
  /// d'arme/armure, descriptions). Un payload sans cette clé, ou d'une
  /// version antérieure, n'est jamais considéré frais ([isCurrent]) : refetch
  /// si l'appareil est en ligne, repli tolérant (objets partiels) sinon.
  ///
  /// `edition` ajoutée aux colonnes sélectionnées (chantier "objets filtrés
  /// par édition") SANS bump de version : une ligne en cache antérieure à ce
  /// chantier n'a jamais cette clé, et `InventoryCatalogRowMapper`/
  /// `ItemEditionFilter` traitent une `edition` absente comme `'2014'` — la
  /// seule valeur possible avant ce chantier (aucune arme/armure 2024
  /// n'existait), donc sans risque de mauvais classement pour un cache
  /// existant.
  ///
  /// `is_wearable_accessory` ajoutée (ticket Project #7 #370/#367 révisé)
  /// SANS bump non plus, même rationale qu'`edition` : une ligne en cache
  /// antérieure à cette migration n'a jamais cette clé,
  /// `CharacterInventoryRowMapper.toCharacterInventoryItems` traite alors
  /// cette absence comme `false` — exactement la valeur par défaut de la
  /// colonne côté base pour tout objet non repeuplé, aucun risque de
  /// mauvais classement.
  ///
  /// 3 = `attunement_prerequisites` ajoutée (ticket Nexus #379) : un cache v2
  /// n'est plus « frais », il est relu en ligne pour obtenir les prérequis
  /// d'harmonisation (sinon, hors ligne, il reste lu tel quel : aucun
  /// prérequis). Un catalogue relu sur une base sans cette colonne est rangé
  /// en version [legacyPayloadVersion] pour être relu une fois la migration
  /// appliquée.
  static const int payloadVersion = 3;

  /// Version d'un payload sans `attunement_prerequisites`.
  static const int legacyPayloadVersion = 2;

  static Map<String, dynamic> buildPayload({
    required List<Map<String, dynamic>> itemRows,
    required List<Map<String, dynamic>> nameRows,
    required List<Map<String, dynamic>> descriptionRows,
    int version = payloadVersion,
  }) => {
    'version': version,
    'items': itemRows,
    'itemNames': nameRows,
    'itemDescriptions': descriptionRows,
  };

  /// `true` si [payload] est au format courant.
  static bool isCurrent(Object? payload) =>
      payload is Map && payload['version'] == payloadVersion;

  /// Lit le catalogue en cache, quel que soit son âge ; `null` si absent ou
  /// illisible. Jamais d'exception (best-effort : un cache corrompu est un
  /// cache absent).
  static Future<InventoryCatalogSnapshot?> read(
    ReferenceDataCache cache,
  ) async {
    try {
      return InventoryCatalogSnapshot.fromPayload(await cache.get(key));
    } catch (_) {
      return null;
    }
  }
}

/// Catalogue décodé du cache : lignes `items` par identifiant, noms et
/// descriptions résolus.
class InventoryCatalogSnapshot {
  const InventoryCatalogSnapshot({
    required this.itemRows,
    required this.names,
    required this.descriptions,
  });

  /// Décode [payload] ; `null` si ce n'est pas une map. Tolérant : une clé
  /// absente (cache d'une version antérieure) donne des collections vides, une
  /// ligne sans `id` entier est ignorée.
  static InventoryCatalogSnapshot? fromPayload(Object? payload) {
    if (payload is! Map) return null;
    final rows = <int, Map<String, dynamic>>{};
    final rawItems = payload['items'];
    if (rawItems is List) {
      for (final entry in rawItems) {
        if (entry is! Map) continue;
        final row = Map<String, dynamic>.from(entry);
        final id = row['id'];
        if (id is num) rows[id.toInt()] = row;
      }
    }
    return InventoryCatalogSnapshot(
      itemRows: rows,
      names: _translations(payload['itemNames']),
      descriptions: _translations(payload['itemDescriptions']),
    );
  }

  static Map<String, String> _translations(Object? raw) {
    if (raw is! List) return const {};
    return CharacterRowMapper.parseTranslatedNames([
      for (final entry in raw)
        if (entry is Map) Map<String, dynamic>.from(entry),
    ]);
  }

  /// Lignes `items` brutes, par `items.id`.
  final Map<int, Map<String, dynamic>> itemRows;

  /// Noms et descriptions, clés = `items.id` en chaîne.
  final Map<String, String> names;
  final Map<String, String> descriptions;
}
