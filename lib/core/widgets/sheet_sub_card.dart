import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Sous-carte posée dans une `SheetCard` (ticket Project #7 #416) :
/// `V3AptAptitudes.dc.html:40` (aptitude à usages, « Bricolage magique »).
///
/// Fond [AppColors.parchmentBg], bordure 1,5 [AppColors.dividerMuted], rayon
/// [AppRadius.subCard], padding 6/8, marge basse 6 sauf si [showBottomGap]
/// est faux (dernière sous-carte). Rangée centrée, écart 9 :
/// [leading] (en général `SheetRowIconTile.subCard`, 28×28), titre
/// [AppTypography.rowTitle] et sous-titre [AppTypography.rowSubtitle] sur
/// une ligne chacun (ellipse), puis [trailing] (jauge, bouton…).
///
/// [onTap] : toute la sous-carte est la zone de tap. Pour un lecteur d'écran,
/// elle est un élément à part, annoncé alors comme bouton ; un bouton placé
/// dans [trailing] reste un élément distinct.
class SheetSubCard extends StatelessWidget {
  const SheetSubCard({
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.showBottomGap = true,
    this.onTap,
    super.key,
  });

  /// Marge sous la sous-carte (`margin-bottom:6px`).
  static const double bottomGap = 6;

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;

  /// Marge basse de [bottomGap] ; `false` pour la dernière sous-carte de la
  /// carte (`margin-bottom:0`, `V3AptAptitudes.dc.html:136`), qui prend alors
  /// `SheetCardPadding.grid`.
  final bool showBottomGap;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final leading = this.leading;
    final trailing = this.trailing;
    final subtitle = this.subtitle;
    final radius = BorderRadius.circular(AppRadius.subCard);

    Widget body = Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.parchmentBg,
        borderRadius: radius,
        border: Border.all(color: AppColors.dividerMuted, width: 1.5),
      ),
      child: Row(
        children: [
          if (leading != null) ...[leading, const SizedBox(width: 9)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.rowTitle,
                ),
                if (subtitle != null && subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.rowSubtitle,
                  ),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 9), trailing],
        ],
      ),
    );

    final handler = onTap;
    if (handler != null) {
      body = Material(
        type: MaterialType.transparency,
        child: InkWell(onTap: handler, borderRadius: radius, child: body),
      );
    }
    return Padding(
      padding: EdgeInsets.only(bottom: showBottomGap ? bottomGap : 0),
      child: Semantics(container: true, button: handler != null, child: body),
    );
  }
}
