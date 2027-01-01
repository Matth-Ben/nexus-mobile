import 'package:flutter/widgets.dart';

import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Libellé d'un champ, ou titre d'un groupe de choix, dans une fenêtre de la
/// Fiche V3 (`V3SheetHistoire.dc.html:101`, ticket Project #7 #418) :
/// [AppTypography.cardTitle], [gap] au-dessous.
///
/// [text] en casse normale : il est affiché en majuscules, mais lu tel quel par
/// un lecteur d'écran, qui pourrait sinon les épeler.
class SheetFieldLabel extends StatelessWidget {
  const SheetFieldLabel(this.text, {this.gap = AppSpacing.xs, super.key});

  final String text;

  /// 0 quand le contrôle est à côté du libellé.
  final double gap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: gap),
    child: Text(
      text.toUpperCase(),
      semanticsLabel: text,
      style: AppTypography.cardTitle,
    ),
  );
}
