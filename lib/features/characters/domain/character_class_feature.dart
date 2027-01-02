import 'dart:math' as math;

/// Une aptitude de classe atteinte par le niveau actuel du personnage
/// (onglet "Compétences", carte "APTITUDES DE CLASSE" —
/// `presentation/widgets/character_class_features_card.dart`) — voir
/// `data/class_feature_row_mapper.dart` pour la résolution depuis
/// `class_features`/`character_feature_uses`.
///
/// Inclut aussi bien les aptitudes de classe de base
/// (`class_features.class_id`) que les aptitudes de sous-classe
/// (`class_features.subclass_id`) de la sous-classe effectivement choisie
/// par le personnage pour chacune de ses classes
/// (`character_classes.subclass_id`, écrit par la montée de niveau,
/// `LevelUpChoiceKind.subclass`) — les deux apparaissent ensemble sur la
/// même carte, triées (voir `data/character_repository.dart
/// ::_mapCharacterDetailPayload`, tri alphabétique français, pas par
/// niveau d'acquisition). Une classe sans sous-classe encore choisie
/// n'ajoute simplement rien pour elle, sans erreur.
///
/// **Historique** : cette portée excluait initialement toute aptitude de
/// sous-classe (bug architectural trouvé par l'agent `regles-dnd` en
/// investiguant le Guerrier Maître de guerre, périmètre élargi à toutes les
/// sous-classes) — la précondition d'origine ("l'assistant de création ne
/// permet pas encore de choisir de sous-classe") n'était déjà plus vraie
/// depuis l'ajout du choix de sous-classe à la montée de niveau ; voir
/// `data/class_feature_row_mapper.dart::ClassFeatureRowMapper.filterAttained`
/// pour le détail du correctif.
///
/// Volontairement une classe simple (pas `freezed`), même précédent que
/// `CharacterDetailClassRow` : donnée en lecture seule affichée telle
/// quelle.
class CharacterClassFeature {
  const CharacterClassFeature({
    required this.id,
    required this.name,
    required this.level,
    this.usesMax,
    this.usesRemaining,
    this.restType,
    this.description = '',
    this.innateSpellName,
    this.activation = 'passive',
    this.reactionTrigger,
    this.range,
    this.counterKind,
    this.choiceType,
    this.isUnlimited = false,
    this.lowerTiers = const [],
  });

  final int id;
  final String name;

  /// Niveau de classe auquel l'aptitude est obtenue.
  final int level;

  /// `class_features.uses_per_rest->>'amount'`, corrigé selon le niveau de
  /// classe (`domain/class_feature_use_rules.dart`), `null` pour une aptitude
  /// passive (sans usage limité) — affichée "Passive" plutôt qu'un compteur,
  /// voir [isPassive] — ou illimitée ([isUnlimited]).
  final int? usesMax;

  /// `character_feature_uses.uses_remaining` pour ce personnage/cette
  /// aptitude, `null` si aucune ligne `character_feature_uses` n'existe
  /// encore (l'assistant de création n'en insère jamais — portée
  /// strictement en lecture seule à cette itération, aucun décompte d'usage :
  /// voir la documentation de classe de
  /// `presentation/widgets/character_skills_tab_body.dart`). C'est à
  /// l'affichage (`class_feature_usage_formatter.dart`) de retomber sur
  /// [usesMax] dans ce cas (aucune utilisation encore consommée), pas à ce
  /// modèle.
  final int? usesRemaining;

  /// `class_features.uses_per_rest->>'rest_type'` : 'repos_court' ou
  /// 'repos_long'.
  final String? restType;

  /// `class_features.description`, chaîne vide si non renseignée — panneau
  /// "Infos" (`presentation/widgets/class_feature_info_panel.dart`).
  final String description;

  /// Vrai si l'aptitude n'a pas d'usage limité (`uses_per_rest` nul côté
  /// base) — affichée "Passive" plutôt qu'un compteur. Vrai aussi pour une
  /// aptitude illimitée : tester [isUnlimited] avant.
  bool get isPassive => usesMax == null;

  /// Utilisable sans limite : Rage et Forme sauvage au niveau 20 (2014). Ni
  /// compteur ni bouton "Utiliser", mention « Illimité » à la place.
  final bool isUnlimited;

