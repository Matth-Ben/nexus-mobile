/// Un don déjà possédé par le personnage (`character_feats`), résolu pour
/// la fiche personnage — onglet "Aptitudes", carte "DONS"
/// (`presentation/widgets/character_feats_card.dart`), voir
/// [CharacterDetail.feats] (`domain/character_detail.dart`).
///
/// Distinct de `LevelUpFeatOption` (`domain/level_up_feat_option.dart`),
/// réservé aux dons NON déjà possédés proposés à l'étape "Choix à faire" de
/// la montée de niveau (voir sa documentation de classe) : ce type-ci
/// représente l'inverse (un don déjà acquis, simple affichage en lecture
/// seule, sans les champs propres au choix — `increasableAbilities`/
/// `abilityIncreaseMax`). Les deux partagent néanmoins le même panneau
/// "Infos" ([showFeatInfoPanel], `presentation/widgets/feat_info_panel.dart`,
/// généralisé à `name`/`description`/`prerequisiteText` plutôt que typé sur
/// l'un ou l'autre) pour un rendu pixel-identique.
///
/// Volontairement une classe simple (pas `freezed`), même précédent que
/// `CharacterClassChoice`/`CharacterJournalEntry` : donnée en lecture seule
/// construite une fois par le repository.
class CharacterFeatSummary {
  const CharacterFeatSummary({
    required this.name,
    required this.description,
    this.prerequisiteText,
    this.activation = 'passive',
    this.reactionTrigger,
    this.range,
  });

  final String name;

  final String description;

  /// `feats.prerequisites->>'text'`, `null` si aucun prérequis textuel
  /// renseigné en base — même champ que `LevelUpFeatOption.prerequisiteText`,
  /// affiché seulement dans le panneau "Infos" (ligne optionnelle).
  final String? prerequisiteText;

  /// `feats.activation` : `'action'`/`'action_bonus'`/`'reaction'`/
  /// `'passive'` — `'passive'` par défaut (valeur par défaut de la colonne
  /// côté base, et repli sûr pour un ancien cache hors ligne écrit avant
  /// cette colonne). Affiché par le panneau "Infos"
  /// (`presentation/widgets/feat_info_panel.dart`), ticket Project #7 #371 —
  /// un don n'a par ailleurs aucun badge de carte (voir
  /// `presentation/widgets/character_feats_card.dart`, inchangé).
  final String activation;

  /// `feats.reaction_trigger`, pertinent seulement quand [activation] vaut
  /// `'reaction'` — même sémantique que `CharacterSpellEntry.reactionTrigger`.
  final String? reactionTrigger;

  /// `feats.range`, texte libre, `null` = non affiché (jamais de "Non
  /// renseigné"/valeur forcée) — même sémantique que
  /// `CharacterSpellEntry.range`.
  final String? range;
}
