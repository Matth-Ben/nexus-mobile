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
/// [wraps] : variante des fenêtres, dont [trailing] est un compteur (ticket
/// Project #7 #417). Le texte passe à la ligne sans ellipse, [trailing] est à
/// 10, et passe sous le texte, calé à gauche, en grande police
/// ([AppTypography.isStackedText]).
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
    this.wraps = false,
    this.onTap,
    super.key,
  });

  /// Marge sous la sous-carte (`margin-bottom:6px`).
  static const double bottomGap = 6;

  /// Écart entre le texte et [trailing], sur la rangée puis empilés, quand
  /// [wraps].
  static const double _wrapsGap = AppSpacing.sm;
  static const double _stackedGap = 6;

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;

  /// Marge basse de [bottomGap] ; `false` pour la dernière sous-carte de la
  /// carte (`margin-bottom:0`, `V3AptAptitudes.dc.html:136`), qui prend alors
  /// `SheetCardPadding.grid`.
  final bool showBottomGap;

  final bool wraps;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final leading = this.leading;
    final trailing = this.trailing;
    final subtitle = this.subtitle;
    final radius = BorderRadius.circular(AppRadius.subCard);
    final stacked = wraps && AppTypography.isStackedText(context);
    final maxLines = wraps ? null : 1;
    final overflow = wraps ? null : TextOverflow.ellipsis;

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
                  maxLines: maxLines,
                  overflow: overflow,
                  style: AppTypography.rowTitle,
                ),
                if (subtitle != null && subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    maxLines: maxLines,
                    overflow: overflow,
                    style: AppTypography.rowSubtitle,
                  ),
                if (trailing != null && stacked)
                  Padding(
                    padding: const EdgeInsets.only(top: _stackedGap),
                    child: trailing,
                  ),
              ],
            ),
          ),
          if (trailing != null && !stacked) ...[
            SizedBox(width: wraps ? _wrapsGap : 9),
            trailing,
          ],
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
