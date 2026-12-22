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
    this.id = 0,
    this.prerequisiteText,
    this.activation = 'passive',
    this.reactionTrigger,
    this.range,
    this.usesMax,
    this.usesRemaining,
    this.restType,
  });

  /// `character_feats.feat_id` — `0` par défaut (jamais une vraie valeur
  /// serveur, qui commence à 1) : repli pour les nombreux appels qui ne le
  /// fournissent pas encore (dons sans usage limité affichés en lecture
  /// seule pure, où aucune action n'a jamais besoin de cet identifiant —
  /// voir la doc de classe). Requis en pratique dès qu'[usesMax] est non nul
  /// (l'action "Utiliser", voir
  /// `presentation/widgets/character_feats_card.dart`, en a besoin pour
  /// appeler `CharacterRepository.useFeat`) : c'est au mapper
  /// (`data/character_detail_row_mapper.dart::parseFeats`) de toujours le
  /// fournir.
  final int id;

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

  /// `feats.uses_per_rest->>'amount'`, `null` pour un don sans usage limité
  /// (immense majorité des 42 dons PHB 2014 peuplés — voir ticket Project
  /// #7 #372) — affiché sans compteur plutôt qu'un compteur à "0 / 0". Même
  /// convention que `CharacterClassFeature.usesMax`/[isPassive].
  final int? usesMax;

  /// `character_feat_uses.uses_remaining` pour ce personnage/ce don, `null`
  /// si aucune ligne `character_feat_uses` n'existe encore (don jamais
  /// utilisé depuis le dernier repos qui l'a rechargé, ou jamais utilisé du
  /// tout) — c'est à l'affichage (`ClassFeatureUsageFormatter.formatCounts`,
  /// réutilisé tel quel, voir `presentation/widgets/character_feats_card.dart`)
  /// de retomber sur [usesMax] dans ce cas, pas à ce modèle. Même convention
  /// que `CharacterClassFeature.usesRemaining`.
  final int? usesRemaining;

  /// `feats.uses_per_rest->>'rest_type'` : `'repos_court'` ou
  /// `'repos_long'`. Même convention que `CharacterClassFeature.restType`.
  final String? restType;

  /// Vrai si le don n'a pas d'usage limité (`uses_per_rest` nul côté base)
  /// — même convention que `CharacterClassFeature.isPassive`.
  bool get isPassive => usesMax == null;

  /// Copie avec un autre compteur d'utilisations restantes — surcouche
  /// optimiste de `character_detail_screen.dart::_effectiveDetail` après un
  /// "Utiliser" réussi, même rationale et même précédent que
  /// `CharacterClassFeature.copyWithUsesRemaining` (voir sa documentation
  /// pour la régression silencieuse que cette méthode évite : reconduit tous
  /// les autres champs tels quels plutôt que de les reconstruire à la main
  /// au point d'appel).
  CharacterFeatSummary copyWithUsesRemaining(int usesRemaining) =>
      CharacterFeatSummary(
        id: id,
        name: name,
        description: description,
        prerequisiteText: prerequisiteText,
        activation: activation,
        reactionTrigger: reactionTrigger,
        range: range,
        usesMax: usesMax,
        usesRemaining: usesRemaining,
        restType: restType,
      );
}
