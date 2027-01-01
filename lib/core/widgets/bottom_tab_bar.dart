import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'display_text.dart';
import 'sheet_glyph.dart';
import 'system_bars.dart';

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

  /// Glyphe de l'onglet (16 dp, voir [BottomTabBar]).
  final SheetGlyph icon;

  /// Libellé affiché sous l'icône, déjà résolu (ex. déjà traduit via
  /// `AppLocalizations`) et en majuscules — ce composant générique n'a aucune
  /// dépendance de localisation.
  final String label;
}

/// Barre d'onglets en pied d'écran de la fiche, de la vue partagée et du groupe
/// (`V3Perso.dc.html:268-289`, ticket Project #7 #419).
///
/// Trait de [traitHeight] au-dessus, compris dans la boîte : le bouton de dé et
/// le signal de combat se calent sur lui. Dessous, 51 dp : marges 8/4/10,
/// pastille 36×22 derrière l'icône active, libellé pixel de 6,5
/// ([AppTypography.pixelTab]) à toutes les largeurs. Chaque onglet se touche
/// sur toute sa colonne.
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

  static const double traitHeight = AppBorders.cardEmphasis;

  @override
  Widget build(BuildContext context) {
    return SystemBars.onDark(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.woodMedium,
          border: Border(
            top: BorderSide(color: AppColors.woodDark, width: traitHeight),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, traitHeight, 4, 0),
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
    final ink = AppColors.textOnWood.withValues(alpha: 0.12);

    return Semantics(
      container: true,
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          splashColor: ink,
          highlightColor: ink,
          child: Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 36,
                  height: 22,
                  alignment: Alignment.center,
                  decoration: selected
                      ? const BoxDecoration(
                          color: AppColors.goldEnd,
                          borderRadius: BorderRadius.all(Radius.circular(11)),
                        )
                      : null,
                  child: SheetGlyphIcon(
                    option.icon,
                    size: 16,
                    color: selected
                        ? AppColors.woodDark
                        : AppColors.textOnWoodMuted,
                  ),
                ),
                const SizedBox(height: 4),
                // À x1,5, six lettres (58,5 dp) tiennent encore dans la colonne
                // d'un écran de 320 (62,4 dp).
                DisplayText(
                  option.label,
                  tier: DisplayTier.control,
                  maxLines: 1,
                  style: AppTypography.pixelTab.copyWith(
                    color: selected
                        ? AppColors.textOnWood
                        : AppColors.textOnWoodMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
