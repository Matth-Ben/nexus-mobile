import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Tuile d'information d'une fenêtre de la Fiche V3 (ticket Project #7 #417,
/// `V3SheetRepos.dc.html:308`) : un libellé et sa valeur (« PV APRÈS REPOS »,
/// « 38 / 38 »), lus d'un bloc par un lecteur d'écran.
///
/// Fond [AppColors.parchmentBg], bordure 1,5 [AppColors.dividerMuted], rayon
/// [AppRadius.tile], marges 6/9. Rien n'est coupé : un texte trop long passe à
/// la ligne. À placer dans une [SheetInfoTileGrid].
class SheetInfoTile extends StatelessWidget {
  const SheetInfoTile({required this.label, required this.value, super.key});

  /// Libellé en casse normale, affiché en majuscules.
  final String label;

  final String value;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 9),
      decoration: BoxDecoration(
        color: AppColors.parchmentBg,
        borderRadius: BorderRadius.circular(AppRadius.tile),
        border: Border.all(color: AppColors.dividerMuted, width: 1.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 1,
        children: [
          Text(
            label.toUpperCase(),
            semanticsLabel: label,
            style: AppTypography.infoTileLabel,
          ),
          Text(value, style: AppTypography.infoTileValue),
        ],
      ),
    ),
  );
}

/// Grille de [SheetInfoTile] (`V3SheetRepos.dc.html:308`,
/// `grid-template-columns:repeat(2, minmax(0,1fr)); gap:8px`) : deux colonnes
/// égales, une seule en grande police ([AppTypography.isStackedText]). Une
/// dernière tuile seule prend toute la largeur.
class SheetInfoTileGrid extends StatelessWidget {
  const SheetInfoTileGrid({required this.tiles, super.key});

  static const double gap = 8;

  final List<SheetInfoTile> tiles;

  @override
  Widget build(BuildContext context) {
    final columns = AppTypography.isStackedText(context) ? 1 : 2;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: gap,
      children: [
        for (var i = 0; i < tiles.length; i += columns)
          if (columns == 2 && i + 1 < tiles.length)
            // Même hauteur sur une rangée, quand un texte passe à la ligne.
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: gap,
                children: [
                  Expanded(child: tiles[i]),
                  Expanded(child: tiles[i + 1]),
                ],
              ),
            )
          else
            tiles[i],
      ],
    );
  }
}
