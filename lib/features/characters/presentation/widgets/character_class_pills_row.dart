import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sheet_glyph.dart';
import '../../../../core/widgets/tap_target_extender.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/character_detail_class_row.dart';

/// Pastilles de classes de l'onglet « Perso », pour un personnage multiclassé
/// (`FicheV2Multi.dc.html:38-53` à trois classes, `FicheV2Multi5.dc.html:38-61`
/// à cinq, tickets Project #7 #340 et #420) : la principale en doré, puis les
/// secondaires, chacune avec son niveau dans un rond.
///
/// Au-delà de trois classes, les secondaires sont abrégées à trois lettres ;
/// la principale garde toujours son nom entier. La rangée défile si elle ne
/// tient pas.
///
/// Toute la rangée est un seul bouton, de 24 de haut pour 44 de zone de
/// toucher : il faut un `TapTargetHost` autour.
class CharacterClassPillsRow extends StatelessWidget {
  const CharacterClassPillsRow({
    required this.classes,
    required this.onTap,
    super.key,
  });

  /// Toutes les classes du personnage.
  final List<CharacterDetailClassRow> classes;

  /// Ouvre « Classes & niveaux », comme le médaillon de niveau.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final compact = classes.length > 3;
    final gap = compact ? 4.0 : 5.0;

    return TapTargetExtender(
      child: Semantics(
        container: true,
        button: true,
        label: l10n.characterClassesSheetTitle,
        excludeSemantics: true,
        onTap: onTap,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: Row(
              spacing: gap,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      spacing: gap,
                      children: [
                        for (final row in classes)
                          _ClassPill(
                            row: row,
                            gap: gap,
                            abbreviated: compact && !row.isPrimary,
                          ),
                      ],
                    ),
                  ),
                ),
                const SheetGlyphIcon(
                  SheetGlyph.chevron,
                  size: 12,
                  color: AppColors.textMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ClassPill extends StatelessWidget {
  const _ClassPill({
    required this.row,
    required this.gap,
    required this.abbreviated,
  });

  static const double _height = 24;
  static const double _levelSize = 16;

  final CharacterDetailClassRow row;

  /// Écart entre le nom et le niveau.
  final double gap;
  final bool abbreviated;

  @override
  Widget build(BuildContext context) {
    final name = row.className;
    final isPrimary = row.isPrimary;
    // Le rond grandit avec le chiffre, la rangée défile.
    final levelSize = MediaQuery.textScalerOf(context).scale(_levelSize);

    return Container(
      constraints: const BoxConstraints(minHeight: _height),
      padding: EdgeInsets.only(left: abbreviated ? 7 : 9, right: 4),
      decoration: BoxDecoration(
        color: AppColors.parchmentCard,
        gradient: isPrimary ? AppColors.primaryButtonGradient : null,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.woodLight, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: gap,
        children: [
          Text(
            abbreviated
                ? name.substring(0, name.length.clamp(0, 3)).toUpperCase()
                : name,
            style: isPrimary
                ? AppTypography.classPillName
                : AppTypography.classPillNameSecondary,
          ),
          Container(
            width: levelSize,
            height: levelSize,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isPrimary
                  ? AppColors.woodDark
                  : AppColors.parchmentCardAlt,
            ),
            child: Text(
              '${row.level}',
              style: AppTypography.classPillLevel.copyWith(
                color: isPrimary
                    ? AppColors.textOnWood
                    : AppColors.abilityModifierPillText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
