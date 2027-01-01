import 'package:flutter/widgets.dart';

import '../../../../core/widgets/sheet_glyph.dart';
import 'action_chip_button.dart';

/// Bouton « Repos » de l'onglet « Perso » (`V3Perso.dc.html:120`).
class RestButton extends StatelessWidget {
  const RestButton({required this.label, required this.onPressed, super.key});

  final String label;

  /// `null` : bouton atténué et inactif (repos en cours, vue partagée).
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => ActionChipButton(
    glyph: SheetGlyph.moon,
    label: label,
    onPressed: onPressed,
  );
}
