import 'package:flutter/material.dart';

import '../../../../core/widgets/display_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_brand_badge.dart';

/// En-tête commun à tout le flux "Montée de niveau"
/// (`presentation/level_up_screen.dart`) : icône bouclier, eyebrow, niveau
/// (optionnel) et sous-titre d'étape (optionnel) — voir la spec visuelle
/// direction-artistique, section 0 "Architecture commune du flux scène".
///
/// Toujours visible, jamais interactif, centré — posé directement sur le
/// fond "scène" (`SceneScaffold`), jamais sur une carte parchemin.
class LevelUpHeader extends StatelessWidget {
  const LevelUpHeader({
    required this.eyebrow,
    this.levelLabel,
    this.stepLabel,
    super.key,
  });

  /// "MONTÉE DE NIVEAU" dans tout le flux, y compris l'annonce et l'écran
  /// de blocage — l'annonce ayant toujours déjà montré ce niveau juste
  /// avant, aucun eyebrow distinct n'est plus nécessaire pour le blocage
  /// (spec visuelle direction-artistique, "Montée de niveau (style
  /// scène)").
  final String eyebrow;

  /// "NIVEAU {n}" — le niveau visé par [eyebrow], y compris sur l'écran de
  /// blocage (`NIVEAU $_targetLevel`, pas le dernier niveau validé).
  final String? levelLabel;

  /// "Étape X sur 3 · {nom de l'étape}", affiché uniquement aux étapes 1 et
  /// 2 du flux (jamais au récapitulatif ni sur l'écran de blocage).
  final String? stepLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: Column(
        children: [
          const AppBrandBadge(size: 64),
          const SizedBox(height: AppSpacing.sm),
          DisplayText(
            eyebrow,
            textAlign: TextAlign.center,
            style: AppTypography.display(
              fontSize: 11,
              color: AppColors.textOnWoodMuted,
              letterSpacing: 1.5,
            ),
          ),
          if (levelLabel != null) ...[
            const SizedBox(height: AppSpacing.xs),
            DisplayText(
              levelLabel!,
              textAlign: TextAlign.center,
              // `color.text.on-wood`, PAS `goldEnd` : correctif de contraste
              // obligatoire (ratio ~3,7:1 < 4,5:1 AA sur `wood.deep-bg-end`,
              // voir la spec visuelle direction-artistique section 0).
              style: AppTypography.display(
                fontSize: 15,
                color: AppColors.textOnWood,
              ),
            ),
          ],
          if (stepLabel != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              stepLabel!,
              textAlign: TextAlign.center,
              style: AppTypography.body(
                fontSize: 13,
                color: AppColors.textOnWoodMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
