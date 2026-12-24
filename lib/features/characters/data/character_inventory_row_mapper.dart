import '../domain/attunement_prerequisites.dart';
import '../domain/character_inventory_item.dart';
import '../domain/currency_kind.dart';
import '../domain/custom_armor_properties.dart';
import '../domain/custom_item_enrichment.dart';
import '../domain/weapon_slot.dart';

/// Fonctions de mapping pures entre les lignes brutes `character_inventory`
/// (avec `items` embarqué via une vraie relation de clé étrangère,
/// `weapon_properties`/`armor_properties` embarquées à leur tour sous
/// `items`, contrairement à `translations`) renvoyées par PostgREST et
/// [CharacterInventoryItem], pour l'onglet "Inventaire".
///
/// Dédié à cet onglet plutôt que réutilisé depuis
/// `character_creation/data/item_row_mapper.dart` (`ItemRowMapper`) : même
/// principe de résolution du nom via `translations`, mais un besoin
/// différent (ligne d'inventaire = jointure `character_inventory` + `items`
/// avec quantité/équipé/poids/coût/rareté/attunement/propriétés d'arme ou
/// d'armure, pas un simple catalogue de choix) — voir le commentaire de
/// classe de `RaceRowMapper` (`character_creation/data/race_row_mapper.dart`)
/// pour le rationale détaillé de cette duplication systématique dans ce
/// dépôt.
abstract final class CharacterInventoryRowMapper {
  static List<Map<String, dynamic>> rowsOf(Map<String, dynamic> row) {
    final raw = row['character_inventory'] as List<dynamic>?;
    return raw?.cast<Map<String, dynamic>>() ?? const [];
  }

  /// Identifiants (`item_id`) à résoudre via `translations`
  /// (`entity_type = 'item'`, `field_name` = 'name' ou 'description'),
  /// normalisés en `String` — une ligne d'objet personnalisé (`item_id` nul)
  /// n'a rien à résoudre et est donc ignorée.
  static Set<String> collectItemIds(List<Map<String, dynamic>> rows) {
    final ids = <String>{};
    for (final row in rows) {
      final itemId = row['item_id'];
      if (itemId != null) {
        ids.add(itemId.toString());
      }
    }
    return ids;
  }

  /// Extrait `items.weight` (colonne `numeric`, en kilogrammes — voir
  /// `domain/character_inventory_item.dart::totalWeight`) de la relation
  /// `items` embarquée sous une ligne `character_inventory`. `null`/type
  /// inattendu retombe sur `null` plutôt que sur `0`, pour distinguer "poids
  /// réellement nul" (ne devrait pas arriver côté contenu peuplé) de "poids
  /// inconnu" en aval (voir [InventoryWeightCalculator]).
  static double? parseUnitWeight(Map<String, dynamic>? itemRow) {
    final weight = itemRow?['weight'];
    return weight is num ? weight.toDouble() : null;
  }

  /// Extrait `character_inventory.custom_weight` (numeric, kg par unité) d'un
  /// objet personnalisé. Clé absente (ancien payload en cache, fiche sans la
  /// colonne) ou type inattendu : `null`, jamais `0`.
  static double? parseCustomWeight(Map<String, dynamic> row) {
    final weight = row['custom_weight'];
    return weight is num ? weight.toDouble() : null;
  }

  /// Extrait le montant de la colonne jsonb `items.cost`
  /// (`{"amount", "currency"}`) en `double` — `null` si [raw] n'est pas une
  /// map exploitable ou si la clé `"amount"` est absente/d'un type inattendu
  /// (jamais `0`, voir `CharacterInventoryItem.costAmount`). Dupliqué depuis
  /// `character_creation/data/item_row_mapper.dart::ItemRowMapper
  /// .parseCostAmount` (qui, lui, retombe sur `0` — besoin différent, une
  /// ligne de catalogue d'achat a toujours un coût affichable) plutôt que
  /// réutilisé, même rationale de duplication que le reste de ce fichier.
  static double? parseCostAmount(dynamic raw) {
    if (raw is! Map) return null;
    final amount = raw['amount'];
    return amount is num ? amount.toDouble() : null;
  }

  /// Extrait `character_inventory.price_override_amount` — spec du prix
  /// d'un objet modifiable : posable sur **toute** ligne, catalogue ou
  /// personnalisée (contrairement à `custom_weight`, réservé à un objet
  /// personnalisé), lu ici indépendamment de `item_id`. `null` si absent ou
  /// d'un type inattendu.
  static num? parsePriceOverrideAmount(Map<String, dynamic> row) {
    final amount = row['price_override_amount'];
    return amount is num ? amount : null;
  }

