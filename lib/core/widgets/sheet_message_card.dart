import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'sheet_card.dart';
import 'tap_target_extender.dart';

/// Carte centrée d'un état sans ligne d'une page de la Fiche V3 : liste vide,
/// ou filtre ou recherche sans résultat, avec un lien pour en sortir. Même
/// carte que les lignes, sans en-tête ni police pixel (T10).
class SheetMessageCard extends StatelessWidget {
  const SheetMessageCard({
    required this.message,
    this.icon,
    this.title,
    this.linkKey,
    this.linkLabel,
    this.onTapLink,
    super.key,
  }) : assert(
         (linkLabel == null) == (onTapLink == null),
         'linkLabel et onTapLink vont ensemble',
       );

  final String message;
  final IconData? icon;
  final String? title;
  final Key? linkKey;
  final String? linkLabel;
  final VoidCallback? onTapLink;

  /// Zone de tap du lien, plus haute que 44 : le bas de la carte, 11 sous le
  /// lien, en retranche ce qui dépasse. Au-dessus, il n'y a que du texte.
  static const Size _linkTapSize = Size(44, 54);

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    final linkLabel = this.linkLabel;
    return SheetCard(
      padding: SheetCardPadding.grid,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          if (icon != null) Icon(icon, size: 32, color: AppColors.textMuted),
          if (title != null)
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTypography.rowTitle,
            ),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTypography.rowSubtitle,
          ),
          if (linkLabel != null)
            TapTargetExtender(
              minSize: _linkTapSize,
              child: Semantics(
                container: true,
                button: true,
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    key: linkKey,
                    onTap: onTapLink,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    child: Text(
                      linkLabel,
                      textAlign: TextAlign.center,
                      style: AppTypography.cardMeta.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
