import 'attunement_prerequisites.dart';
import 'currency_kind.dart';
import 'custom_item_enrichment.dart';
import 'weapon_slot.dart';

/// Une ligne `character_inventory` résolue pour l'onglet "Inventaire" —
/// `presentation/widgets/character_inventory_tab_body.dart`. Voir
/// `data/character_inventory_row_mapper.dart` pour la résolution depuis
/// `character_inventory`/`items`/`translations`/`weapon_properties`/
/// `armor_properties`.
///
/// Volontairement une classe simple (pas `freezed`), même précédent que
/// `CharacterSpellEntry`/`CharacterClassFeature`/`CharacterDetailClassRow` :
/// donnée en lecture seule affichée telle quelle, aucune égalité
/// structurelle fine nécessaire.
class CharacterInventoryItem {
  const CharacterInventoryItem({
    required this.id,
    this.itemId,
    required this.name,
    this.category,
    required this.quantity,
    required this.equipped,
    this.totalWeight,
    this.unitWeight,
    this.costAmount,
    this.description,
    this.rarity,
    this.requiresAttunement = false,
    this.isAttuned = false,
    this.consumable = false,
    this.notes,
    this.weaponProperties,
    this.armorProperties,
    this.weaponSlot,
    this.acBonus,
    this.acBonusKind,
    this.customKind,
    this.magicBonus = 0,
    this.customAcBase,
    this.customArmorCategory,
    this.customRequiresAttunement = false,
    this.customWeaponCategory,
    this.customWeaponRange,
    this.priceOverrideAmount,
    this.priceOverrideCurrency,
    this.isWearableAccessory = false,
    this.attunementPrerequisites,
    this.infusionRequiresAttunement = false,
    this.attunementInvalid = false,
  });

  /// `items.attunement_prerequisites` (migration DeepCore `20261223100000`,
  /// ticket Nexus #379) : disjonction de prérequis d'harmonisation, `null` =
  /// aucun (colonne nulle, objet personnalisé, base antérieure à la
  /// migration). Évalué par `AttunementRules`.
  final AttunementPrerequisites? attunementPrerequisites;

  /// `true` si une infusion d'Artificier posée sur cet objet requiert
  /// l'harmonisation (`class_options.requires_attunement`, D349). Résolu à la
  /// lecture de la fiche par `AttunementRules.resolve`, jamais stocké.
  final bool infusionRequiresAttunement;

  /// `true` si l'objet est harmonisé ([isAttuned]) mais que son prérequis
  /// n'est plus rempli (« harmonisation invalide », décision 3 du ticket
  /// #379) : ses propriétés magiques sont suspendues. Calculé à la lecture
  /// par `AttunementRules.resolve`, jamais écrit en base.
  final bool attunementInvalid;

  /// Harmonisation requise **effective** : celle de l'objet lui-même
  /// ([requiresAttunement]) ou celle d'une infusion posée dessus
  /// ([infusionRequiresAttunement]) — ce qui le rend harmonisable et le fait
  /// compter dans le plafond.
  bool get effectiveRequiresAttunement =>
      requiresAttunement || infusionRequiresAttunement;

  /// Harmonisation en vigueur : harmonisé et non invalide. Seule condition
  /// d'application des propriétés magiques d'un objet qui requiert
  /// l'harmonisation.
  bool get hasActiveAttunement => isAttuned && !attunementInvalid;

  /// `character_inventory.custom_kind` brut ('arme'/'armure'/'bouclier'/
  /// 'autre'), `null` pour un objet du catalogue ou un ancien objet
  /// personnalisé sans type : voir [resolvedCustomKind] (P7, lecture seule).
  final String? customKind;

  /// `character_inventory.custom_magic_bonus` (0..3, `null` en base = 0).
  final int magicBonus;

  /// `true` si le bonus magique est **suspendu** : l'objet porte un bonus mais
  /// requiert l'harmonisation sans l'être, ou avec une harmonisation invalide
  /// ([attunementInvalid], ticket #379) — la CA de base d'une armure, elle,
  /// reste comptée.
  bool get isMagicBonusSuspended =>
      magicBonus > 0 && requiresAttunement && !hasActiveAttunement;

