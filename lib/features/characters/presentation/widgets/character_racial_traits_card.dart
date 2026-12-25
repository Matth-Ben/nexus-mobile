import 'package:flutter/material.dart';

import '../../../../core/widgets/display_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/character_racial_trait.dart';
import '../../domain/class_feature_usage_formatter.dart';
import '../../domain/racial_spell_badge_catalog.dart';
import '../../domain/racial_spell_badge_resolver.dart';
import 'limited_use_pips_row.dart';
import 'racial_trait_info_panel.dart';

/// Callback d'exécution de l'action "Utiliser" un trait racial à usage
/// limité par repos ([CharacterRacialTrait], ticket Project #7 #373) —
/// délègue toute la logique d'écriture (optimiste + réseau + message) à
/// l'appelant, voir `character_detail_screen.dart::_useRacialTrait`. Même
/// principe EXACT que `UseFeatSummaryCallback`
/// (`character_feats_card.dart`).
typedef UseRacialTraitCallback = void Function(CharacterRacialTrait trait);

/// Carte "TRAITS RACIAUX" de l'onglet "Aptitudes" : une ligne par trait
/// racial de [traits] (`CharacterDetail.racialTraits` — race de base
/// d'abord, puis sous-race à la suite, voir sa documentation de classe),
/// dans l'ordre authored en base (PAS de tri alphabétique, contrairement à
/// `character_class_features_card.dart`).
///
/// Même coquille/ligne que `character_class_features_card.dart`
/// (`_FeatureRow`) : nom à gauche, libellé "Passive" (ou compteur d'usage,
/// voir plus bas) à droite, chevron, `Material`+`InkWell`+
/// `ConstrainedBox(minHeight: 44)`, tap -> panneau "Infos"
/// ([showRacialTraitInfoPanel]).
///
/// **Suivi d'usage limité (ticket Project #7 #373)** : un trait dont
/// [CharacterRacialTrait.isUsableAtLevel] est vrai pour [characterLevel]
/// affiche la même matrice de pastilles/"Épuisée" que les dons/aptitudes de
/// classe ([LimitedUsePipsRow], états 4/5 de la matrice #371) et porte un
/// bouton "Utiliser" dans son panneau "Infos" — immense majorité des
/// traits (sans usage limité RAW, ex. "Vision dans le noir") continuent
/// d'afficher "Passive" EXACTEMENT comme avant ce ticket, de même qu'un
/// trait dont [CharacterRacialTrait.minLevel] n'est pas encore atteint (ex.
/// "Révélation céleste" de l'Aasimar avant le niveau 3) : ces deux cas ne
/// doivent JAMAIS afficher un compteur ni un bouton, voir la documentation
/// de [CharacterRacialTrait.isUsableAtLevel].
///
/// N'affiche rien tant que [traits] est vide — appelant responsable de ne
/// pas monter cette carte dans ce cas (voir `character_skills_tab_body.dart`).
class CharacterRacialTraitsCard extends StatelessWidget {
  const CharacterRacialTraitsCard({
    required this.traits,
    required this.characterLevel,
    this.raceId,
    this.lineageId,
    this.sheetInnateSpells = const [],
    this.onUseTrait,
    this.actionsDisabled = false,
    super.key,
  });

  final List<CharacterRacialTrait> traits;

  /// Sorts innés raciaux présents sur la fiche (ticket Nexus #384, badges
  /// « Legs infernal » 2014 et « Legs fiélon » 2024) — voir
  /// `RacialSpellBadgeRule.sheetSpells` et
  /// [RacialSpellBadgeResolver.sheetInnateSpellRefs]. Vide par défaut.
  final List<RacialSpellBadgeSpellRef> sheetInnateSpells;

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
  /// acquis à ce niveau (correctif ticket #371) ET par
  /// [CharacterRacialTrait.isUsableAtLevel] pour le gating par niveau d'un
  /// trait à usage limité (ticket #373, voir la doc de classe).
  final int characterLevel;

  /// `null` : aucun trait de [traits] n'a jamais d'usage limité pour cet
  /// appel (ex. fiche partagée/vue MJ en lecture seule, qui ne transmet
  /// jamais ce callback) — [showRacialTraitInfoPanel] n'affiche alors jamais
  /// de bouton "Utiliser", comportement identique à avant le ticket #373.
  /// Seul `character_skills_tab_body.dart` (fiche réellement ouverte) le
  /// transmet.
  final UseRacialTraitCallback? onUseTrait;

  /// `true` pendant qu'un repos (court ou long) ou une autre utilisation est
  /// en cours d'application — même principe EXACT que
  /// `CharacterFeatsCard.actionsDisabled`/
  /// `CharacterClassFeaturesCard.actionsDisabled`.
  final bool actionsDisabled;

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
              sheetInnateSpells: sheetInnateSpells,
              characterLevel: characterLevel,
              onUseTrait: onUseTrait,
              enabled: !actionsDisabled,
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
    required this.sheetInnateSpells,
    required this.characterLevel,
    required this.onUseTrait,
    required this.enabled,
  });

  final CharacterRacialTrait trait;
  final int? raceId;
  final int? lineageId;
  final List<RacialSpellBadgeSpellRef> sheetInnateSpells;
  final int characterLevel;
  final UseRacialTraitCallback? onUseTrait;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spellNames = RacialSpellBadgeResolver.resolve(
      raceId: raceId,
      lineageId: lineageId,
      traitName: trait.name,
      characterLevel: characterLevel,
      sheetInnateSpells: sheetInnateSpells,
    );
    final isUsable = trait.isUsableAtLevel(characterLevel);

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
          if (isUsable)
            Flexible(
              child: LimitedUsePipsRow(
                usesMax: trait.usesMax!,
                usesRemaining: trait.usesRemaining ?? trait.usesMax!,
                exhaustedLabel: l10n.characterRacialTraitsCardExhaustedBadge,
                semanticLabel: ClassFeatureUsageFormatter.formatCounts(
                  remaining: (trait.usesRemaining ?? trait.usesMax!).clamp(
                    0,
                    trait.usesMax! < 0 ? 0 : trait.usesMax!,
                  ),
                  usesMax: trait.usesMax!,
                  restType: trait.restType,
                ),
              ),
            )
          else
            Text(
              // "Passive" pour tout trait sans usage limité RAW, OU dont le
              // niveau requis n'est pas encore atteint — voir la
              // documentation de classe de [CharacterRacialTraitsCard].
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
        onTap: () => showRacialTraitInfoPanel(
          context,
          trait: trait,
          isUsable: isUsable,
          canUse: enabled,
          onUseTrait: onUseTrait == null ? null : () => onUseTrait!(trait),
        ),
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
