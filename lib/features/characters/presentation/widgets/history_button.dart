import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// Bouton "Histoire" de l'onglet "Personnage" (ticket Project #7 #368,
/// chantier "Fiche V3") — ouvre `showCharacterStoryScreen`
/// (`character_story_screen.dart`), à côté du bouton [RestButton] et de la
/// bande d'états de `CharacterRestAndConditionsRow`, qui porte ce bouton.
///
/// Reprend la même carcasse visuelle que `RestButton` (rectangle 74dp,
/// bordure pleine 1.5dp [AppColors.gaugeTrackBorder], fond
/// [AppColors.parchmentCardAlt], icône + texte 11px/700) plutôt que d'en
/// inventer une nouvelle : aucune maquette dédiée n'accompagne ce nouveau
/// bouton (hors périmètre des tickets #366/#367 de ce même chantier, scopés
/// sur l'onglet "Équip."/la matrice d'états des aptitudes) — placement et
/// style choisis par `dev-flutter` pour rester visuellement cohérents avec
/// `RestButton` existant, **à faire valider par `direction-artistique`** si
/// un futur maquettage détaillé de l'onglet "Personnage" V3 s'en écarte.
///
/// Contrairement à [RestButton]/`ConditionsScrollStrip.onTap` de cette même
/// ligne, [onPressed] n'est volontairement PAS nullable : ce bouton reste
/// TOUJOURS actif, y compris en vue partagée/MJ en lecture seule — l'Histoire
/// d'un personnage était déjà consultable en lecture seule avant ce chantier
/// (ancien onglet "Histoire" de `CharacterDetailTab`, voir
/// `shared_character_view_screen.dart`) : ce bouton ne fait que déplacer ce
/// même accès vers un nouveau point d'entrée, jamais le restreindre.
class HistoryButton extends StatelessWidget {
  const HistoryButton({
    required this.label,
    required this.onPressed,
    super.key,
  });

  /// Libellé affiché tel quel (PAS converti en majuscules), même convention
  /// que `RestButton.label`.
  final String label;

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onPressed,
        child: Container(
          // Mêmes valeurs pixel-exactes que `RestButton` (voir sa
          // documentation de classe) : hauteur 30, aucun padding horizontal
          // (largeur fixée par l'appelant via `SizedBox`).
          constraints: const BoxConstraints(minHeight: 30),
          decoration: BoxDecoration(
            color: AppColors.parchmentCardAlt,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.gaugeTrackBorder, width: 1.5),
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.auto_stories_outlined,
                    size: 12,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: AppTypography.body(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
