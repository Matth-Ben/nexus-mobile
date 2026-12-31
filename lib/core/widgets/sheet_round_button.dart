import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'sheet_control_surface.dart';
import 'sheet_glyph.dart';

/// Rond d'un contrôle de la Fiche V3 (ticket Project #7 #417) : croix d'une
/// fenêtre (`V3SheetPV.dc.html:299`, 28), boutons + et − d'un montant
/// (`V3SheetPV.dc.html:309`, 40), boutons d'un compteur en capsule (34).
///
/// Fond [AppColors.parchmentCardAlt], bordure 1,5 [AppColors.woodLight], glyphe
/// en [AppColors.textSecondary]. Appuyé : fond [AppColors.parchmentCard],
/// bordure [AppColors.woodMedium].
///
/// Dessin seul : le geste et le libellé lu sont à l'appelant, voir
/// [SheetRoundButton].
class SheetRoundGlyph extends StatelessWidget {
  const SheetRoundGlyph({
    required this.glyph,
    required this.diameter,
    required this.glyphSize,
    this.pressed = false,
    super.key,
  });

  final SheetGlyph glyph;
  final double diameter;
  final double glyphSize;
  final bool pressed;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: diameter,
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: pressed ? AppColors.parchmentCard : AppColors.parchmentCardAlt,
        border: Border.all(
          color: pressed ? AppColors.woodMedium : AppColors.woodLight,
          width: 1.5,
        ),
      ),
      child: Center(
        child: SheetGlyphIcon(
          glyph,
          color: AppColors.textSecondary,
          size: glyphSize,
        ),
      ),
    ),
  );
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
  });

  final SheetGlyph glyph;
  final double diameter;
  final double glyphSize;
  final String semanticLabel;

  /// `null` désactive le bouton, dessiné à
  /// [SheetControlSurface.disabledOpacity].
  final VoidCallback? onPressed;

  /// Côté de la case, [diameter] par défaut.
  final double? boxSize;

  @override
  State<SheetRoundButton> createState() => _SheetRoundButtonState();
}

class _SheetRoundButtonState extends State<SheetRoundButton> {
  bool _pressed = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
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
                child: SheetRoundGlyph(
                  glyph: widget.glyph,
                  diameter: widget.diameter,
                  glyphSize: widget.glyphSize,
                  pressed: enabled && (_pressed || _focused),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