  /// `character_inventory.custom_ac_base` (CA de base d'une armure, bonus
  /// d'un bouclier), `null` si non renseigné. Pas encore utilisé par la CA.
  final int? customAcBase;

  /// `character_inventory.custom_armor_category` ('legere'/'intermediaire'/
  /// 'lourde'), `null` si non renseigné.
  final String? customArmorCategory;

  /// `character_inventory.custom_requires_attunement` brut. Pour un objet
  /// personnalisé, [requiresAttunement] reprend cette valeur (P7 PR 2).
  final bool customRequiresAttunement;

  /// `character_inventory.custom_weapon_category` ('courante'/'guerre').
  final String? customWeaponCategory;

  /// `character_inventory.custom_weapon_range` ('melee'/'distance').
  final String? customWeaponRange;

  /// Type d'un objet personnalisé : [customKind], ou, pour un ancien objet
  /// sans type, 'arme' s'il porte un dé de dégâts (sans backfill en base).
  /// `null` pour un objet du catalogue.
  String? get resolvedCustomKind {
    if (!isCustom) return null;
    return customKind ?? (weaponProperties?.damageDice != null ? 'arme' : null);
  }

  /// `true` pour une arme du catalogue (`category == 'arme'`) ou un objet
  /// personnalisé de type arme ([resolvedCustomKind], y compris un ancien
  /// objet à dé de dégâts sans type) : source unique de classement « Armes »,
  /// d'équipement par set et de calcul d'attaque/dégâts (P7 PR 2b).
  bool get isWeapon =>
      category == 'arme' || resolvedCustomKind == CustomItemKinds.weapon;

  /// `true` pour un objet personnalisé de type armure ou bouclier (P7).
  bool get isCustomArmorOrShield =>
      isCustom &&
      (customKind == CustomItemKinds.armor ||
          customKind == CustomItemKinds.shield);

  /// `true` pour une armure/un bouclier du catalogue ou personnalisé : source
  /// unique du filtre « Armures ».
  bool get isArmorOrShield =>
      category == 'armure' || category == 'bouclier' || isCustomArmorOrShield;

  /// `true` pour un objet personnalisé de type `tresor` (ticket Project #7
  /// "Icônes par catégorie d'objet + catégories manquantes", 11/12/2026) —
  /// source du filtre [InventoryCategoryFilter.treasure]. Jamais un objet du
  /// catalogue (hors périmètre de ce ticket, aucune colonne équivalente sur
  /// `items`).
  bool get isTreasure => isCustom && customKind == CustomItemKinds.treasure;

  /// Clé de catégorie d'inventaire ('arme'/'armure'/'bouclier') d'un objet
  /// personnalisé typé, pour son icône et son libellé ; `null` sinon
  /// (catalogue : voir [category]).
  String? get customCategoryKey => switch (customKind) {
    CustomItemKinds.weapon when isCustom => 'arme',
    CustomItemKinds.armor when isCustom => 'armure',
    CustomItemKinds.shield when isCustom => 'bouclier',
    _ => null,
  };

  /// `items.ac_bonus` — bonus de CA d'un objet magique (Anneau de
  /// protection +1, Armure +2...), `null` sinon. S'applique selon
  /// [acBonusKind], voir `domain/armor_class_calculator.dart`.
  final int? acBonus;

  /// `items.ac_bonus_kind` : 'toujours', 'avec_armure',
  /// 'sans_armure_ni_bouclier' ou 'base_sans_armure'.
  final String? acBonusKind;

  /// `character_inventory.id` (uuid).
  final String id;

  /// `character_inventory.item_id`, `null` pour un objet personnalisé (texte
  /// libre, `custom_name` renseigné côté base) — voir [isCustom].
  final int? itemId;

  /// Nom affiché : résolu via `translations` (`entity_type = 'item'`) pour
  /// un objet du catalogue, ou `character_inventory.custom_name` pour un
  /// objet personnalisé.
  final String name;

