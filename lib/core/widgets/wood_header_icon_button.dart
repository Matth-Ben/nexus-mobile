import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'sheet_glyph.dart';
import 'wood_header_surface.dart';

/// Bouton de `WoodBackHeader` (retour, loupe, « + », ⓘ…) : glyphe de
/// [glyphSize] [AppColors.textOnWood] aligné sur le titre, dans une zone de tap
/// de [width] sur toute la hauteur de l'en-tête (`V3Perso.dc.html:20-29`,
/// tickets Project #7 #416 et #419).
///
/// La hauteur vient de l'en-tête, qui étire ses boutons : le bouton ne
/// l'impose pas.
///
/// [onPressed] `null` : bouton atténué et inactif.
class WoodHeaderIconButton extends StatelessWidget {
  const WoodHeaderIconButton({
    required SheetGlyph this.glyph,
    required this.onPressed,
    this.tooltip,
    this.glyphSize = iconSize,
    this.width = tapWidth,
    this.glyphRight = edgeGlyphRight,
    super.key,
  }) : icon = null;

  /// Même bouton pour une icône sans glyphe de planche.
  const WoodHeaderIconButton.material({
    required IconData this.icon,
    required this.onPressed,
    this.tooltip,
    this.width = tapWidth,
    this.glyphRight = edgeGlyphRight,
    super.key,
  }) : glyph = null,
       glyphSize = iconSize;

  /// Côté d'une icône de droite.
  static const double iconSize = 18;

  /// [width] par défaut.
  static const double tapWidth = 44;

  /// [glyphRight] du dernier bouton : marge droite de la page, le centre du
  /// glyphe est à 16 + 9 = 25 du bord de l'écran.
  static const double edgeGlyphRight = AppSpacing.pageSide;

  /// [glyphRight] des boutons précédents : les glyphes sont à 14 l'un de
  /// l'autre, et la zone du suivant commence 10 à gauche du sien (44 - 16 - 18).
  static const double innerGlyphRight = 4;

  /// Marges verticales de l'en-tête (`padding:50px 16px 11px`, dont 47 de barre
  /// d'état), le trait en plus en bas.
  static const double headerTop = 3;
  static const double headerBottom = 11 + WoodHeaderSurface.traitHeight;

  final SheetGlyph? glyph;
  final IconData? icon;
  final String? tooltip;
  final VoidCallback? onPressed;
  final double glyphSize;

  /// Largeur de la zone de tap.
  final double width;

  /// Écart entre le glyphe et le bord droit de la zone de tap.
  final double glyphRight;

  /// Marges du dessin dans la zone de tap.
  static EdgeInsets paddingFor({double glyphRight = edgeGlyphRight}) =>
      EdgeInsets.only(top: headerTop, bottom: headerBottom, right: glyphRight);

  /// Style d'un bouton Material posé dans l'en-tête (menu ⋮ de la fiche).
  static ButtonStyle styleFor({double glyphRight = edgeGlyphRight}) =>
      IconButton.styleFrom(
        alignment: Alignment.centerRight,
        padding: paddingFor(glyphRight: glyphRight),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        style: styleFor(glyphRight: glyphRight),
        icon: Opacity(
          opacity: onPressed == null ? 0.6 : 1,
          child: switch (glyph) {
            final glyph? => SheetGlyphIcon(
              glyph,
              size: glyphSize,
              color: AppColors.textOnWood,
            ),
            null => Icon(icon, size: glyphSize, color: AppColors.textOnWood),
          },
        ),
      ),
    );
  }
}
