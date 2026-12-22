import 'package:flutter/material.dart';

import '../../../../core/widgets/display_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/character_feat_summary.dart';
import '../../domain/class_feature_usage_formatter.dart';
import 'feat_info_panel.dart';

/// Callback d'exécution de l'action "Utiliser" un don à usage limité par
/// repos ([CharacterFeatSummary], ticket Project #7 #372) — délègue toute la
/// logique d'écriture (optimiste + réseau + message) à l'appelant, voir
/// `character_detail_screen.dart::_useFeat`. Même principe EXACT que
/// `UseClassFeatureCallback` (`class_feature_action_sheet.dart`).
typedef UseFeatSummaryCallback = void Function(CharacterFeatSummary feat);

/// Carte "DONS" de l'onglet "Aptitudes" : une ligne par don déjà possédé
/// par le personnage ([feats] — `CharacterDetail.feats`, déjà triés par
/// niveau d'acquisition croissant côté données, voir
/// `data/character_detail_row_mapper.dart::parseFeats`).
///
/// Ligne allégée par rapport à `character_class_features_card.dart`/
/// `character_racial_traits_card.dart` : pas de libellé central "Passive" —
/// un don n'a pas ce statut (spec de ce chantier) — juste le nom à gauche,
/// un éventuel compteur d'usage (ticket Project #7 #372, voir
/// [_UsagePipsTrailing], même matrice de pastilles que
/// `character_class_features_card.dart::_UsagePipsTrailing`, dupliquée ici
/// plutôt que partagée — même rationale de duplication que le reste de ce
/// dépôt) et un chevron, même enrobage tap (`Material`+`InkWell`+
/// `ConstrainedBox(minHeight: 44)`).
///
/// Tap -> panneau "Infos" ([showFeatInfoPanel]), réutilisé tel quel (pas
/// dupliqué) avec l'étape "Choix à faire" de la montée de niveau — rendu
/// pixel-identique, voir la documentation de classe de
/// `feat_info_panel.dart`. Pour un don à usage limité
/// ([CharacterFeatSummary.isPassive] faux), ce panneau porte aussi le
/// bouton "Utiliser" (même pattern déjà existant et fonctionnel que la
/// carte "APTITUDES DE CLASSE"/son panneau "Infos",
/// `character_class_features_card.dart`/`class_feature_info_panel.dart`,
/// ticket Project #7 #371) ; pour un don passif (immense majorité), rien ne
/// change : pas de bouton d'action, un don passif ne s'active pas.
///
/// N'affiche rien tant que [feats] est vide — appelant responsable de ne pas
/// monter cette carte dans ce cas (voir `character_skills_tab_body.dart`).
class CharacterFeatsCard extends StatelessWidget {
  const CharacterFeatsCard({
    required this.feats,
    this.onUseFeat,
    this.actionsDisabled = false,
    super.key,
  });

  final List<CharacterFeatSummary> feats;

  /// `null` : aucun don de [feats] n'a jamais d'usage limité pour cet appel
  /// (ex. étape "Choix à faire" de la montée de niveau, qui ne construit
  /// jamais de [CharacterFeatSummary] à usage limité) — [showFeatInfoPanel]
  /// n'affiche alors jamais de bouton "Utiliser", comportement historique
  /// inchangé. Seul `character_skills_tab_body.dart` (fiche réellement
  /// ouverte) le transmet.
  final UseFeatSummaryCallback? onUseFeat;

  /// `true` pendant qu'un repos (court ou long) ou une autre utilisation est
  /// en cours d'application — même principe EXACT que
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
            l10n.characterFeatsCardTitle,
            style: AppTypography.display(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final feat in feats)
            _FeatRow(
              feat: feat,
              onUseFeat: onUseFeat,
              enabled: !actionsDisabled,
            ),
        ],
      ),
    );
  }
}

class _FeatRow extends StatelessWidget {
  const _FeatRow({
    required this.feat,
    required this.onUseFeat,
    required this.enabled,
  });

  final CharacterFeatSummary feat;
  final UseFeatSummaryCallback? onUseFeat;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs / 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(feat.name, style: AppTypography.body(fontSize: 14)),
          ),
          if (!feat.isPassive) ...[
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: _UsagePipsTrailing(feat: feat, l10n: l10n),
            ),
          ],
          const SizedBox(width: AppSpacing.xs / 2),
          const Icon(Icons.chevron_right, size: 18, color: AppColors.textMuted),
        ],
      ),
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => showFeatInfoPanel(
          context,
          name: feat.name,
          description: feat.description,
          prerequisiteText: feat.prerequisiteText,
          activation: feat.activation,
          reactionTrigger: feat.reactionTrigger,
          range: feat.range,
          usesMax: feat.usesMax,
          usesRemaining: feat.usesRemaining,
          restType: feat.restType,
          canUse: enabled,
          onUseFeat: onUseFeat == null ? null : () => onUseFeat!(feat),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: row,
        ),
      ),
    );
  }
}

/// Pastilles de charges pleines/vides d'un don à usage limité, suivies du
/// badge [AppLocalizations.characterFeatsCardExhaustedBadge] ("Épuisée",
/// jamais "Utilisée") quand [feat.usesRemaining] est épuisé — même matrice
/// que `character_class_features_card.dart::_UsagePipsTrailing` (états 4/5
/// de SA matrice d'états à 5 cas, ticket Project #7 #371), dupliquée ici
/// plutôt que partagée (même rationale de duplication que le reste de ce
/// dépôt) : un don n'a ni badge "Niv. {N}" ni badge "Sort : {nom}" (états 2/3
/// de cette matrice, réservés aux aptitudes de classe), donc seulement ces
/// 2 états pour un don (passif -> rien, voir [_FeatRow] ; à usage limité ->
/// ce widget).
class _UsagePipsTrailing extends StatelessWidget {
  const _UsagePipsTrailing({required this.feat, required this.l10n});

  final CharacterFeatSummary feat;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final max = feat.usesMax!;
    final total = max < 0 ? 0 : max;
    final remaining = (feat.usesRemaining ?? max).clamp(0, total);
    final exhausted = remaining <= 0;
    final semanticLabel = ClassFeatureUsageFormatter.formatCounts(
      remaining: remaining,
      usesMax: max,
      restType: feat.restType,
    );

    return Semantics(
      label: semanticLabel,
      container: true,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < total; i++) ...[
            if (i > 0) const SizedBox(width: 2),
            _UsagePipDot(filled: i < remaining),
          ],
          if (exhausted) ...[
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                l10n.characterFeatsCardExhaustedBadge,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.body(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.accentBrick,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _UsagePipDot extends StatelessWidget {
  const _UsagePipDot({required this.filled});

  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled ? AppColors.goldEnd : Colors.transparent,
        border: filled
            ? null
            : Border.all(color: AppColors.woodLight, width: 1.5),
      ),
    );
  }
}