  /// `items.category` ('arme'/'armure'/'bouclier'/'outil'/
  /// 'equipement_general'/'objet_magique'/'monture_vehicule'), `null` pour
  /// un objet personnalisé — aucune catégorie n'existe alors à résoudre (pas
  /// de ligne `items` du tout, voir [isCustom]). Ne pas confondre avec le
  /// `null`/catégorie inconnue de `character_creation/domain
  /// /equipment_category_rules.dart` (qui retombe sur un libellé générique
  /// "Équipement") : ici `null` signifie précisément "objet personnalisé",
  /// affiché avec son propre libellé dédié — voir
  /// `domain/inventory_category_rules.dart`.
  final String? category;

  final int quantity;

  final bool equipped;

  /// Poids total de la ligne (poids unitaire `items.weight` × [quantity]),
  /// déjà multiplié par l'appelant (voir
  /// `CharacterInventoryRowMapper.toCharacterInventoryItems`) — `null` si
  /// inconnu : soit un objet personnalisé (aucune ligne `items`, donc aucun
  /// poids stocké nulle part côté schéma actuel — écart avec la maquette,
  /// qui affiche un poids même pour un objet personnalisé, voir le
  /// commentaire de classe de `character_inventory_tab_body.dart`), soit un
  /// objet du catalogue dont `items.weight` est lui-même `null` en base.
  ///
  /// Exprimé en kilogrammes, pas en livres : `items.weight` est stocké en kg
  /// côté base (voir le commentaire d'unité de
  /// `20260825091000_seed_items_equipment.sql` dans le dépôt web), alors que
  /// la maquette de cet onglet affiche "LBS" — écart de convention d'unité
  /// entre la maquette (probablement calquée sur le SRD anglophone) et le
  /// schéma réel, tranché en faveur du schéma réel plutôt que d'introduire
  /// une conversion approximative kg -> lb. Voir aussi
  /// `domain/inventory_stat_boxes_resolver.dart`.
  final double? totalWeight;

  /// Poids unitaire brut `items.weight` (avant multiplication par
  /// [quantity], contrairement à [totalWeight]) — panneau "Infos", ligne
  /// "Poids unitaire" (`presentation/widgets/item_info_panel.dart`). `null`
  /// pour un objet personnalisé ou si `items.weight` est nul en base, même
  /// convention que [totalWeight] (jamais "0 kg" trompeur), mais **sans** le
  /// garde-fou `quantity > 0` de [totalWeight] : un poids unitaire reste
  /// significatif même pour une ligne à quantité nulle/négative (donnée
  /// incohérente ne devrait pas arriver, voir
  /// `data/character_inventory_row_mapper.dart`).
  final double? unitWeight;

  /// Montant unitaire de `items.cost` (jsonb `{amount, currency}`, `currency`
  /// toujours "gp" — même hypothèse que
  /// `character_creation/domain/item_option.dart`), `null` pour un objet
  /// personnalisé (aucune ligne `items`) ou si `items.cost` lui-même est nul
  /// en base — jamais `0`, même philosophie que [totalWeight] ("rien affiché
  /// plutôt qu'un montant trompeur"), voir `presentation/widgets
  /// /item_info_panel.dart`.
  final double? costAmount;

  /// `character_inventory.price_override_amount` — spec du prix d'un objet
  /// modifiable : surcharge du [costAmount] officiel pour un objet du
  /// catalogue, ou prix fixé pour un objet personnalisé (même colonne dans
  /// les deux cas, posable sur toute ligne, voir
  /// `domain/offline_state_writes.dart::InventoryStatePatch`). `null` =
  /// aucune surcharge/aucun prix fixé. Toujours non nul en même temps que
  /// [priceOverrideCurrency] (contrainte de cohérence côté base).
  final num? priceOverrideAmount;

  /// `character_inventory.price_override_currency`.
  final CurrencyKind? priceOverrideCurrency;

