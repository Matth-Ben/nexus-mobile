import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'sheet_control_surface.dart';
import 'sheet_glyph.dart';

/// Rond d'un contrôle de la Fiche V3 (ticket Project #7 #417) : croix d'une
/// fenêtre (`V3SheetPV.dc.html:299`, 28), boutons + et − d'un montant
/// (`V3SheetPV.dc.html:309`, 40), boutons d'un compteur en capsule (34),
/// pastille d'une ligne de menu (`V3SheetPortrait.dc.html:304`, 34).
///
/// Fond [AppColors.parchmentCardAlt], bordure 1,5 [AppColors.woodLight],
/// [glyph] ou, faute de dessin sur les planches, [icon] Material, en [color].
/// Appuyé : fond [AppColors.parchmentCard], bordure [AppColors.woodMedium].
///
/// [SheetRoundGlyph.gold] : action principale d'une ligne
/// (`V3Perso.dc.html:230`, lancer un sort, 26, ticket Project #7 #420), fond
/// [AppColors.primaryButtonGradient], dessin [AppColors.woodDark]. Appuyé : fond
/// [AppColors.goldEnd] uni.
///
/// Dessin seul : le geste et le libellé lu sont à l'appelant, voir
/// [SheetRoundButton].
class SheetRoundGlyph extends StatelessWidget {
  const SheetRoundGlyph({
    required this.diameter,
    required this.glyphSize,
    this.glyph,
    this.icon,
    this.color = AppColors.textSecondary,
    this.pressed = false,
    super.key,
  }) : assert(
         (glyph == null) != (icon == null),
         'glyph ou icon, jamais les deux',
       ),
       isGold = false;

  const SheetRoundGlyph.gold({
    required SheetGlyph this.glyph,
    required this.diameter,
    required this.glyphSize,
    this.pressed = false,
    super.key,
  }) : icon = null,
       color = AppColors.woodDark,
       isGold = true;

  final SheetGlyph? glyph;
  final IconData? icon;
  final double diameter;
  final double glyphSize;
  final Color color;
  final bool pressed;
  final bool isGold;

  Color? get _background => switch ((isGold, pressed)) {
    (true, true) => AppColors.goldEnd,
    (true, false) => null,
    (false, true) => AppColors.parchmentCard,
    (false, false) => AppColors.parchmentCardAlt,
  };

  @override
  Widget build(BuildContext context) {
    final glyph = this.glyph;
    return SizedBox.square(
      dimension: diameter,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: _background,
          gradient: isGold && !pressed ? AppColors.primaryButtonGradient : null,
          border: Border.all(
            color: pressed ? AppColors.woodMedium : AppColors.woodLight,
            width: 1.5,
          ),
        ),
        child: Center(
          child: glyph == null
              ? Icon(icon, color: color, size: glyphSize)
              : SheetGlyphIcon(glyph, color: color, size: glyphSize),
        ),
      ),
    );
  }
}

/// [SheetRoundGlyph] touchable : un bouton à part pour un lecteur d'écran.
///
/// Toute la case de [boxSize] répond, le rond est centré dedans. Pour garder
/// la place du seul dessin, laisser [boxSize] nul et envelopper le bouton d'un
/// `TapTargetExtender`.
class SheetRoundButton extends StatefulWidget {
  const SheetRoundButton({
    required this.glyph,
    required this.diameter,
    required this.glyphSize,
    required this.semanticLabel,
    required this.onPressed,
    this.boxSize,
    super.key,
  }) : isGold = false;

  /// Bouton [SheetRoundGlyph.gold].
  const SheetRoundButton.gold({
    required this.glyph,
    required this.diameter,
    required this.glyphSize,
    required this.semanticLabel,
    required this.onPressed,
    super.key,
  }) : boxSize = null,
       isGold = true;

  final SheetGlyph glyph;
  final double diameter;
  final double glyphSize;
  final String semanticLabel;

  /// `null` désactive le bouton, dessiné à
  /// [SheetControlSurface.disabledOpacity].
  final VoidCallback? onPressed;

  /// Côté de la case, [diameter] par défaut.
  final double? boxSize;

  final bool isGold;

  @override
  State<SheetRoundButton> createState() => _SheetRoundButtonState();
}

class _SheetRoundButtonState extends State<SheetRoundButton> {
  bool _pressed = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final pressed = enabled && (_pressed || _focused);
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      child: Opacity(
        opacity: enabled ? 1 : SheetControlSurface.disabledOpacity,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: widget.onPressed,
            onHighlightChanged: (value) => setState(() => _pressed = value),
            onFocusChange: (value) => setState(() => _focused = value),
            child: SizedBox.square(
              dimension: widget.boxSize ?? widget.diameter,
              child: Center(
                child: widget.isGold
                    ? SheetRoundGlyph.gold(
                        glyph: widget.glyph,
                        diameter: widget.diameter,
                        glyphSize: widget.glyphSize,
                        pressed: pressed,
                      )
                    : SheetRoundGlyph(
                        glyph: widget.glyph,
                        diameter: widget.diameter,
                        glyphSize: widget.glyphSize,
                        pressed: pressed,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
