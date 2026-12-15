import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/character_detail_class_row.dart';

/// Ligne de pastilles de classe (ticket Project #7 #340, spec visuelle
/// direction-artistique section 2) — visible UNIQUEMENT pour un personnage
/// multiclassé (`detail.classes.length > 1`, voir l'appelant
/// `character_detail_screen.dart`) : pastille principale dorée (nom complet
/// TOUJOURS, même au-delà de 3 classes) puis les classes secondaires à la
/// suite, tronquées à 3 lettres MAJUSCULES seulement si le personnage compte
/// plus de 3 classes (`FicheV2Multi5`) — nom complet sinon
/// (`FicheV2Multi`/`FicheV2Classes`, 3 classes).
///
/// Toute la ligne est UN SEUL geste tappable (≥44dp), même pattern
/// "défilement horizontal + chevron d'affordance" que
/// [ConditionsScrollStrip] (`condition_chips.dart`) — même consolidation
/// mono/multiclasse : [onTap] ouvre `showCharacterClassesSheet`, exactement
/// comme un tap sur la bulle de niveau du composite radial
/// (`CharacterRadialVitalsHub`).
class CharacterClassPillsRow extends StatelessWidget {
  const CharacterClassPillsRow({
    required this.classes,
    required this.onTap,
    super.key,
  });

  /// Toutes les lignes `character_classes` du personnage — l'appelant ne
  /// monte ce widget que si `classes.length > 1` (voir la documentation de
  /// classe), mais ce widget reste défensif (ne plante pas sur une liste
  /// plus courte, affiche simplement ce qu'il y a).
  final List<CharacterDetailClassRow> classes;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final truncate = classes.length > 3;

    return Semantics(
      container: true,
      button: true,
      label: l10n.characterClassesSheetTitle,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (var i = 0; i < classes.length; i++) ...[
                            if (i > 0) const SizedBox(width: AppSpacing.xs),
                            _ClassPill(
                              row: classes[i],
                              truncated: truncate && !classes[i].isPrimary,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  const Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ClassPill extends StatelessWidget {
  const _ClassPill({required this.row, required this.truncated});

  final CharacterDetailClassRow row;
  final bool truncated;

  @override
  Widget build(BuildContext context) {
    final label = truncated
        ? row.className
              .substring(0, row.className.length.clamp(0, 3))
              .toUpperCase()
        : row.className;

    return Container(
      // Horizontal `AppSpacing.md` (contre `sm`, ticket Project #7 #346,
      // point 10) — comparaison directe à la maquette "FicheV2Multi" (variante
      // multiclasse) : les pastilles paraissaient trop petites.
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: row.isPrimary ? AppColors.goldStart : AppColors.parchmentCard,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: row.isPrimary ? AppColors.goldEnd : AppColors.woodLight,
          width: row.isPrimary ? AppBorders.cardEmphasis : AppBorders.card,
        ),
      ),
      child: Text(
        '$label ${row.level}',
        style: AppTypography.body(
          // 14 (contre 12, point 10) — même comparaison maquette.
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AppColors.woodDark,
        ),
      ),
    );
  }
}