  /// `items.is_wearable_accessory` — vrai si l'objet peut être assigné à
  /// l'un des 3 emplacements "accessoire" génériques de l'onglet "Équip."
  /// (`CharacterEquipmentRadialHub`, ticket Project #7 #370/#367 révisé :
  /// migration DeepCore `20261222090000_items_wearable_accessory.sql`,
  /// colonne booléenne simple — pas de typage par emplacement anneau/
  /// amulette/cape/ceinture/bottes/bracelets/gants, décision de Matthias du
  /// 21/12/2026). `false` par défaut pour tout objet du catalogue antérieur
  /// à cette migration (non repeuplé, tâche de contenu séparée) ET pour tout
  /// objet personnalisé (`itemId` nul, aucune ligne `items` à lire) — aucune
  /// colonne `custom_*` équivalente n'existe, un objet personnalisé ne peut
  /// donc jamais occuper un emplacement "accessoire" aujourd'hui.
  final bool isWearableAccessory;

  /// Montant effectivement affiché (surcharge si posée, sinon [costAmount]
  /// officiel) ; `null` = « Non estimé » (ni prix officiel ni surcharge/prix
  /// personnalisé), voir `presentation/widgets/item_info_panel.dart`.
  num? get displayedPriceAmount => priceOverrideAmount ?? costAmount;

  /// Devise de [displayedPriceAmount] — toujours l'or pour un prix officiel
  /// (`items.cost.currency` toujours `"gp"` en pratique, voir [costAmount]).
  CurrencyKind get displayedPriceCurrency => priceOverrideAmount != null
      ? (priceOverrideCurrency ?? CurrencyKind.gold)
      : CurrencyKind.gold;

  /// `true` si [displayedPriceAmount] est une **surcharge** du prix officiel
  /// d'un objet du catalogue (pastille « Modifié ») — jamais pour un objet
  /// personnalisé, qui n'a pas de prix officiel à surcharger (spec §1.2).
  bool get priceIsOverridden => !isCustom && priceOverrideAmount != null;

  /// Description : résolue via `translations` (`entity_type = 'item'`,
  /// `field_name = 'description'`) pour un objet du catalogue, ou
  /// `character_inventory.custom_description` (texte libre saisi à la
  /// création, voir `presentation/widgets/add_item_flow.dart
  /// ::CustomItemPickResult`) pour un objet personnalisé — jamais
  /// `character_inventory.notes` (réservé à une annotation personnelle
  /// distincte, voir [notes]). `null` si aucune des deux sources ne porte de
  /// valeur.
  final String? description;

  /// `items.rarity` (text, nullable, aucune valeur peuplée dans le contenu
  /// actuel — colonne prête pour de futurs objets magiques, voir le
  /// commentaire de classe de `data/character_inventory_row_mapper.dart`)
  /// — `null` pour un objet personnalisé ou un objet du catalogue non
  /// magique.
  final String? rarity;

  /// `items.requires_attunement` pour un objet du catalogue, ou
  /// `character_inventory.custom_requires_attunement` pour un objet
  /// personnalisé (P7 PR 2, résolu par les mappers). Capacité statique de l'objet
  /// (peut-il être harmonisé), à ne pas confondre avec [isAttuned] (est-il
  /// *actuellement* harmonisé par ce personnage).
  final bool requiresAttunement;

  /// `character_inventory.is_attuned` — vrai si ce personnage a
  /// actuellement harmonisé cet objet (voir
  /// `docs/cahier-des-charges/11-fonctionnalites-a-ajouter.md`, section
  /// "Onglet Inventaire" : "Suivi du nombre d'objets harmonisés (attunement,
  /// limite de 3 en 5e)"). Aucune contrainte côté base ne garantit que ce
  /// champ reste `false` quand [requiresAttunement] est faux — c'est
  /// l'interface qui ne propose jamais la bascule dans ce cas (voir
  /// `item_action_sheet.dart`/`item_info_panel.dart`), même principe que
  /// les autres invariants "portés par l'UI" de ce dépôt. Écrit par un repos
  /// (« S'harmoniser pendant un repos ») ou « Rompre l'harmonisation »
  /// (ticket Nexus #379, `presentation/widgets/item_action_sheet.dart`/
  /// `rest_sheet.dart`), voir `CharacterRepository.setInventoryItemAttuned`
  /// et `domain/attunement_rules.dart`. Le nombre total d'objets
  /// harmonisés du personnage se lit sur
  /// `CharacterDetail.attunedItemCount`.
  final bool isAttuned;

