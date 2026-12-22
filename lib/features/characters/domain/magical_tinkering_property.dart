/// Une ligne active de `public.character_magical_tinkering_properties`
/// (table DeepCore ajoutée par la PR DeepCore #90, ticket Project #7 #374,
/// "Fiche V3") — trace qu'un objet d'inventaire du personnage porte
/// actuellement une propriété "Bricolage magique" (aptitude Artificier)
/// investie dessus. Voir `data/magical_tinkering_row_mapper.dart` pour la
/// résolution depuis les lignes brutes, et
/// `domain/magical_tinkering_cap.dart` pour le plafond dynamique de
/// concurrence (jamais stocké ici).
///
/// Volontairement sans la propriété CHOISIE par le joueur (lumière/
/// détection de la magie/message/réparation...) : hors périmètre RAW
/// confirmé pour ce ticket — ni le MJ ni le joueur n'a besoin de savoir
/// LAQUELLE est active, seulement combien le sont (`counter_kind =
/// 'plafond_concurrence'`, pas de suivi détaillé). La ligne ne porte donc
/// que l'identifiant de l'objet et son ancienneté.
///
/// Volontairement une classe simple (pas `freezed`), même précédent que
/// `CharacterClassFeature`/`CharacterInventoryItem` : donnée en lecture
/// seule affichée telle quelle.
class MagicalTinkeringProperty {
  const MagicalTinkeringProperty({
    required this.inventoryItemId,
    required this.createdAt,
  });

  /// `character_magical_tinkering_properties.inventory_item_id` — référence
  /// `character_inventory.id` (uuid).
  final String inventoryItemId;

  /// `character_magical_tinkering_properties.created_at` — ancienneté de
  /// l'investissement ACTUEL : réinvestir un objet déjà actif met à jour
  /// cette date (upsert `on conflict (character_id, inventory_item_id) do
  /// update set created_at = now()`), ce n'est donc jamais la date de la
  /// toute première activation mais bien celle du dernier (ré)investissement.
  /// La ligne au [createdAt] le plus petit est celle qui s'éteint
  /// automatiquement dès qu'un nouvel objet est investi au-delà du plafond
  /// — voir [MagicalTinkeringState.oldestInventoryItemId].
  final DateTime createdAt;
}

/// Les propriétés "Bricolage magique" actuellement actives d'un personnage,
/// avec le plafond courant déjà résolu — construit par l'appelant (carte
/// "Aptitudes de classe",
/// `presentation/widgets/character_class_features_card.dart`) depuis
/// [MagicalTinkeringRowMapper]-like parsing ET
/// `MagicalTinkeringCap.capFor(intelligenceScore)`, jamais l'un sans
/// l'autre.
class MagicalTinkeringState {
  const MagicalTinkeringState({
    required this.activeProperties,
    required this.cap,
  });

  /// Triées de la plus ANCIENNE à la plus récente ([DateTime.compareTo]
  /// croissant sur [MagicalTinkeringProperty.createdAt]) — voir
  /// [oldestInventoryItemId]. Voir
  /// `data/magical_tinkering_row_mapper.dart::MagicalTinkeringRowMapper.parse`
  /// pour la garantie de ce tri.
  final List<MagicalTinkeringProperty> activeProperties;

  /// Plafond courant (`MagicalTinkeringCap.capFor`, minimum 1) — jamais une
  /// valeur figée, voir la documentation de classe de
  /// `domain/magical_tinkering_cap.dart`.
  final int cap;

  /// Nombre d'objets actuellement actifs — affiché "X" du compteur "X/Y" du
  /// bouton "Utiliser" de la carte "Aptitudes de classe".
  int get activeCount => activeProperties.length;

  /// `true` si [activeCount] a déjà atteint [cap] : investir un nouvel
  /// objet dans ce cas éteint automatiquement [oldestInventoryItemId] en
  /// même temps (sauf si l'objet visé EST déjà actif, voir [isActiveFor] —
  /// un réinvestissement ne doit jamais compter comme un nouvel objet).
  bool get isAtCap => activeCount >= cap;

  /// `character_inventory.id` de l'effet actif le plus ANCIEN
  /// (`activeProperties.first`, déjà trié), celui qui s'éteint
  /// automatiquement au-delà du plafond — `null` si [activeProperties] est
  /// vide (aucune propriété active, rien à éteindre).
  String? get oldestInventoryItemId =>
      activeProperties.isEmpty ? null : activeProperties.first.inventoryItemId;

  /// `true` si l'objet [inventoryItemId] porte déjà une propriété active —
  /// réinvestir dedans doit mettre à jour sa date (upsert) plutôt que
  /// compter comme un nouvel objet pour [isAtCap]/[oldestInventoryItemId].
  bool isActiveFor(String inventoryItemId) => activeProperties.any(
    (property) => property.inventoryItemId == inventoryItemId,
  );
}
