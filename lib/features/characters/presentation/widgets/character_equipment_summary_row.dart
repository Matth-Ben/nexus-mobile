import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/character_detail.dart';
import '../../domain/weight_formatter.dart';

/// Rangée "CA / DISCRÉTION / CHARGE / HARMONISÉS" en tête de l'onglet
/// "Équip." (ticket Project #7 #370, spec DA #366 point 3/4) — même gabarit
/// visuel que `CharacterStatPillsRow` de l'onglet "Personnage" (4 tuiles de
/// largeur égale, `FittedBox` de secours à grande échelle de police), mais
/// un contenu propre à cet onglet, jamais réutilisé tel quel : aucune des 4
/// valeurs n'a de tuile équivalente côté "Personnage" (CA seule y est déjà
/// affichée, mais sans le bonus manuel ajouté séparément ici comme là-bas).
///
/// Purement informatif : aucune des 4 tuiles n'a d'action de tap (contre
/// `CharacterStatPillsRow`, où "CA"/"INITIATIVE"/"INSPIRATION" en ont une) —
/// la seule donnée nouvelle introduite par ce ticket, l'agrégation
/// "DISCRÉTION" (voir [CharacterDetail.hasStealthDisadvantage]), n'a pas
/// d'ajustement manuel comparable au bonus de CA.
class CharacterEquipmentSummaryRow extends StatelessWidget {
  const CharacterEquipmentSummaryRow({required this.detail, super.key});

  final CharacterDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final attunedCount = detail.attunedItemCount;
    final attunementCap = CharacterDetail.attunementCap;

    return Row(
      children: [
        Expanded(
          child: _SummaryTile(
            label: l10n.characterStatPillsArmorClassLabel,
            value: '${detail.armorClass + detail.armorClassBonus}',
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _SummaryTile(
            label: l10n.characterEquipmentSummaryRowStealthLabel,
            value: detail.hasStealthDisadvantage
                ? l10n.characterEquipmentSummaryRowStealthDisadvantageValue
                : l10n.characterEquipmentSummaryRowStealthNormalValue,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _SummaryTile(
            label: l10n.characterEquipmentSummaryRowLoadLabel,
            value: l10n.characterEquipmentSummaryRowLoadValue(
              WeightFormatter.format(detail.inventoryWeight),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _SummaryTile(
            label: l10n.characterEquipmentSummaryRowAttunedLabel,
            value: l10n.characterEquipmentSummaryRowAttunedValue(
              attunedCount,
              attunementCap,
            ),
            // États de la tuile "HARMONISÉS" (ticket #366 point 4, décision
            // actée) : 0/3 -> valeur en `textMuted` (cas le plus fréquent en
            // début de partie, moins mis en avant) ; 3/3 -> bordure de la
            // tuile entière en `accentViolet` (plafond atteint) ; 1-2/3 ->
            // rendu neutre par défaut (aucun des deux cas ci-dessous).
            valueColor: attunedCount == 0 ? AppColors.textMuted : null,
            borderColor: attunedCount >= attunementCap
                ? AppColors.accentViolet
                : null,
          ),
        ),
      ],
    );
  }
}

/// Tuile — même gabarit que `_StatPill` de `character_stat_pills_row.dart`
/// (hauteur min. 46, mêmes tailles de police 8/15 pixel-exactes de la
/// maquette), dupliqué plutôt que réutilisé (pas de paramètre de couleur de
/// bordure exposé par `_StatPill`, et il est privé) — même rationale de
/// duplication que le reste de ce dépôt (voir `RaceRowMapper`).
class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.label,
    required this.value,
    this.valueColor,
    this.borderColor,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 46),
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.sm,
        horizontal: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.parchmentCard,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: borderColor ?? AppColors.woodLight,
          width: AppBorders.card,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              style: AppTypography.body(
                fontSize: 8,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
              ).copyWith(letterSpacing: 0.3),
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              textAlign: TextAlign.center,
              maxLines: 1,
              style: AppTypography.body(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: valueColor ?? AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