  /// `items.consumable` pour un objet du catalogue — conditionne
  /// l'affichage de l'action "Utiliser" (voir `presentation/widgets
  /// /item_action_sheet.dart`) et le filtre "Consommables" de l'onglet
  /// Inventaire (`domain/inventory_category_filter.dart`). Pour un objet
  /// personnalisé (aucune ligne `items`), dérivé côté client de
  /// `customKind == CustomItemKinds.consumable` (ticket Project #7 "Icônes
  /// par catégorie d'objet + catégories manquantes", 11/12/2026, voir
  /// `data/character_inventory_row_mapper.dart`) — `false` pour tout autre
  /// type personnalisé, même un objet visiblement consommable saisi en
  /// texte libre sous un autre type.
  final bool consumable;

  /// `character_inventory.notes` (text, nullable) — existe pour tout objet,
  /// catalogue ou personnalisé (colonne directe sur `character_inventory`,
  /// pas sur `items`).
  final String? notes;

  /// Caractéristiques d'arme : résolues via `weapon_properties` (jointe par
  /// `item_id`) pour une arme du catalogue, ou via
  /// `character_inventory.custom_damage_dice`/`custom_damage_type`/
  /// `custom_properties` pour un objet personnalisé "Arme" (voir
  /// `presentation/widgets/add_item_flow.dart::CustomItemPickResult`) —
  /// jamais de portée dans ce second cas ([CharacterInventoryWeaponProperties
  /// .rangeNormal]/[CharacterInventoryWeaponProperties.rangeMax] toujours
  /// `null`, hors scope de la sheet de création). `null` pour tout autre
  /// objet (objet personnalisé "Objet simple", ou objet du catalogue de
  /// catégorie différente de 'arme').
  final CharacterInventoryWeaponProperties? weaponProperties;

  /// Caractéristiques d'armure/bouclier (`armor_properties`, jointe par
  /// `item_id`), `null` pour tout objet qui n'est pas une armure/un bouclier
  /// du catalogue.
  final CharacterInventoryArmorProperties? armorProperties;

  /// `character_inventory.weapon_slot` — non-`null` seulement pour une arme
  /// actuellement équipée assignée à un set (« set principal »/« set
  /// secondaire »), voir `weapon_slot_rules.dart::WeaponSlotRules`. `null`
  /// pour toute autre ligne (objet non équipé, armure/bouclier équipé,
  /// objet personnalisé).
  final WeaponSlot? weaponSlot;

  /// Vrai pour un objet hors catalogue (`item_id` nul) — affiché avec un
  /// badge en pointillés plutôt qu'une icône de catégorie, voir
  /// `presentation/widgets/character_inventory_item_card.dart`.
  bool get isCustom => itemId == null;

  /// Copie avec une autre [quantity] superposée depuis la file hors ligne
  /// (usage d'un objet, T5b-3) : le poids total est recalculé comme le mapper
  /// ([unitWeight] x quantité, `null` si le poids unitaire est inconnu).
  CharacterInventoryItem copyWithQuantity(int quantity) => _copy(
    quantity: quantity,
    totalWeight: unitWeight != null && quantity > 0
        ? unitWeight! * quantity
        : null,
  );