  /// Paliers inférieurs du même pouvoir, masqués par celui-ci (ex. « Conduit
  /// divin » du niveau 2 une fois le niveau 6 atteint) — voir
  /// `ClassFeatureUseRules.collapseTiers`.
  final List<({int id, int? usesMax})> lowerTiers;

  /// Vrai si [featureId] est cette aptitude ou l'un de ses paliers masqués.
  bool covers(int featureId) =>
      id == featureId || lowerTiers.any((tier) => tier.id == featureId);

  /// Nom traduit du sort inné lié à cette aptitude
  /// (`class_features.innate_spell_id` -> `spells.name`, résolu via
  /// `translations`, voir `data/class_feature_row_mapper.dart`), `null` si
  /// l'aptitude n'en porte aucun (immense majorité des cas) — badge violet
  /// "Sort : {nom}" de la matrice d'états de la carte "APTITUDES DE CLASSE"
  /// (ticket Project #7 #371, ex. "Mille formes" -> "Déguisement du
  /// basilic"). Contrairement au badge des traits raciaux
  /// (`domain/racial_spell_badge_resolver.dart`), jamais pluriel ici : la
  /// colonne porte une seule FK, pas plusieurs lignes `racial_innate_spells`.
  final String? innateSpellName;

  /// `class_features.activation` : `'action'`/`'action_bonus'`/
  /// `'reaction'`/`'passive'` — `'passive'` par défaut (valeur par défaut
  /// de la colonne côté base, et repli sûr pour un ancien cache hors ligne
  /// écrit avant cette colonne). Affiché par le panneau "Infos"
  /// (`presentation/widgets/class_feature_info_panel.dart`), jamais sur la
  /// carte elle-même (qui porte déjà les badges de la matrice d'états).
  final String activation;

  /// `class_features.reaction_trigger`, pertinent seulement quand
  /// [activation] vaut `'reaction'` — même sémantique que
  /// `CharacterSpellEntry.reactionTrigger`, `null` pour toute aptitude sans
  /// déclencheur documenté (y compris une aptitude qui n'est pas une
  /// réaction).
  final String? reactionTrigger;

  /// `class_features.range`, texte libre, `null` = non affiché (jamais de
  /// "Non renseigné"/valeur forcée) — même sémantique que
  /// `CharacterSpellEntry.range`.
  final String? range;

  /// `class_features.counter_kind` — `'repos'` (valeur par défaut, immense
  /// majorité des aptitudes à usage limité, recharge gérée par
  /// [usesMax]/[usesRemaining]/[restType] ci-dessus) ou
  /// `'plafond_concurrence'` (ticket Project #7 #374, "Bricolage magique" de
  /// l'Artificier, `class_features.id = 1294` — jamais câblé en dur ici,
  /// repéré SEULEMENT par cette colonne, même principe que
  /// `SuperiorityDiceProgression.choiceType`) : un plafond de concurrence
  /// pur, jamais rechargé par repos, dérivé dynamiquement côté client (voir
  /// [isConcurrencyCap]/`domain/magical_tinkering_cap.dart`) — [usesMax]
  /// reste `null` pour ce genre d'aptitude (`uses_per_rest` lui-même `NULL`
  /// en base), donc [isPassive] reste vrai techniquement : c'est à
  /// l'appelant (`presentation/widgets/character_class_features_card.dart`)
  /// de tester [isConcurrencyCap] AVANT [isPassive] pour lui appliquer son
  /// affichage/action dédiés plutôt que "Passive". `null` pour un ancien
  /// cache hors-ligne écrit avant l'ajout de cette colonne, jamais de crash
  /// (retombe sur le comportement [isPassive] historique).
  final String? counterKind;

  /// `true` si cette aptitude est un plafond de concurrence pur (RAW
  /// confirmée par `regles-dnd`, ticket #374) plutôt qu'une aptitude à
  /// usage limité rechargée par repos ou une aptitude réellement passive.
  bool get isConcurrencyCap => counterKind == 'plafond_concurrence';

