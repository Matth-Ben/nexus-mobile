import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/destructive_button.dart';
import '../../../../core/widgets/secondary_button.dart';
import '../../../../l10n/app_localizations.dart';

/// Confirmation « Marquer {nom} comme mort ? » (ticket Nexus #379, décision
/// 3, spec direction-artistique D) : affichée seulement si le personnage a
/// au moins un objet harmonisé, car la mort rompt toutes ses harmonisations
/// (`CharacterRepository.setDead`), sans restauration à la résurrection.
/// Gabarit de `showRemoveInventoryItemConfirmationDialog`.
///
/// [attunedItemNames] : noms des objets harmonisés ; vide (carte de la liste
/// sans fiche chargée) -> corps sans les noms, à partir de [attunedCount].
/// Retourne `true` si le joueur confirme.
Future<bool?> showCharacterDeathConfirmationDialog(
  BuildContext context, {
  required String characterName,
  required int attunedCount,
  List<String> attunedItemNames = const [],
}) {
  return showDialog<bool>(
    context: context,
    builder: (context) {
      final l10n = AppLocalizations.of(context)!;
      final body = attunedItemNames.isEmpty
          ? l10n.characterDeathConfirmationBodyWithoutNames(attunedCount)
          : l10n.characterDeathConfirmationBody(
              attunedItemNames.length,
              attunedItemNames.join(', '),
            );
      return Dialog(
        backgroundColor: AppColors.parchmentCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: const BorderSide(
            color: AppColors.woodLight,
            width: AppBorders.card,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.characterDeathConfirmationTitle(characterName),
                style: AppTypography.body(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                body,
                style: AppTypography.body(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: SecondaryButton(
                      label: l10n.characterDeleteConfirmationCancelButton,
                      surface: SecondaryButtonSurface.parchment,
                      onPressed: () => Navigator.of(context).pop(false),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: DestructiveButton(
                      label: l10n.characterCardActionSheetMarkDead,
                      onPressed: () => Navigator.of(context).pop(true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}
