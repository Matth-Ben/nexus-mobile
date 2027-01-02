import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sheet_button.dart';
import '../../../../core/widgets/sheet_footer.dart';
import '../../../../core/widgets/sheet_window.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/character_class_feature.dart';
import '../../domain/class_feature_usage_formatter.dart';
import '../../domain/feature_activation.dart';
import 'class_feature_action_sheet.dart';
import 'feature_activation_label.dart';

/// Ouvre le panneau "Infos" d'une aptitude de classe (passive ou à usage
/// limité ; ouvert directement au tap sur la ligne depuis le 2026-09-24,
/// demande utilisateur) : niveau d'obtention, compteur d'utilisation
/// (`ClassFeatureUsageFormatter.format`, littéral), puis description, avec un
/// bouton "Utiliser" en pied qui délègue directement à [onUseFeature] (mêmes
/// états/logique que la sheet d'actions, pour éviter l'aller-retour).
Future<void> showClassFeatureInfoPanel(
  BuildContext context, {
  required CharacterClassFeature feature,
  required UseClassFeatureCallback onUseFeature,
  bool canUse = true,
}) async {
  final shouldUse = await showSheetWindow<bool>(
    context,
    builder: (sheetContext) =>
        _ClassFeatureInfoPanelContent(feature: feature, canUse: canUse),
  );
  if (shouldUse != true) return;

  onUseFeature(feature);
}

class _ClassFeatureInfoPanelContent extends StatelessWidget {
  const _ClassFeatureInfoPanelContent({
    required this.feature,
    required this.canUse,
  });

  final CharacterClassFeature feature;

  /// `false` : bouton "Utiliser" désactivé (écriture en cours côté fiche).
  final bool canUse;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Aptitude passive ou illimitée : pas de compteur ni de bouton "Utiliser".
    final isPassive = feature.isPassive;
    final remaining = isPassive ? 0 : feature.usesRemaining ?? feature.usesMax!;
    final exhausted = remaining <= 0;
    final activation = FeatureActivation.fromRaw(feature.activation);

    return SheetWindow(
      title: feature.name,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.classFeatureInfoPanelObtainedAtLevel(feature.level),
            style: AppTypography.body(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _FeatureInfoRow(
            label: l10n.classFeatureInfoPanelUsesLabel,
            value:
                ClassFeatureUsageFormatter.format(feature) ??
                (feature.isUnlimited
                    ? l10n.classFeatureUnlimitedLabel
                    : l10n.classFeatureInfoPanelPassiveLabel),
          ),
          const SizedBox(height: AppSpacing.xs),
          _FeatureInfoRow(
            label: l10n.classFeatureInfoPanelActivationLabel,
            value: featureActivationLabel(l10n, activation),
          ),
          if (activation == FeatureActivation.reaction &&
              feature.reactionTrigger != null &&
              feature.reactionTrigger!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            _FeatureInfoRow(
              label: l10n.classFeatureInfoPanelReactionTriggerLabel,
              value: feature.reactionTrigger!,
            ),
          ],
          if (feature.range != null && feature.range!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            _FeatureInfoRow(
              label: l10n.classFeatureInfoPanelRangeLabel,
              value: feature.range!,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.classFeatureInfoPanelDescriptionLabel,
            style: AppTypography.cardTitle,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            feature.description.isEmpty
                ? l10n.classFeatureInfoPanelDescriptionUnavailable
                : feature.description,
            style: AppTypography.body(fontSize: 14, height: 1.4),
          ),
        ],
      ),
      footer: isPassive
          ? null
          : SheetFooter(
              right: SheetButton(
                label: l10n.classFeatureInfoPanelUseButton,
                role: SheetButtonRole.primary,
                onPressed: exhausted || !canUse
                    ? null
                    : () => Navigator.of(context).pop(true),
              ),
            ),
    );
  }
}

/// Ligne "libellé/valeur" — même gabarit que
/// `spell_info_panel.dart::_SpellInfoRow`, dupliqué ici plutôt que partagé
/// (usage isolé dans chacun des deux panneaux, même rationale de duplication
/// que le reste de ce dépôt).
class _FeatureInfoRow extends StatelessWidget {
  const _FeatureInfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: AppTypography.body(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: AppTypography.body(
              fontSize: 13,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