  /// `class_features.choice_type` — texte libre identifiant le type de choix
  /// nommé que cette aptitude propose (`'infusion'`, `'manoeuvre'`,
  /// `'metamagie'`...), `null` pour une aptitude sans choix nommé (l'immense
  /// majorité). `null` aussi pour un ancien cache hors-ligne écrit avant
  /// l'ajout de cette colonne au mapping (jamais de crash, voir
  /// [isInfusionManagement]).
  final String? choiceType;

  /// `true` pour "Infusion d'objets" (Artificier, ticket Project #7 #375,
  /// lève D93) — repérée par [choiceType] SEUL, jamais un `id` câblé en dur
  /// (même principe que [isConcurrencyCap]/`counterKind`). Pilote
  /// l'affichage du bouton "Gérer" à la place du chevron générique sur cette
  /// ligne précise, et l'ouverture de `showInfusionManagementSheet` au tap
  /// (voir `presentation/widgets/character_class_features_card.dart`).
  bool get isInfusionManagement => choiceType == 'infusion';

  /// Copie avec un autre compteur d'utilisations restantes — surcouche
  /// optimiste de `character_detail_screen.dart::_effectiveDetail` après un
  /// "Utiliser" réussi. Reconduit tous les autres champs tels quels (même
  /// rationale que `CharacterSpellEntry.copyWithInnateUsesSpent` : éviter
  /// qu'une reconstruction manuelle au point d'appel n'efface silencieusement
  /// un champ ajouté après coup, ex. [innateSpellName]/[activation]).
  CharacterClassFeature copyWithUsesRemaining(int usesRemaining) =>
      CharacterClassFeature(
        id: id,
        name: name,
        level: level,
        usesMax: usesMax,
        usesRemaining: usesRemaining,
        restType: restType,
        description: description,
        innateSpellName: innateSpellName,
        activation: activation,
        reactionTrigger: reactionTrigger,
        range: range,
        counterKind: counterKind,
        choiceType: choiceType,
        isUnlimited: isUnlimited,
        lowerTiers: lowerTiers,
      );

  /// Copie après une écriture de [remaining] utilisations restantes sur la
  /// ligne [featureId] : celle-ci ([copyWithUsesRemaining]), ou un palier
  /// masqué. Ce que le joueur a dépensé sur un palier masqué reste dépensé :
  /// `restant = min(restant, maximum − dépense du palier)`.
  ///
  /// Un minimum et non une soustraction : une utilisation écrit sur cette ligne
  /// un restant où la dépense du palier est déjà comptée.
  CharacterClassFeature copyWithTierUses(int featureId, int remaining) {
    if (featureId == id) return copyWithUsesRemaining(remaining);
    final max = usesMax;
    if (max == null) return this;
    for (final tier in lowerTiers) {
      if (tier.id != featureId) continue;
      final tierMax = tier.usesMax;
      if (tierMax == null) return this;
      final spent = tierMax - clampRemaining(remaining, tierMax);
      if (spent == 0) return this;
      return copyWithUsesRemaining(
        clampRemaining(math.min(usesRemaining ?? max, max - spent), max),
      );
    }
    return this;
  }

  /// Restant affiché : jamais plus que [usesMax] (le nombre stocké peut dater
  /// d'un autre total), jamais négatif.
  static int clampRemaining(int remaining, int usesMax) =>
      remaining.clamp(0, math.max(0, usesMax));

  /// Copie affichée à la place de tous les paliers d'un pouvoir.
  /// [activatedAs] : palier dont viennent activation, déclencheur et portée.
  CharacterClassFeature copyAsPower({
    required String name,
    required int level,
    required CharacterClassFeature activatedAs,
    required List<({int id, int? usesMax})> lowerTiers,
  }) => CharacterClassFeature(
    id: id,
    name: name,
    level: level,
    usesMax: usesMax,
    usesRemaining: usesRemaining,
    restType: restType,
    description: description,
    innateSpellName: innateSpellName,
    activation: activatedAs.activation,
    reactionTrigger: activatedAs.reactionTrigger,
    range: activatedAs.range,
    counterKind: counterKind,
    choiceType: choiceType,
    isUnlimited: isUnlimited,
    lowerTiers: lowerTiers,
  );
}
