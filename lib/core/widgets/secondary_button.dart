import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'display_text.dart';
import 'primary_button.dart';

/// Surface sur laquelle repose un [SecondaryButton], qui détermine son
/// habillage (voir `docs/cahier-des-charges/10-design-system.md` section 4,
/// "Bouton secondaire").
enum SecondaryButtonSurface {
  /// Écrans "scène" (fond dégradé bois foncé, voir [AppColors.sceneBackground]) :
  /// fond `wood.medium` uni, bordure 2px `wood.light`, texte `font.display`
  /// en `color.text.on-wood`. Comportement historique du composant, gardé
  /// par défaut pour ne rien changer aux usages existants
  /// (`character_list_screen.dart`, bouton "Importer XML").
  scene,

  /// Écrans "parchemin" (fond clair, voir [AppColors.parchmentBg]) : fond
  /// `parchment.card-alt`, bordure 2px `wood.light`, texte `font.display` en
  /// `color.text.secondary` (maquette `02_étape_1_race.png`, bouton
  /// "RETOUR").
  parchment,
}

/// Bouton secondaire du design système
/// (`docs/cahier-des-charges/10-design-system.md` section 4, "Bouton
/// secondaire"), hauteur minimale 48px (même gabarit que [PrimaryButton]
/// pour s'aligner correctement à côté de lui). Son habillage varie selon
/// [surface] (voir [SecondaryButtonSurface]).
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    required this.label,
    required this.onPressed,
    this.surface = SecondaryButtonSurface.scene,
    this.icon,
    this.borderColor,
    super.key,
  });

  /// Libellé affiché (converti en majuscules à l'affichage).
  final String label;

  /// `null` désactive le bouton.
  final VoidCallback? onPressed;

  /// Fond sur lequel le bouton est posé. Voir [SecondaryButtonSurface].
  final SecondaryButtonSurface surface;

  /// Icône optionnelle affichée avant le libellé (défaut : aucune, pour ne
  /// rien changer aux usages existants).
  final IconData? icon;

  /// Surcharge la bordure `wood.light` par défaut — ex. `AppColors.goldEnd`
  /// pour un bouton secondaire "doré" (recettage direction-artistique du
  /// 13/09/2026, bouton "Ajouter au butin du groupe" de
  /// `group_treasure_tab_body.dart`) sans dupliquer tout le composant pour
  /// cette seule variante de bordure.
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null;
    final backgroundColor = switch (surface) {
      SecondaryButtonSurface.scene => AppColors.woodMedium,
      SecondaryButtonSurface.parchment => AppColors.parchmentCardAlt,
    };
    final textColor = switch (surface) {
      SecondaryButtonSurface.scene => AppColors.textOnWood,
      SecondaryButtonSurface.parchment => AppColors.textSecondary,
    };

    return Opacity(
      opacity: isEnabled ? 1 : 0.6,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: borderColor ?? AppColors.woodLight,
            width: AppBorders.card,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.md),
            onTap: isEnabled ? onPressed : null,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        Icon(icon, size: 16, color: textColor),
                        const SizedBox(width: AppSpacing.xs),
                      ],
                      Flexible(
                        // Palier control (x1,5), 2 lignes, hauteur élastique.
                        child: DisplayText(
                          label.toUpperCase(),
                          tier: DisplayTier.control,
                          maxLines: 2,
                          textAlign: TextAlign.center,
                          style: AppTypography.display(
                            fontSize: PrimaryButton.labelFontSize,
                            color: textColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
