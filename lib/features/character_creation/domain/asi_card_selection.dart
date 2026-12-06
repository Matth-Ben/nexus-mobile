/// Sous-mode choisi sur une carte de l'écran "Dons & augmentations" — ticket
/// Project #7 PR 3/6, `docs/spec-creation-niveau-n.md` section 4. Même
/// répertoire conceptuel que `_AsiMethod` (privé) de
/// `features/characters/presentation/level_up_screen.dart`, mais public ici
/// : plusieurs cartes coexistent sur UN SEUL écran (contrairement à la
/// montée de niveau, qui ne traite qu'une étape ASI à la fois), chacune
/// stockant son propre choix dans `CharacterCreationDraft.asiCardSelections`
/// — voir [AsiCardSelection].
enum AsiCardMethod {
  /// Répartition du budget de 2 points entre les 6 caractéristiques.
  allocate,

  /// Don choisi en alternative.
  feat,
}

/// Choix fait sur UNE carte de l'écran "Dons & augmentations" — clé de
/// `CharacterCreationDraft.asiCardSelections`, voir
/// `domain/direct_creation_asi_step_planner.dart::AsiCardItem.cardKey`.
///
/// Volontairement une classe simple (pas `freezed`) : même précédent que
/// `features/characters/domain/level_up_feat_option.dart` — donnée de
/// formulaire reconstruite entièrement à chaque changement (jamais de
/// `copyWith` partiel nécessaire, voir
/// `presentation/asi_step_screen.dart`), pas besoin du mécanisme `freezed`
/// pour ce seul type. Le stockage dans
/// `CharacterCreationDraft.asiCardSelections` (type `freezed`) n'exige pas
/// que ses valeurs le soient elles-mêmes.
class AsiCardSelection {
  const AsiCardSelection({
    this.method = AsiCardMethod.allocate,
    this.abilityAllocations = const <String, int>{},
    this.featId,
    this.featAbility,
  });

  /// Segment actif du `SegmentedToggle` de cette carte.
  final AsiCardMethod method;

  /// [method] == [AsiCardMethod.allocate] uniquement : clés
  /// 'str'/'dex'/'con'/'int'/'wis'/'cha' -> points alloués (budget total 2,
  /// jamais d'entrée à 0) — même convention que
  /// `LevelUpChoiceSelection.abilityAllocations`.
  final Map<String, int> abilityAllocations;

  /// [method] == [AsiCardMethod.feat] uniquement : `feats.id` choisi (`Object`,
  /// même convention que `LevelUpFeatOption.id`). `null` tant qu'aucun don
  /// n'est encore choisi.
  final Object? featId;

  /// [method] == [AsiCardMethod.feat] uniquement, demi-don
  /// (`feats.ability_increase`) : caractéristique ('str'...) qui gagne le
  /// +1 — déjà résolue (choix unique auto-appliqué, ou choix explicite du
  /// joueur parmi plusieurs) au moment où elle est écrite ici, voir
  /// `domain/asi_card_selection_rules.dart::AsiCardSelectionRules
  /// .resolvedFeatAbility`. `null` pour un don sans augmentation de
  /// caractéristique, ou tant qu'un choix explicite reste en attente.
  final String? featAbility;
}