  /// Copie avec l'état équipé/set d'arme/harmonisé/surcharge de prix
  /// superposé depuis la file hors ligne (T5a, spec du prix d'un objet
  /// modifiable). [weaponSlot] n'est pris en compte que si
  /// [changeWeaponSlot] (distingue « ne pas toucher » de « effacer »), même
  /// principe pour [priceOverrideAmount]/[priceOverrideCurrency] avec
  /// [changePriceOverride].
  CharacterInventoryItem copyWithPendingState({
    bool? equipped,
    bool changeWeaponSlot = false,
    WeaponSlot? weaponSlot,
    bool? isAttuned,
    bool changePriceOverride = false,
    num? priceOverrideAmount,
    CurrencyKind? priceOverrideCurrency,
  }) => _copy(
    equipped: equipped,
    isAttuned: isAttuned,
    weaponSlot: changeWeaponSlot ? weaponSlot : this.weaponSlot,
    priceOverrideAmount: changePriceOverride
        ? priceOverrideAmount
        : this.priceOverrideAmount,
    priceOverrideCurrency: changePriceOverride
        ? priceOverrideCurrency
        : this.priceOverrideCurrency,
  );

  /// Copie avec l'état d'harmonisation résolu à la lecture
  /// (`AttunementRules.resolve`, ticket #379).
  CharacterInventoryItem copyWithAttunementResolution({
    required bool infusionRequiresAttunement,
    required bool attunementInvalid,
  }) => _copy(
    infusionRequiresAttunement: infusionRequiresAttunement,
    attunementInvalid: attunementInvalid,
  );

  /// Unique point où tous les champs sont recopiés à la main : les
  /// `copyWith*` publics y passent pour ne jamais en perdre un (P7).
  CharacterInventoryItem _copy({
    int? quantity,
    bool? equipped,
    bool? isAttuned,
    bool? infusionRequiresAttunement,
    bool? attunementInvalid,
    Object? totalWeight = _keep,
    Object? weaponSlot = _keep,
    Object? priceOverrideAmount = _keep,
    Object? priceOverrideCurrency = _keep,
  }) => CharacterInventoryItem(
    id: id,
    itemId: itemId,
    name: name,
    category: category,
    quantity: quantity ?? this.quantity,
    equipped: equipped ?? this.equipped,
    totalWeight: identical(totalWeight, _keep)
        ? this.totalWeight
        : totalWeight as double?,
    unitWeight: unitWeight,
    costAmount: costAmount,
    description: description,
    rarity: rarity,
    requiresAttunement: requiresAttunement,
    isAttuned: isAttuned ?? this.isAttuned,
    consumable: consumable,
    notes: notes,
    weaponProperties: weaponProperties,
    armorProperties: armorProperties,
    weaponSlot: identical(weaponSlot, _keep)
        ? this.weaponSlot
        : weaponSlot as WeaponSlot?,
    acBonus: acBonus,
    acBonusKind: acBonusKind,
    customKind: customKind,
    magicBonus: magicBonus,
    customAcBase: customAcBase,
    customArmorCategory: customArmorCategory,
    customRequiresAttunement: customRequiresAttunement,
    customWeaponCategory: customWeaponCategory,
    customWeaponRange: customWeaponRange,
    priceOverrideAmount: identical(priceOverrideAmount, _keep)
        ? this.priceOverrideAmount
        : priceOverrideAmount as num?,
    priceOverrideCurrency: identical(priceOverrideCurrency, _keep)
        ? this.priceOverrideCurrency
        : priceOverrideCurrency as CurrencyKind?,
    isWearableAccessory: isWearableAccessory,
    attunementPrerequisites: attunementPrerequisites,
    infusionRequiresAttunement:
        infusionRequiresAttunement ?? this.infusionRequiresAttunement,
    attunementInvalid: attunementInvalid ?? this.attunementInvalid,
  );
}

const Object _keep = Object();

/// Caractéristiques d'arme — `public.weapon_properties` pour un objet du
/// catalogue (`category == 'arme'`), ou les colonnes `custom_*` de
/// `character_inventory` pour un objet personnalisé "Arme" (`category`
/// alors `null`, voir [CharacterInventoryItem.isCustom]) — d'un
/// [CharacterInventoryItem]. Voir le panneau "Infos"
/// (`presentation/widgets/item_info_panel.dart`), section "Dégâts"/
/// "Propriétés"/"Portée", affichée dès que cette propriété est non nulle
/// (pas de condition sur `category`).
///
/// Volontairement une classe simple (pas `freezed`), même précédent que le
/// reste de ce fichier.
class CharacterInventoryWeaponProperties {
  const CharacterInventoryWeaponProperties({
    required this.damageDice,
    required this.damageType,
    required this.properties,
    this.rangeNormal,
    this.rangeMax,
    this.weaponCategory,
  });

