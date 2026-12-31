import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'sheet_glyph.dart';

/// Bouton de l'en-tête bois d'un onglet de la Fiche V3 (loupe, « + ») :
/// glyphe de 18 [AppColors.textOnWood] dans une zone de tap de 44×44
/// (`V3Apt.dc.html:25`, `V3Sac.dc.html:25`, ticket Project #7 #416). À passer
/// dans `WoodBackHeader.trailing` avec `flushTrailing: true` : la zone est alors
/// collée au bord droit de l'écran.
///
/// [onPressed] `null` : bouton atténué et inactif.
class WoodHeaderIconButton extends StatelessWidget {
  const WoodHeaderIconButton({
    required this.glyph,
    required this.tooltip,
    required this.onPressed,
    this.glyphRight = edgeGlyphRight,
    super.key,
  });

  /// [glyphRight] du dernier bouton : marge droite de la page, le centre du
  /// glyphe est à 16 + 9 = 25 du bord de l'écran.
  static const double edgeGlyphRight = AppSpacing.pageSide;

  final SheetGlyph glyph;
  final String tooltip;
  final VoidCallback? onPressed;

  /// Écart entre le glyphe et le bord droit de la zone de tap.
  final double glyphRight;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 44,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: glyphRight),
        icon: Opacity(
          opacity: onPressed == null ? 0.6 : 1,
          child: SheetGlyphIcon(glyph, size: 18, color: AppColors.textOnWood),
        ),
      ),
    );
  }
}
