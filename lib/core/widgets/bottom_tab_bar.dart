import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'display_text.dart';

/// Une option de [BottomTabBar].
class BottomTabBarOption<T> {
  const BottomTabBarOption({
    required this.value,
    required this.icon,
    required this.label,
  });

  /// Valeur portée par cet onglet, retournée par [BottomTabBar.onChanged]
  /// lorsqu'il est sélectionné.
  final T value;

  /// Icône de l'onglet (20px, voir [BottomTabBar]).
  final IconData icon;

  /// Libellé affiché sous l'icône, déjà résolu (ex. déjà traduit via
  /// `AppLocalizations`) — ce composant générique n'a aucune dépendance de
  /// localisation.
  final String label;
}

/// Barre de navigation à icônes en pied d'écran — composant partagé
/// généricisé (décision du 11/12/2026) à partir de l'ancienne
/// `CharacterDetailTabBar` (`features/characters/presentation/widgets/
/// character_detail_tab_bar.dart`, spec visuelle validée par l'agent
/// direction-artistique), lors de sa réutilisation par l'écran "Groupe".
/// Même esprit générique que [SegmentedTabBar] (`segmented_tab_bar.dart`),
/// qui factorise déjà la variante "soulignement" sans icône pour un usage
/// différent (choix ponctuel plutôt que navigation en pied d'écran).
///
/// Toutes les valeurs visuelles de l'ancienne `CharacterDetailTabBar` sont
/// reprises à l'identique, aucune n'est spécifique à la fiche personnage :
/// fond [AppColors.woodMedium], hauteur minimale [height] (62 dp, la barre
/// grandit si besoin — chaque onglet porte cette hauteur, donc zone de tap
/// complète), pastille dorée 34×22 [AppColors.goldEnd] (rayon 11) derrière
/// l'icône sélectionnée, icône 20px ([AppColors.woodDark] sélectionné /
/// [AppColors.textOnWoodMuted] sinon), libellé en police pixel
/// (`font.display`, 11 px) au-dessus de [compactWidth] (348 dp) avec repli en
/// police de corps (`font.body`, 12 px) sous ce seuil dans un [FittedBox]
/// (voir le rationale détaillé de ce seuil dans l'historique de
/// `character_detail_tab_bar.dart`), [SafeArea] (`top: false`), chaque
/// onglet occupant une largeur égale ([Expanded]).
class BottomTabBar<T> extends StatelessWidget {
  const BottomTabBar({
    required this.options,
    required this.value,
    required this.onChanged,
    super.key,
  });

  /// Onglets affichés, dans l'ordre.
  final List<BottomTabBarOption<T>> options;

  /// Valeur de l'onglet actuellement sélectionné. Doit correspondre à
  /// exactement un `option.value` de [options].
  final T value;

  /// Appelé avec la valeur de l'onglet tapé.
  final ValueChanged<T> onChanged;

  static const double height = 62;

  /// Largeur d'écran (dp) sous laquelle les libellés passent en police de
  /// corps (décision du 10/11/2026, reprise à l'identique de l'ancienne
  /// `CharacterDetailTabBar`) : la police pixel (1 em par glyphe) ne tient
  /// plus dans une colonne de moins de 69,6 dp (348 / 5) sans descendre sous
  /// 11 px (règle DA R1 prioritaire sur le 340 dp indicatif de la décision) :
  /// un libellé de 6 lettres mesure 6 x 11 + 6 x 0,5 = 69 dp.
  @visibleForTesting
  static const double compactWidth = 348;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.woodMedium,
      child: SafeArea(
        top: false,
        // Hauteur élastique : `height` est un minimum (porté par chaque
        // onglet, donc zone de tap complète), la barre grandit si besoin.
        child: Row(
          children: [
            for (final option in options)
              Expanded(
                child: _TabButton<T>(
                  option: option,
                  selected: option.value == value,
                  onTap: () => onChanged(option.value),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TabButton<T> extends StatelessWidget {
  const _TabButton({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final BottomTabBarOption<T> option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final iconColor = selected ? AppColors.woodDark : AppColors.textOnWoodMuted;
    final compact =
        MediaQuery.sizeOf(context).width < BottomTabBar.compactWidth;
    final labelColor = selected
        ? AppColors.textOnWood
        : AppColors.textOnWoodMuted;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: BottomTabBar.height),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  if (selected)
                    Container(
                      width: 34,
                      height: 22,
                      decoration: const BoxDecoration(
                        color: AppColors.goldEnd,
                        borderRadius: BorderRadius.all(Radius.circular(11)),
                      ),
                    ),
                  Icon(option.icon, size: 20, color: iconColor),
                ],
              ),
              const SizedBox(height: 2),
              // Largeur >= 348 dp : police pixel, palier title (x1,3) et non
              // control (1/5 de la largeur : un libellé à x1,5 ne peut pas
              // passer à la ligne sans couper un mot). `FittedBox` : à
              // 360 dp "PERSO" à x1,3 (74 dp) dépasse la colonne de 72 dp ;
              // le libellé rétrécit sans passer sous 11 dp jusqu'à 6
              // lettres, dès 348 dp (colonne de 69,6 dp pour un libellé de
              // 69 dp).
              // Largeur < 348 dp : police de corps compacte (jamais de
              // display sous 11 px, règle DA R1), mêmes mots.
              if (compact)
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    option.label,
                    maxLines: 1,
                    style: AppTypography.body(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: labelColor,
                    ),
                  ),
                )
              else
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: DisplayText(
                    option.label,
                    maxLines: 1,
                    style: AppTypography.display(
                      fontSize: 11,
                      color: labelColor,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
