import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'display_text.dart';

/// "Bouton destructif" du design système
/// (`docs/cahier-des-charges/10-design-system.md` section 4) : fond
/// `#FDECE0` (= [AppColors.alertBannerBackground]), bordure 2px
/// `accent.brick`, texte `font.body` 700 en `accent.brick` — "Réservé aux
/// actions irréversibles (déconnexion, suppression de personnage)".
///
/// Utilisé pour l'action "Se déconnecter" de l'écran Profil
/// (`features/profile/presentation/profile_screen.dart`).
///
/// Contrairement à [PrimaryButton]/[SecondaryButton], le texte du variant
/// par défaut ([filled] `false`) n'est **pas** en `font.display`/majuscules :
/// le design système précise explicitement `font.body` 700 pour ce
/// composant.
///
/// [filled] introduit le variant "Bouton destructif — fond plein" (recettage
/// direction-artistique du 13/09/2026, écran "Profil — Suppression du
/// compte" : `docs/cahier-des-charges/09-maquettes-captures.md`, action
/// "SUPPRIMER DÉFINITIVEMENT") : fond `accent.brick` plein (au lieu du fond
/// `alertBannerBackground`/bordure du variant par défaut), texte
/// `color.text.on-wood` — la maquette montre ce libellé en majuscules
/// `font.display`, comme [PrimaryButton]/[SecondaryButton], contrairement au
/// variant par défaut ci-dessus ; `false` par défaut, comportement inchangé
/// pour tous les usages existants (aucun n'a besoin de ce fond plein).
///
/// [icon] ajoute une icône avant le libellé (recettage direction-artistique
/// du 13/09/2026, écran "Partage — Gérer le lien", action "Désactiver le
/// partage" avec `Icons.block`) : taille 18, `AppColors.accentBrick`, `null`
/// par défaut (aucun usage existant n'en a besoin).
///
/// [isLoading] remplace le libellé par un indicateur de progression et
/// désactive le bouton — en miroir exact de [PrimaryButton.isLoading],
/// nécessaire pour la suppression groupée de personnages (mode sélection
/// multiple de `character_list_screen.dart`, potentiellement plusieurs
/// appels réseau séquentiels). `false` par défaut : comportement inchangé
/// pour tous les usages existants.
class DestructiveButton extends StatelessWidget {
  const DestructiveButton({
    required this.label,
    required this.onPressed,
    this.filled = false,
    this.icon,
    this.isLoading = false,
    super.key,
  });

  final String label;

  /// `null` désactive le bouton.
  final VoidCallback? onPressed;

  /// `true` : variant "fond plein" (voir la documentation de classe).
  final bool filled;

  /// Icône optionnelle affichée avant le libellé — voir la documentation de
  /// classe.
  final IconData? icon;

  /// Voir la documentation de classe.
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null && !isLoading;

    return Opacity(
      opacity: isEnabled ? 1 : 0.6,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: filled
              ? AppColors.accentBrick
              : AppColors.alertBannerBackground,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: filled
              ? null
              : Border.all(
                  color: AppColors.accentBrick,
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
                child: isLoading
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: filled
                              ? AppColors.textOnWood
                              : AppColors.accentBrick,
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xs,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (icon != null) ...[
                              Icon(
                                icon,
                                size: 18,
                                color: AppColors.accentBrick,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                            ],
                            // `Flexible` : sans lui, `Text` reçoit une
                            // largeur non bornée de la part de `Row` (perd la
                            // contrainte de largeur propagée par `Padding`
                            // quand il en était l'unique enfant direct) et ne
                            // s'enroule/ne rétrécit plus — régression réelle
                            // trouvée sur "Dissoudre le groupe" (libellé
                            // long, `RenderFlex overflowed`).
                            Flexible(
                              child: filled
                                  // Palier control (x1,5), 2 lignes.
                                  ? DisplayText(
                                      label.toUpperCase(),
                                      tier: DisplayTier.control,
                                      maxLines: 2,
                                      textAlign: TextAlign.center,
                                      style: AppTypography.display(
                                        fontSize: 11,
                                        color: AppColors.textOnWood,
                                      ),
                                    )
                                  : Text(
                                      label,
                                      textAlign: TextAlign.center,
                                      style: AppTypography.body(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.accentBrick,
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