  /// `weapon_properties.damage_dice` (ex. "1d8"), `null` pour une arme sans
  /// dé de dégâts direct (ex. le filet, contenu peuplé vérifié).
  final String? damageDice;

  /// `weapon_properties.damage_type` (ex. "tranchant"), même règle que
  /// [damageDice].
  final String? damageType;

  /// `weapon_properties.properties` (jsonb, liste de propriétés en français
  /// — ex. "légère", "finesse", "polyvalente(1d8)") déjà normalisée en
  /// `List<String>`, jointe par l'appelant avec ", " pour l'affichage (voir
  /// la spec visuelle de la tâche).
  final List<String> properties;

  /// `weapon_properties.range->>'normal'` (mètres) — `null` pour une arme de
  /// corps à corps sans portée (la plupart des armes de mêlée, contenu
  /// peuplé vérifié).
  final double? rangeNormal;

  /// `weapon_properties.range->>'max'`, même règle que [rangeNormal].
  final double? rangeMax;

  /// `weapon_properties.weapon_category` (`'courante'`/`'guerre'`, `null`
  /// si non classée — armes naturelles de traits raciaux, voir
  /// `docs/dette-technique.md`/migration DeepCore
  /// `20261124091998_items_2014_weapon_category_courante_guerre.sql`).
  /// Toujours `null` pour une arme personnalisée (objet sans ligne
  /// catalogue, voir `CharacterInventoryRowMapper.parseCustomWeaponProperties`
  /// — sa maîtrise se décide via `CharacterInventoryItem.customWeaponCategory`,
  /// un champ distinct). Source de
  /// `WeaponAttackCalculator.isProficient`/`attackBonus` depuis le ticket
  /// Project #7 « Nexus : objets filtrés par édition et armes classées par
  /// donnée » (décision de Matthias du 03/12/2026, volet 2b) : prend le pas
  /// sur `WeaponProficiencyCategoryRules` (nom français) quand renseigné ;
  /// `null` retombe sur le nom (jamais deviné autrement).
  final String? weaponCategory;
}

/// Caractéristiques d'armure/bouclier (`public.armor_properties`) d'un
/// [CharacterInventoryItem] — voir le panneau "Infos", section "CA de
/// base"/"Bonus Dex"/"Force requise"/"Désavantage discrétion", affichée
/// uniquement pour `category` ∈ {'armure', 'bouclier'}.
class CharacterInventoryArmorProperties {
  const CharacterInventoryArmorProperties({
    required this.acBase,
    required this.acDexBonus,
    this.strengthRequirement,
    required this.stealthDisadvantage,
    this.slot,
  });

  /// `armor_properties.slot` ('armure' | 'bouclier') — renseigné pour les
  /// armures et boucliers magiques (catégorie `objet_magique`), `null` pour
  /// les objets ordinaires (emplacement déduit de la catégorie).
  final String? slot;

  /// `armor_properties.ac_base` — pour un bouclier, un bonus (+2) plutôt
  /// qu'une CA de base à proprement parler (voir le commentaire de la
  /// migration de seed côté dépôt web), affiché tel quel sans distinction
  /// particulière (spec de la tâche : "CA de base" pour toute armure/
  /// bouclier).
  final int acBase;

  /// `armor_properties.ac_dex_bonus` ('aucun'/'max_2'/'illimite') — voir
  /// `domain/inventory_armor_dex_bonus_formatter.dart` pour son libellé FR.
  final String acDexBonus;

  /// `armor_properties.strength_requirement`, `null` si aucune force
  /// minimale requise — omis du panneau "Infos" dans ce cas (spec de la
  /// tâche).
  final int? strengthRequirement;

  final bool stealthDisadvantage;
}
