import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/tile_surface.dart';
import '../../../../core/widgets/portrait_frame.dart';
import '../../../../core/widgets/selection_radio.dart';

/// Carte de « Choisir ton rôle », la même à la création et à l'arrivée dans un
/// groupe (ticket Project #7 #418) : portrait, nom, [details] et bouton radio.
///
/// Choisie : bord 3 doré (`RejoindreChoixPersonnage.dc.html:43`). La marge
/// absorbe la différence d'épaisseur, le contenu ne bouge pas.
class GroupRoleTile extends StatelessWidget {
  const GroupRoleTile.character({
    required this.title,
    required this.portraitUrl,
    required this.selected,
    required this.onTap,
    this.details,
    super.key,
  }) : _isGameMaster = false;

  /// « MJ — sans personnage ».
  const GroupRoleTile.gameMaster({
    required this.title,
    required this.selected,
    required this.onTap,
    this.details,
    super.key,
  }) : _isGameMaster = true,
       portraitUrl = null;

  final bool _isGameMaster;
  final String title;
  final String? portraitUrl;

  /// Sous le nom.
  final Widget? details;

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderWidth = selected ? AppBorders.cardEmphasis : AppBorders.card;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          padding: EdgeInsets.all(
            AppSpacing.md + AppBorders.card - borderWidth,
          ),
          decoration: BoxDecoration(
            color: TileSurface.of(context),
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: selected ? AppColors.goldEnd : AppColors.woodLight,
              width: borderWidth,
            ),
          ),
          child: Row(
            spacing: AppSpacing.sm,
            children: [
              _isGameMaster
                  ? const PortraitFrame(
                      portraitUrl: null,
                      fallbackIcon: Icons.visibility_outlined,
                      classThemeColor: AppColors.woodMedium,
                      size: _portraitSize,
                    )
                  : PortraitFrame(
                      portraitUrl: portraitUrl,
                      size: _portraitSize,
                    ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: AppTypography.body(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    ?details,
                  ],
                ),
              ),
              SelectionRadio(selected: selected),
            ],
          ),
        ),
      ),
    );
  }

  static const double _portraitSize = 44;
}
