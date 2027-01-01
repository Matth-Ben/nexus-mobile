import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sheet_control_surface.dart';
import '../../../../core/widgets/sheet_glyph.dart';
import '../../../../core/widgets/tap_target_extender.dart';

/// Puce d'action de l'onglet « Perso » (`V3Perso.dc.html:120-121`, ticket
/// Project #7 #420) : dessin commun à `RestButton` et `HistoryButton`.
///
/// 30 de haut au moins, large comme son contenu ; zone de toucher de 44 sans
/// agrandir le dessin.
class ActionChipButton extends StatelessWidget {
  const ActionChipButton({
    required this.glyph,
    required this.label,
    required this.onPressed,
    super.key,
  });

  /// Hauteur minimale d'un élément de la ligne Repos, Histoire, états, « + ».
  static const double minHeight = 30;
  static const double borderWidth = 1.5;
  static const double _side = 10;
  static const double _glyphSize = 12;
  static const double _gap = 6;

  final SheetGlyph glyph;

  /// Affiché tel quel, sans passage en majuscules.
  final String label;

  /// `null` : bouton atténué et inactif.
  final VoidCallback? onPressed;

  /// Largeur naturelle d'une puce de libellé [label].
  static double widthOf(BuildContext context, String label) =>
      2 * (borderWidth + _side) +
      _glyphSize +
      _gap +
      labelWidthOf(context, label);

  /// Largeur de [label] en [AppTypography.actionChip], à la taille de police
  /// du téléphone.
  static double labelWidthOf(BuildContext context, String label) {
    final painter = TextPainter(
      text: TextSpan(text: label, style: AppTypography.actionChip),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  @override
  Widget build(BuildContext context) {
    return TapTargetExtender(
      enabled: onPressed != null,
      child: Opacity(
        opacity: onPressed == null ? SheetControlSurface.disabledOpacity : 1,
        child: Semantics(
          button: true,
          enabled: onPressed != null,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.tile),
              onTap: onPressed,
              child: Container(
                constraints: const BoxConstraints(minHeight: minHeight),
                // La marge verticale ne compte qu'en grande police.
                padding: const EdgeInsets.symmetric(
                  horizontal: _side,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.parchmentCardAlt,
                  borderRadius: BorderRadius.circular(AppRadius.tile),
                  border: Border.all(
                    color: AppColors.woodLight,
                    width: borderWidth,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: _gap,
                  children: [
                    SheetGlyphIcon(
                      glyph,
                      size: _glyphSize,
                      color: AppColors.textSecondary,
                    ),
                    Flexible(
                      child: Text(label, style: AppTypography.actionChip),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
