import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../theme/tile_surface.dart';
import 'sheet_glyph.dart';
import 'tap_target_extender.dart';

/// Champ de recherche d'une page de la Fiche V3 (`V3Apt.dc.html:35-37`, ticket
/// Project #7 #416) : 34 de haut (il grandit avec la police système), fond
/// [TileSurface], bordure 2 [AppColors.woodLight], rayon
/// [AppRadius.card], loupe de 14, texte [AppTypography.searchInput].
///
/// Croix à droite, hors planche : efface le texte, puis ferme le champ s'il
/// est vide ([onClose]). Champ permanent, sans [onClose] : la croix n'est là
/// que s'il y a du texte. Sa zone de tap fait 44×44 sous un [TapTargetHost]
/// qui couvre 5 dp au-dessus et au-dessous du champ, 44×30 sinon.
///
/// [controller] et [focusNode] appartiennent à l'appelant ; [onChanged] est
/// aussi appelé quand la croix efface le texte.
class SheetSearchField extends StatelessWidget {
  const SheetSearchField({
    required this.controller,
    required this.focusNode,
    required this.hintText,
    required this.clearTooltip,
    required this.onChanged,
    this.closeTooltip,
    this.onClose,
    super.key,
  }) : assert(
         (onClose == null) == (closeTooltip == null),
         'onClose et closeTooltip vont ensemble',
       );

  /// Hauteur à la taille de police normale (`height:34px`), bordure comprise.
  static const double minHeight = 34;

  /// Marge latérale (`padding:0 10px`), à droite quand il n'y a pas de croix.
  static const double _sideInset = 10;

  /// À droite de la croix, dans sa zone de tap : son centre est à 19 du bord,
  /// comme celui de la loupe à gauche.
  static const double _crossInset = 11;

  final TextEditingController controller;
  final FocusNode focusNode;
  final String hintText;
  final String clearTooltip;
  final ValueChanged<String> onChanged;
  final String? closeTooltip;
  final VoidCallback? onClose;

  void _clearOrClose() {
    if (controller.text.isEmpty) {
      onClose?.call();
      return;
    }
    controller.clear();
    onChanged('');
    focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    const inner = minHeight - 2 * AppBorders.card;
    return GestureDetector(
      // Le texte ne fait que 14 dp de haut : tout le champ donne le focus.
      onTap: focusNode.requestFocus,
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: minHeight),
        padding: const EdgeInsets.only(left: _sideInset),
        decoration: BoxDecoration(
          color: TileSurface.of(context),
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(
            color: AppColors.woodLight,
            width: AppBorders.card,
          ),
        ),
        child: Row(
          children: [
            const SheetGlyphIcon(
              SheetGlyph.search,
              size: 14,
              color: AppColors.woodLight,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                onChanged: onChanged,
                autocorrect: false,
                textInputAction: TextInputAction.search,
                // Au focus, Flutter fait défiler la page jusqu'au curseur et
                // cette marge : avec 20, il s'arrêterait 2 sous le haut de page.
                scrollPadding: const EdgeInsets.fromLTRB(20, 40, 20, 20),
                style: AppTypography.searchInput,
                decoration: InputDecoration(
                  isCollapsed: true,
                  filled: false,
                  constraints: const BoxConstraints(),
                  contentPadding: EdgeInsets.zero,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  hintText: hintText,
                  hintMaxLines: 1,
                  hintStyle: AppTypography.searchInput.copyWith(
                    color: AppColors.placeholder,
                  ),
                ),
              ),
            ),
            ListenableBuilder(
              listenable: controller,
              builder: (context, _) {
                final tooltip = controller.text.isEmpty
                    ? closeTooltip
                    : clearTooltip;
                if (tooltip == null) return const SizedBox(width: _sideInset);
                return TapTargetExtender(
                  child: Semantics(
                    container: true,
                    button: true,
                    child: Tooltip(
                      message: tooltip,
                      child: Material(
                        type: MaterialType.transparency,
                        child: InkWell(
                          onTap: _clearOrClose,
                          borderRadius: BorderRadius.circular(AppRadius.card),
                          child: const SizedBox(
                            width: 44,
                            height: inner,
                            child: Padding(
                              padding: EdgeInsets.only(right: _crossInset),
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: SheetGlyphIcon(
                                  SheetGlyph.close,
                                  size: 12,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
