import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'footer_scroll_view.dart';
import 'sheet_footer.dart';

/// Dialogue centré (ticket Project #7 #417) : titre et contenu sur parchemin,
/// pied [SheetFooter]. Aucun dialogue ne recompose ce cadre.
///
/// Ce qui dépasse l'écran défile sous un pied fixe (voir [FooterScrollView]) ;
/// un contenu court garde sa hauteur naturelle.
class SheetDialog extends StatelessWidget {
  const SheetDialog({required this.content, required this.footer, super.key});

  static const _sides = EdgeInsets.symmetric(horizontal: AppSpacing.lg);

  /// Titre puis contenu, espacements compris.
  final List<Widget> content;

  final SheetFooter footer;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.parchmentCard,
      // Le système anime déjà le clavier. Un retard de plus rétrécirait le
      // dialogue après que le champ focalisé a été ramené à l'écran.
      insetAnimationDuration: Duration.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: const BorderSide(
          color: AppColors.woodLight,
          width: AppBorders.card,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        child: FooterScrollView(
          showScrollbar: true,
          content: Padding(
            padding: _sides,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: content,
            ),
          ),
          footer: Padding(padding: _sides, child: footer),
        ),
      ),
    );
  }
}
