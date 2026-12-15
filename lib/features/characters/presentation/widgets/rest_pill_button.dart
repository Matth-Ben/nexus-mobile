import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/dashed_border_painter.dart';

/// Bouton "Repos" de l'onglet "Personnage" — composant dédié (ticket Project
/// #7 #346, point 7 : comparaison directe à la maquette "FicheV2Multi",
/// `SecondaryButton(surface: parchment)` n'y correspondait pas) : pilule
/// (`radius.circular(999)`), bordure pointillée (réutilise
/// [DashedBorderPainter], déjà utilisé ailleurs dans ce dépôt — voir
/// `core/widgets/portrait_frame.dart`), icône lune, texte en `font.body`
/// normal (pas majuscule, pas `font.display`, contrairement à
/// [SecondaryButton]).
///
/// Composant délibérément séparé de `SecondaryButton` plutôt qu'une nouvelle
/// variante de [SecondaryButtonSurface] : `SecondaryButton` reste utilisé tel
/// quel par tous ses autres appelants (liste de personnages, bouton
/// "Importer XML", état d'erreur de cet écran...), aucun d'eux ne doit
/// changer d'aspect.
class RestPillButton extends StatelessWidget {
  const RestPillButton({
    required this.label,
    required this.onPressed,
    super.key,
  });

  /// Libellé affiché tel quel (PAS converti en majuscules, contrairement à
  /// `SecondaryButton.label`).
  final String label;

  /// `null` désactive le bouton.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null;
    final color = isEnabled ? AppColors.textSecondary : AppColors.textMuted;

    return Opacity(
      opacity: isEnabled ? 1 : 0.6,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: CustomPaint(
              painter: DashedBorderPainter(
                color: AppColors.woodLight,
                borderRadius: 999,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.bedtime, size: 16, color: color),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      label,
                      style: AppTypography.body(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
