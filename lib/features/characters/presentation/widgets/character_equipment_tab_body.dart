import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/display_text.dart';
import '../../../../l10n/app_localizations.dart';

/// Contenu PROVISOIRE de l'onglet "Équip." (ticket Project #7 #368, chantier
/// "Fiche V3") — remplace l'ancien onglet "Histoire" dans l'ordre des 5
/// onglets de `CharacterDetailTab` (voir sa documentation de classe).
///
/// Le contenu réel (poupée d'équipement radiale centrée sur le portrait,
/// compteur "Harmonisés X/3"...) est spécifié par le ticket Project #7 #366
/// ("spec DA complète de l'onglet Équip.") et implémenté par un ticket
/// séparé ("Nouvel onglet Équip.", epic #365) — ce widget n'existe que pour
/// que la barre de 5 onglets soit pleinement fonctionnelle (5 slots qui
/// naviguent tous quelque part, aucun crash) à la fin du ticket #368,
/// conformément à son périmètre ("écran provisoire minimal").
///
/// Même carcasse visuelle que `_EmptyStoryState`
/// (`character_story_tab_body.dart`) : icône + titre `font.display` +
/// sous-titre `font.body`, centrés — aucun bouton d'action, rien à faire
/// depuis cet état provisoire.
class CharacterEquipmentTabBody extends StatelessWidget {
  const CharacterEquipmentTabBody({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.checkroom_outlined,
              size: 48,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: AppSpacing.md),
            DisplayText(
              l10n.characterEquipmentTabBodyPlaceholderTitle,
              textAlign: TextAlign.center,
              style: AppTypography.display(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.characterEquipmentTabBodyPlaceholderSubtitle,
              textAlign: TextAlign.center,
              style: AppTypography.body(color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
