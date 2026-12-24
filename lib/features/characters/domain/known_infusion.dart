import '../../../core/utils/french_text_normalizer.dart';

/// Une infusion CONNUE (Artificier, `character_class_options` dont la ligne
/// `class_features` associée porte `choice_type = 'infusion'`), avec son
/// éventuelle assignation à un objet d'inventaire précis
/// (`public.character_infused_items`, ticket Project #7 #375 — lève D93 du
/// registre de dette technique, `docs/dette-technique.md`).
///
/// Distincte de [infusions_known_progression.dart]'s simple `List<String>`
/// (noms connus, `fetchKnownInfusionNames`) : cette classe porte en plus
/// [characterClassOptionId] (nécessaire pour appeler
/// `CharacterRepository.setCharacterInfusedItem`, qui attend l'identifiant
/// de la ligne `character_class_options` du personnage — PAS
/// `class_options.id` du catalogue) et [assignedInventoryItemId] (l'objet
/// porteur actuel, `null` si l'infusion n'est posée sur aucun objet).
///
/// Volontairement une classe simple (pas `freezed`), même précédent que
/// [MagicalTinkeringProperty]/[CharacterClassFeature] : donnée en lecture
/// seule affichée telle quelle.
class KnownInfusion {
  const KnownInfusion({
    required this.characterClassOptionId,
    required this.name,
    this.classOptionId,
    this.assignedInventoryItemId,
    this.requiresAttunement = false,
    this.replicaRequiresAttunement = false,
  });

  /// `character_infused_items.replica_requires_attunement` (migration DeepCore
  /// `20261224090000`, ticket Nexus #379) : pour « Réplique d'objet
  /// magique », le joueur indique à la pose si l'objet répliqué requiert
  /// l'harmonisation. Toujours `false` pour les autres infusions, ou si la
  /// colonne n'existe pas encore côté DeepCore.
  final bool replicaRequiresAttunement;

  /// `true` pour l'infusion « Réplique d'objet magique » (Replicate Magic
  /// Item). Reconnue par son nom ([name], `chosen_value`, FR du catalogue ou
  /// EN) : aucune autre donnée côté app ne la distingue (DeepCore la reconnaît
  /// par la traduction EN de `class_options`, voir `set_character_infused_item`).
  bool get isReplica =>
      _replicaNames.contains(FrenchTextNormalizer.normalize(name));

  static const Set<String> _replicaNames = {
    "replique d'objet magique",
    'replicate magic item',
  };

  /// Harmonisation requise par cette infusion : donnée du catalogue
  /// ([requiresAttunement]) ou choix du joueur pour une réplique
  /// ([replicaRequiresAttunement]).
  bool get effectiveRequiresAttunement =>
      requiresAttunement || (isReplica && replicaRequiresAttunement);

  /// `class_options.requires_attunement` (migration DeepCore
  /// `20261223100000`, ticket Nexus #379, D349) : l'objet qui porte cette
  /// infusion requiert l'harmonisation. Lu par [classOptionId] ; `false` si
  /// cet ancrage est absent (infusion apprise avant PR DeepCore #92), si la
  /// colonne n'existe pas encore côté DeepCore, ou pour « Réplique d'objet
  /// magique » (dépend de l'objet répliqué). Jamais déduit du nom.
  final bool requiresAttunement;

  /// `character_class_options.id` (uuid) — identifie LE CHOIX précis de ce
  /// personnage (pas le catalogue `class_options.id`), à passer tel quel en
  /// `p_character_class_option_id` à la RPC `set_character_infused_item`.
  final String characterClassOptionId;

  /// `character_class_options.chosen_value` — nom de l'infusion, texte
  /// libre, source de vérité d'affichage (même convention que partout
  /// ailleurs dans ce dépôt pour ce `choice_type`, y compris pour les lignes
  /// dotées de [classOptionId]).
  final String name;

  /// `character_class_options.class_option_id` — ancrage stable vers
  /// `class_options.id` (catalogue), `null` si l'infusion a été apprise
  /// avant l'introduction de cette colonne (PR DeepCore #92) ou si la
  /// correspondance de nom n'a pas pu être résolue à l'écriture (chosen_value
  /// reste affiché normalement malgré tout — voir `character_repository.dart
  /// ::applyLevelUp`). Jamais lu par cette classe elle-même, conservé pour un
  /// futur usage (ex. description détaillée du catalogue).
  final int? classOptionId;

  /// `character_inventory.id` (uuid) de l'objet qui porte actuellement
  /// cette infusion (`character_infused_items.inventory_id`), `null` si
  /// l'infusion n'est posée sur aucun objet.
  final String? assignedInventoryItemId;

  /// `true` si [assignedInventoryItemId] est non nul.
  bool get isAssigned => assignedInventoryItemId != null;
}

/// Les infusions connues d'un personnage, avec le plafond RAW d'objets
/// infusés simultanément déjà résolu (`InfusedItemsCap.capFor`, niveau
/// d'Artificier courant) — même principe que [MagicalTinkeringState], vue
/// consommée par la sheet "Gérer mes infusions"
/// (`presentation/widgets/infusion_management_sheet.dart`).
class InfusedItemsState {
  const InfusedItemsState({required this.knownInfusions, required this.cap});

  /// Toutes les infusions connues, assignées ou non — voir [KnownInfusion].
  final List<KnownInfusion> knownInfusions;

  /// Plafond RAW d'objets infusés simultanément (`InfusedItemsCap.capFor`),
  /// jamais une valeur stockée — voir la documentation de classe
  /// d'`InfusedItemsCap`.
  final int cap;

  /// Nombre d'infusions actuellement assignées à un objet — affiché "X" du
  /// compteur "X/Y objets infusés" en tête de la sheet.
  int get activeCount =>
      knownInfusions.where((infusion) => infusion.isAssigned).length;

  /// `true` si [activeCount] a déjà atteint [cap] : assigner une infusion
  /// pas encore posée est alors refusée par la RPC
  /// (`infused_items_limit_reached`). Décision explicite de Matthias
  /// (22/12/2026, ticket Project #7 #375) — **aucune désactivation
  /// visuelle côté sheet** : toutes les lignes (assignées ou non) restent
  /// toujours tappables, seul ce refus serveur bloque réellement une
  /// action (voir `presentation/widgets/infusion_management_sheet.dart`,
  /// `_InfusionRow.enabled` ne lit jamais ce getter). Conservé malgré tout
  /// comme donnée exposée (affichage du plafond "X/Y objets infusés" en
  /// tête de la sheet), au cas où une future évolution UI voudrait s'en
  /// servir.
  bool get isAtCap => activeCount >= cap;
}
