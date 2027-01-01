import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'sheet_control_surface.dart';
import 'sheet_glyph.dart';
import 'tap_target_extender.dart';

/// Lien d'action dans une carte de la Fiche V3 : glyphe 12 puis libellé
/// [AppTypography.cardMeta], tous deux [AppColors.textSecondary] (« Prendre en
/// main », `V3Perso.dc.html:180`, ticket Project #7 #416).
///
/// Sans marge visible ; zone de tap de 44×44 ([TapTargetExtender], [overlap]
/// compris). [onTap] nul : atténué et inactif. Un bouton à part pour un lecteur
/// d'écran.
class SheetGlyphLink extends StatelessWidget {
  const SheetGlyphLink({
    required this.glyph,
    required this.label,
    required this.onTap,
    this.overlap = 0,
    super.key,
  });

  final SheetGlyph glyph;
  final String label;
  final VoidCallback? onTap;

  /// Voir [TapTargetExtender.overlap].
  final double overlap;

  @override
  Widget build(BuildContext context) => TapTargetExtender(
    enabled: onTap != null,
    overlap: overlap,
    child: Semantics(
      container: true,
      button: true,
      enabled: onTap != null,
      child: Opacity(
        opacity: onTap == null ? SheetControlSurface.disabledOpacity : 1,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                SheetGlyphIcon(glyph, size: 12, color: AppColors.textSecondary),
                Flexible(
                  child: Text(
                    label,
                    style: AppTypography.cardMeta.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
