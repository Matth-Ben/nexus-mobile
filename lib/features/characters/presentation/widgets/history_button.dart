import 'package:flutter/widgets.dart';

import '../../../../core/widgets/sheet_glyph.dart';
import 'action_chip_button.dart';

/// Bouton « Histoire » de l'onglet « Perso » (`V3Perso.dc.html:121`, ticket
/// Project #7 #368), à côté de `RestButton`. Toujours actif : l'histoire d'un
/// personnage reste consultable en vue partagée.
class HistoryButton extends StatelessWidget {
  const HistoryButton({
    required this.label,
    required this.onPressed,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => ActionChipButton(
    glyph: SheetGlyph.story,
    label: label,
    onPressed: onPressed,
  );
}
