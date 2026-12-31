import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Note dans une fenêtre de la Fiche V3 (ticket Project #7 #417) : précision ou
/// avertissement non bloquant, sous le contrôle concerné.
///
/// Fond [AppColors.savingThrowProficientBackground], bordure 1,5
/// [AppColors.goldEnd], rayon [AppRadius.tile], marges 6/9. L'icône est
/// décorative : en grande police ([AppTypography.isStackedText]), sa place va
/// au texte. Ailleurs que dans une fenêtre, c'est `InfoBanner`.
class SheetNote extends StatelessWidget {
  const SheetNote({required this.icon, required this.message, super.key});

  static const double _iconSize = 14;

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 9),
    decoration: BoxDecoration(
      color: AppColors.savingThrowProficientBackground,
      borderRadius: BorderRadius.circular(AppRadius.tile),
      border: Border.all(color: AppColors.goldEnd, width: 1.5),
    ),
    child: Row(
      spacing: 6,
      children: [
        if (!AppTypography.isStackedText(context))
          Icon(icon, size: _iconSize, color: AppColors.textSecondary),
        Expanded(child: Text(message, style: AppTypography.sheetNote)),
      ],
    ),
  );
}
