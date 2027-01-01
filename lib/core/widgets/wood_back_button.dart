import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'sheet_glyph.dart';

/// Flèche de retour des bandeaux bois qui gardent leur propre disposition
/// (création, « Rejoindre », import XML) et de la scène « Tes aventuriers » :
/// glyphe de [glyphSize] (`CreationRace.dc.html:25`, `Groupes.dc.html:26`,
/// ticket Project #7 #419). `WoodBackHeader` a la sienne, aux mêmes dessin et
/// [buttonKey].
class WoodBackButton extends StatelessWidget {
  const WoodBackButton({required this.onPressed, super.key});

  /// Clé du bouton retour de tous les en-têtes, pour les tests.
  static const Key buttonKey = Key('woodBackButton');

  static const double glyphSize = 20;

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    key: buttonKey,
    onPressed: onPressed,
    icon: const SheetGlyphIcon(
      SheetGlyph.back,
      size: glyphSize,
      color: AppColors.textOnWood,
    ),
  );
}