  /// Extrait `character_inventory.price_override_currency` — `null` si
  /// absente ou hors des 5 codes connus ([currencyKindFromCode]).
  static CurrencyKind? parsePriceOverrideCurrency(Map<String, dynamic> row) =>
      currencyKindFromCode(row['price_override_currency']);

  /// Normalise une relation embarquée à cardinalité 1-1 (`weapon_properties`/
  /// `armor_properties`, jointes par `item_id` qui est leur clé primaire) en
  /// `Map<String, dynamic>?` : PostgREST renvoie normalement un objet direct
  /// pour ce type de relation (FK unique), mais accepte aussi une liste à un
  /// seul élément selon la version — géré défensivement plutôt que de
  /// deviner un seul format.
  static Map<String, dynamic>? _singleEmbedded(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is List && value.isNotEmpty) {
      final first = value.first;
      if (first is Map<String, dynamic>) return first;
    }
    return null;
  }

  /// Résout `weapon_properties` (embarquée sous `items`) en
  /// [CharacterInventoryWeaponProperties], `null` si absente (objet
  /// personnalisé, ou catégorie différente de 'arme').
  static CharacterInventoryWeaponProperties? parseWeaponProperties(
    Map<String, dynamic>? itemRow,
  ) {
    final raw = _singleEmbedded(itemRow?['weapon_properties']);
    if (raw == null) return null;

    final propertiesRaw = raw['properties'];
    final properties = propertiesRaw is List
        ? propertiesRaw.whereType<String>().toList()
        : const <String>[];

    final rangeRaw = raw['range'];
    double? rangeNormal;
    double? rangeMax;
    if (rangeRaw is Map) {
      final normal = rangeRaw['normal'];
      final max = rangeRaw['max'];
      rangeNormal = normal is num ? normal.toDouble() : null;
      rangeMax = max is num ? max.toDouble() : null;
    }

    return CharacterInventoryWeaponProperties(
      damageDice: raw['damage_dice'] as String?,
      damageType: raw['damage_type'] as String?,
      properties: properties,
      rangeNormal: rangeNormal,
      rangeMax: rangeMax,
      weaponCategory: raw['weapon_category'] as String?,
    );
  }

  /// Résout les colonnes `custom_damage_dice`/`custom_damage_type`/
  /// `custom_properties` d'une ligne `character_inventory` (objet
  /// personnalisé "Arme", voir `add_item_flow.dart::CustomItemPickResult`)
  /// en [CharacterInventoryWeaponProperties] — `null` si ni l'un ni l'autre
  /// de `custom_damage_dice`/`custom_damage_type` n'est renseigné (objet
  /// personnalisé "Objet simple", ou objet personnalisé créé avant
  /// l'introduction de ces colonnes). Pas de portée pour une arme
  /// personnalisée (hors scope de la sheet de création, voir
  /// `CustomItemPickResult`) — [CharacterInventoryWeaponProperties
  /// .rangeNormal]/[CharacterInventoryWeaponProperties.rangeMax] restent
  /// donc toujours `null` ici.
  static CharacterInventoryWeaponProperties? parseCustomWeaponProperties(
    Map<String, dynamic> row,
  ) {
    final damageDice = row['custom_damage_dice'] as String?;
    final damageType = row['custom_damage_type'] as String?;
    if (damageDice == null && damageType == null) return null;

    final propertiesRaw = row['custom_properties'];
    final properties = propertiesRaw is List
        ? propertiesRaw.whereType<String>().toList()
        : const <String>[];

    return CharacterInventoryWeaponProperties(
      damageDice: damageDice,
      damageType: damageType,
      properties: properties,
    );
  }

  /// Résout `armor_properties` (embarquée sous `items`) en
  /// [CharacterInventoryArmorProperties], `null` si absente ou si
  /// `ac_base` est manquant/d'un type inattendu (`ac_base` est `not null`
  /// côté base, ce dernier cas ne devrait donc jamais arriver — filet de
  /// sécurité plutôt qu'un crash).
  static CharacterInventoryArmorProperties? parseArmorProperties(
    Map<String, dynamic>? itemRow,
  ) {
    final raw = _singleEmbedded(itemRow?['armor_properties']);
    if (raw == null) return null;
    final acBase = raw['ac_base'];
    if (acBase is! num) return null;

    return CharacterInventoryArmorProperties(
      acBase: acBase.toInt(),
      acDexBonus: raw['ac_dex_bonus'] as String? ?? 'aucun',
      strengthRequirement: (raw['strength_requirement'] as num?)?.toInt(),
      stealthDisadvantage: raw['stealth_disadvantage'] == true,
      slot: raw['slot'] as String?,
    );
  }

  /// Lignes `{id, attunement_prerequisites}` (lecture séparée de la fiche,
  /// ticket Nexus #379) -> prérequis bruts par `items.id`.
  static Map<int, Object?> parseAttunementPrerequisiteRows(
    List<Map<String, dynamic>> rows,
  ) => {
    for (final row in rows)
      if (row['id'] is num && row['attunement_prerequisites'] != null)
        (row['id'] as num).toInt(): row['attunement_prerequisites'],
  };

  /// `items.id` des objets du catalogue de [rows] qui requièrent
  /// l'harmonisation (seuls à pouvoir porter un prérequis).
  static Set<int> collectAttunableItemIds(List<Map<String, dynamic>> rows) => {
    for (final row in rows)
      if (row['item_id'] is num &&
          (row['items'] as Map?)?['requires_attunement'] == true)
        (row['item_id'] as num).toInt(),
  };

  /// Construit les [CharacterInventoryItem] à partir des lignes brutes
  /// `character_inventory` (avec `items(category, weight, cost, rarity,
  /// requires_attunement, consumable, weapon_properties(...),
  /// armor_properties(...))` embarqué) et des noms/descriptions déjà
  /// résolus (`names`/`descriptions`, voir [collectItemIds]). Une ligne sans
  /// `id` exploitable (ne devrait pas arriver, `character_inventory.id` est
  /// la clé primaire) est ignorée plutôt que de faire échouer tout le
  /// mapping.
  ///
  /// Un `item_id` non nul sans traduction résolue retombe sur un libellé
  /// générique ("Objet #12"), même règle que les autres mappers de ce
  /// dépôt ; un objet personnalisé (`item_id` nul) affiche `custom_name`, ou
  /// à défaut un libellé générique neutre ("Objet personnalisé" — ne
  /// devrait normalement pas arriver, contrainte
  /// `character_inventory_item_or_custom` côté base garantissant l'un des
  /// deux).
  ///
  /// `items.attunement_prerequisites` (ticket Nexus #379) est lu s'il est
  /// présent, sinon dans [attunementPrerequisitesByItemId] (lecture séparée
  /// de la fiche, voir `SupabaseCharacterRepository
  /// ._fetchItemAttunementPrerequisiteRows`) ; absent d'un ancien payload ou
  /// d'une base DeepCore antérieure à la migration : aucun prérequis.
  /// [prerequisiteRaceNames]/
  /// [prerequisiteItemNames] nomment ses références.
  static List<CharacterInventoryItem> toCharacterInventoryItems(
    List<Map<String, dynamic>> rows, {
    required Map<String, String> names,
    required Map<String, String> descriptions,
    Map<String, String> prerequisiteRaceNames = const {},
    Map<String, String> prerequisiteItemNames = const {},
    Map<int, Object?> attunementPrerequisitesByItemId = const {},
  }) {
    final result = <CharacterInventoryItem>[];
    for (final row in rows) {
      final id = row['id'] as String?;
      if (id == null) continue;

      final rawItemId = row['item_id'];
      final itemId = rawItemId is num ? rawItemId.toInt() : null;
      final quantity = (row['quantity'] as num?)?.toInt() ?? 1;
      final itemRow = row['items'] as Map<String, dynamic>?;
      // Objet personnalisé : `custom_weight` (kg par unité, P7) ; absent d'un
      // ancien payload -> `null` (jamais 0).
      final unitWeight = itemId != null
          ? parseUnitWeight(itemRow)
          : parseCustomWeight(row);

      final String name;
      if (itemId != null) {
        name = names[itemId.toString()] ?? 'Objet #$itemId';
      } else {
        name = (row['custom_name'] as String?) ?? 'Objet personnalisé';
      }

      // `quantity` <= 0 -> poids de ligne inconnu (`null`), pas `0`/négatif :
      // `character_inventory.quantity` n'a aucune contrainte `CHECK` côté
      // base (vérifié contre le schéma réel), une valeur à 0 ou négative
      // n'est donc pas à exclure défensivement. Sans ce garde-fou, une
      // quantité négative produirait un `totalWeight` négatif qui fausserait
      // silencieusement `InventoryWeightCalculator.totalOf`, et une
      // quantité à 0 afficherait "0 kg" sur la carte malgré la règle
      // documentée sur `CharacterInventoryItem.totalWeight` ("rien n'est
      // affiché plutôt qu'un poids trompeur").
      final hasKnownWeight = unitWeight != null && quantity > 0;

      result.add(
        CharacterInventoryItem(
          id: id,
          itemId: itemId,
          name: name,
          category: itemRow?['category'] as String?,
          quantity: quantity,
          equipped: row['equipped'] == true,
          totalWeight: hasKnownWeight ? unitWeight * quantity : null,
          unitWeight: unitWeight,
          costAmount: itemId != null ? parseCostAmount(itemRow?['cost']) : null,
          description: itemId != null
              ? descriptions[itemId.toString()]
              : row['custom_description'] as String?,
          rarity: itemRow?['rarity'] as String?,
          // Objet personnalisé : harmonisation portée par
          // `custom_requires_attunement` (P7) ; catalogue inchangé.
          requiresAttunement: itemId != null
              ? (itemRow?['requires_attunement'] == true)
              : (row['custom_requires_attunement'] == true),
          isAttuned: row['is_attuned'] == true,
          attunementPrerequisites: itemId != null
              ? AttunementPrerequisites.parse(
                  itemRow?['attunement_prerequisites'] ??
                      attunementPrerequisitesByItemId[itemId],
                  raceNames: prerequisiteRaceNames,
                  itemNames: {...names, ...prerequisiteItemNames},
                )
              : null,
          // Un objet personnalisé n'a pas de ligne `items` (donc pas de
          // colonne `consumable` à lire), mais le ticket Project #7 "Icônes
          // par catégorie d'objet + catégories manquantes" (11/12/2026)
          // demande que choisir le type "Consommable" à la création se
          // comporte comme un objet du catalogue consommable (action
          // "Utiliser", filtre "Consommables") — dérivé ici de `custom_kind`,
          // entièrement côté client.
          consumable: itemId != null
              ? (itemRow?['consumable'] == true)
              : (row['custom_kind'] == CustomItemKinds.consumable),
          notes: row['notes'] as String?,
          weaponProperties: itemId != null
              ? parseWeaponProperties(itemRow)
              : parseCustomWeaponProperties(row),
          // Armure/bouclier personnalisé (P7) : mêmes propriétés qu'une armure
          // du catalogue, pour un calcul de CA unique.
          armorProperties: itemId != null
              ? parseArmorProperties(itemRow)
              : customArmorPropertiesOf(
                  kind: row['custom_kind'] as String?,
                  acBase: _asIntOrNull(row['custom_ac_base']),
                  armorCategory: row['custom_armor_category'] as String?,
                ),
          weaponSlot: WeaponSlot.fromValue(row['weapon_slot'] as String?),
          acBonus: (itemRow?['ac_bonus'] as num?)?.toInt(),
          acBonusKind: itemRow?['ac_bonus_kind'] as String?,
          // Colonnes P7 (lecture seule) : réservées aux objets personnalisés ;
          // clés absentes d'un ancien payload -> `null`/0/`false`, sans crash.
          customKind: itemId == null ? row['custom_kind'] as String? : null,
          magicBonus: itemId == null ? _asInt(row['custom_magic_bonus']) : 0,
          customAcBase: itemId == null
              ? _asIntOrNull(row['custom_ac_base'])
              : null,
          customArmorCategory: itemId == null
              ? row['custom_armor_category'] as String?
              : null,
          customRequiresAttunement:
              itemId == null && row['custom_requires_attunement'] == true,
          customWeaponCategory: itemId == null
              ? row['custom_weapon_category'] as String?
              : null,
          customWeaponRange: itemId == null
              ? row['custom_weapon_range'] as String?
              : null,
          // Surcharge de prix (spec du prix d'un objet modifiable) : lue
          // indépendamment de `item_id`, posable sur un objet du catalogue
          // comme sur un objet personnalisé.
          priceOverrideAmount: parsePriceOverrideAmount(row),
          priceOverrideCurrency: parsePriceOverrideCurrency(row),
          // `items.is_wearable_accessory` (ticket Project #7 #370/#367
          // révisé) : jamais pour un objet personnalisé, aucune ligne
          // `items` à lire (voir la doc de classe de
          // `CharacterInventoryItem.isWearableAccessory`).
          isWearableAccessory:
              itemId != null && itemRow?['is_wearable_accessory'] == true,
        ),
      );
    }
    return result;
  }

  static int? _asIntOrNull(dynamic value) =>
      value is num ? value.toInt() : null;

  static int _asInt(dynamic value) => _asIntOrNull(value) ?? 0;
}
