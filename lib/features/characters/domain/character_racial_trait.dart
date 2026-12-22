import 'package:freezed_annotation/freezed_annotation.dart';

part 'character_racial_trait.freezed.dart';

/// Trait racial individuel déjà résolu pour la fiche personnage — onglet
/// "Aptitudes", carte "TRAITS RACIAUX"
/// (`presentation/widgets/character_racial_traits_card.dart`), voir
/// [CharacterDetail.racialTraits] (`domain/character_detail.dart`).
///
/// Source : `races.traits`/`subraces.traits` (jsonb, liste de `{name,
/// description}`, voir `docs/cahier-des-charges/02-modele-donnees.md`) —
/// même forme brute que `RaceTrait`
/// (`character_creation/domain/race_trait.dart`), dupliquée ici plutôt que
/// réutilisée pour ne jamais coupler les deux fonctionnalités entre elles —
/// voir le commentaire de classe de `RaceRowMapper`
/// (`character_creation/data/race_row_mapper.dart`) pour le rationale
/// détaillé de cette duplication systématique dans ce dépôt (même principe
/// que `CharacterSkillRowMapper`/`CharacterInventoryRowMapper`/...).
///
/// [usesMax]/[usesRemaining]/[restType]/[minLevel] (ticket Project #7 #373) :
/// suivi d'usage limité par repos, symétrique à
/// `CharacterClassFeature`/`CharacterFeatSummary`, mais résolu depuis la
/// table de « promotion » minimale `public.race_trait_limited_uses`
/// (`id`/`race_id`/`subrace_id`/`edition`/`trait_name`/`uses_per_rest`/
/// `counter_kind`/`min_level`), PAS depuis `races.traits`/`traits_2024`
/// (qui reste la SEULE source affichée pour [name]/[description], inchangée
/// par ce ticket). Le rattachement entre ce trait JSONB et sa ligne
/// `race_trait_limited_uses` se fait par correspondance de nom exacte
/// (`race_id`/`subrace_id`, `edition`, `trait_name`), résolue par
/// `data/character_detail_row_mapper.dart::CharacterDetailRowMapper
/// .parseRaceTraits` — jamais par [id]/[name] seuls : voir sa documentation
/// pour le détail de cette jointure (une vraie requête BDD, pas un catalogue
/// Dart codé en dur, contrairement à `RacialSpellBadgeResolver`).
///
/// Tous `null`/par défaut pour l'immense majorité des traits raciaux (pas
/// d'usage limité RAW, ex. "Vision dans le noir") — affichés "Passive" par
/// [isPassive], jamais un compteur à "0 / 0".
///
/// [minLevel] (gating RAW purement côté CLIENT, ex. "Révélation céleste" de
/// l'Aasimar, utilisable seulement à partir du niveau 3) : voir
/// [isUsableAtLevel], seul point qui doit en tenir compte — un trait dont le
/// niveau n'est pas encore atteint doit rester affiché EXACTEMENT comme un
/// trait passif (texte "Passive", aucun compteur, aucun bouton "Utiliser"),
/// jamais un compteur à 0 visible ni un bouton désactivé visible.
@freezed
abstract class CharacterRacialTrait with _$CharacterRacialTrait {
  const factory CharacterRacialTrait({
    required String name,
    required String description,
    @Default(0) int id,
    int? usesMax,
    int? usesRemaining,
    String? restType,
    int? minLevel,
  }) = _CharacterRacialTrait;

  const CharacterRacialTrait._();

  /// Vrai si ce trait n'a pas d'usage limité résolu (`uses_per_rest` nul/
  /// absent de `race_trait_limited_uses`, ou aucune ligne de correspondance
  /// trouvée) — même convention que `CharacterClassFeature.isPassive`/
  /// `CharacterFeatSummary.isPassive`. Ne tient PAS compte de [minLevel] :
  /// voir [isUsableAtLevel] pour la décision d'affichage réelle, qui
  /// combine les deux.
  bool get isPassive => usesMax == null;

  /// Vrai si ce trait doit être affiché à usage limité (compteur + bouton
  /// "Utiliser") pour un personnage de niveau total [characterLevel] — faux
  /// si [isPassive], OU si [minLevel] est renseigné et pas encore atteint
  /// (ticket Project #7 #373, ex. "Révélation céleste" avant le niveau 3) :
  /// dans ce dernier cas, le trait reste affiché EXACTEMENT comme un trait
  /// passif, jamais un compteur "plein" visible par anticipation.
  bool isUsableAtLevel(int characterLevel) {
    if (isPassive) return false;
    final requiredLevel = minLevel;
    if (requiredLevel != null && characterLevel < requiredLevel) return false;
    return true;
  }

  /// Copie avec un autre compteur d'utilisations restantes — surcouche
  /// optimiste de `character_detail_screen.dart::_effectiveDetail` après un
  /// "Utiliser" réussi, même rationale EXACTE que
  /// `CharacterClassFeature.copyWithUsesRemaining`/
  /// `CharacterFeatSummary.copyWithUsesRemaining`. Implémenté via le
  /// `copyWith` généré par `freezed` (contrairement à ses deux équivalents,
  /// des classes volontairement simples/non `freezed`) : reconduit lui aussi
  /// tous les autres champs tels quels, sans risque de régression silencieuse
  /// à l'ajout d'un futur champ.
  CharacterRacialTrait copyWithUsesRemaining(int usesRemaining) =>
      copyWith(usesRemaining: usesRemaining);
}
