import 'package:flutter/material.dart';

import '../../../../core/widgets/display_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/character_racial_trait.dart';
import '../../domain/racial_spell_badge_resolver.dart';
import 'racial_trait_info_panel.dart';

/// Carte "TRAITS RACIAUX" de l'onglet "Aptitudes" : une ligne par trait
/// racial de [traits] (`CharacterDetail.racialTraits` — race de base
/// d'abord, puis sous-race à la suite, voir sa documentation de classe),
/// dans l'ordre authored en base (PAS de tri alphabétique, contrairement à
/// `character_class_features_card.dart`).
///
/// Même coquille/ligne que `character_class_features_card.dart`
/// (`_FeatureRow`) : nom à gauche, libellé "Passive" à droite en
/// `fontSize:12/w600/textMuted`, chevron, `Material`+`InkWell`+
/// `ConstrainedBox(minHeight: 44)`, tap -> panneau "Infos"
/// ([showRacialTraitInfoPanel]).
///
/// **Décision tranchée, à respecter strictement** (consigne d'origine de ce
/// chantier) : TOUS les traits affichent "Passive", y compris une aptitude
/// active à usages limités comme "Poussée d'adrénaline" (Orc) — AUCUNE
/// variante visuelle, AUCUN compteur, AUCUN bouton d'usage. Le suivi de
/// ressources des traits raciaux (compteur d'usages restants, repos court/
/// long, bouton "Utiliser"...) est explicitement HORS PÉRIMÈTRE de cette
/// carte, à traiter dans un chantier séparé si un jour souhaité — ceci n'est
/// PAS un oubli : ne pas "compléter" silencieusement cette implémentation
/// sans en reparler au chef de projet. Le texte RAW de la limite d'usage
/// reste dans la description du trait, lue au tap ([showRacialTraitInfoPanel]).
///
/// N'affiche rien tant que [traits] est vide — appelant responsable de ne
/// pas monter cette carte dans ce cas (voir `character_skills_tab_body.dart`).
class CharacterRacialTraitsCard extends StatelessWidget {
  const CharacterRacialTraitsCard({
    required this.traits,
    required this.characterLevel,
    this.raceId,
    this.lineageId,
    super.key,
  });

  final List<CharacterRacialTrait> traits;

  /// `CharacterDetail.raceId`/`CharacterDetail.lineageId` — `null` par
  /// défaut (comportement historique inchangé pour tout appelant qui ne les
  /// fournit pas encore) : seuls consommés par
  /// [RacialSpellBadgeResolver.resolve] pour le badge violet "Sort(s) :
  /// {nom}" de l'état 3 de la matrice (ticket Project #7 #371) — repli
  /// silencieux (aucun badge) si `null`, voir la documentation de classe de
  /// `domain/racial_spell_badge_catalog.dart::RacialSpellBadgeCatalog`.
  final int? raceId;
  final int? lineageId;

  /// `CharacterDetail.totalLevel` — niveau total du personnage, utilisé par
  /// [RacialSpellBadgeResolver.resolve] pour n'afficher que les sorts déjà
  /// acquis à ce niveau (correctif ticket #371 : un sort d'un palier
  /// ultérieur ne doit jamais apparaître par anticipation).
  final int characterLevel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.parchmentCard,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.woodLight, width: AppBorders.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DisplayText(
            l10n.characterRacialTraitsCardTitle,
            style: AppTypography.display(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final trait in traits)
            _RacialTraitRow(
              trait: trait,
              raceId: raceId,
              lineageId: lineageId,
              characterLevel: characterLevel,
            ),
        ],
      ),
    );
  }
}

class _RacialTraitRow extends StatelessWidget {
  const _RacialTraitRow({
    required this.trait,
    required this.raceId,
    required this.lineageId,
    required this.characterLevel,
  });

  final CharacterRacialTrait trait;
  final int? raceId;
  final int? lineageId;
  final int characterLevel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spellNames = RacialSpellBadgeResolver.resolve(
      raceId: raceId,
      lineageId: lineageId,
      traitName: trait.name,
      characterLevel: characterLevel,
    );

    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs / 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    trait.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body(fontSize: 14),
                  ),
                ),
                if (spellNames != null && spellNames.isNotEmpty) ...[
                  const SizedBox(width: AppSpacing.xs),
                  Flexible(
                    child: _RacialTraitSpellBadge(
                      label: spellNames.length > 1
                          ? l10n.characterRacialTraitsCardSpellBadgePlural(
                              spellNames.join(', '),
                            )
                          : l10n.characterRacialTraitsCardSpellBadgeSingular(
                              spellNames.single,
                            ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            // Toujours "Passive" — voir la documentation de classe de
            // [CharacterRacialTraitsCard], aucune exception.
            l10n.characterRacialTraitsCardPassiveLabel,
            textAlign: TextAlign.right,
            style: AppTypography.body(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(width: AppSpacing.xs / 2),
          const Icon(Icons.chevron_right, size: 18, color: AppColors.textMuted),
        ],
      ),
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => showRacialTraitInfoPanel(context, trait: trait),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: row,
        ),
      ),
    );
  }
}

/// Badge violet "Sort : {nom}"/"Sorts : {nom1}, {nom2}…" posé sur un trait
/// racial rattaché à un ou plusieurs sorts innés (ticket Project #7 #371,
/// état 3 de la matrice, ex. Tieffelin) — EXACTEMENT les mêmes tokens que
/// `_ConcentrationTag` de `character_ready_spells_card.dart` (fond
/// [AppColors.conditionAccentBackground], bordure [AppColors.accentViolet]
/// 1px, texte [AppColors.accentVioletDark]), dupliqué ici plutôt que
/// partagé (même précédent de duplication que le reste de ce dépôt) — seule
/// différence volontaire : `fontSize: 11` (pas 8-10px comme les badges à
/// une lettre déjà en place), plancher d'accessibilité de
/// `docs/cahier-des-charges/10-design-system.md` §7.
///
/// `maxLines: 1`/`overflow: ellipsis` : garde une hauteur de ligne
/// constante (spec de la tâche, jamais de wrap multi-lignes) — le libellé
/// pluriel [label] contient déjà TOUS les noms joints par l'appelant,
/// l'ellipse visuelle fait le reste si la ligne ne tient pas.
class _RacialTraitSpellBadge extends StatelessWidget {
  const _RacialTraitSpellBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.conditionAccentBackground,
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: AppColors.accentViolet, width: 1),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.body(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: AppColors.accentVioletDark,
        ),
      ),
    );
  }
}
