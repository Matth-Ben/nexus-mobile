import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';

/// Pastille de légende sous un dé en vol : fond `parchmentCard` à 90 %,
/// `font.body` 12 w700, plafonnée à ×1,3 — générique (texte libre), utilisée
/// pour « Retenu »/« Écarté » (lancer à avantage/désavantage d'un d20,
/// `die_flight_layer.dart`) et, à terme, pour « Dizaines »/« Unités » (paire
/// de d10 d'un lancer de d100 — voir `d100_tens_labels.dart` ; ce second
/// usage n'est pour l'instant exercé que par des tests, pas câblé sur un
/// écran : ticket "Dé 3D façon Baldur's Gate 3", PR 1/2).
class DieRollLabel extends StatelessWidget {
  const DieRollLabel({
    required this.text,
    required this.emphasized,
    this.textKey,
    super.key,
  });

  /// Texte affiché ("Retenu", "Écarté", "Dizaines", "Unités"...).
  final String text;

  /// `true` : texte en `textPrimary` (résultat retenu/dé actif) ; `false` :
  /// `textSecondary` (résultat écarté).
  final bool emphasized;

  /// Clé posée sur le `Text` interne (pas sur ce widget) — certains
  /// appelants ciblent directement le texte dans leurs tests
  /// (`tester.widget<Text>`).
  final Key? textKey;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.parchmentCard.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
        child: Text(
          text,
          key: textKey,
          textScaler: MediaQuery.textScalerOf(context)
              .clamp(maxScaleFactor: 1.3),
          style: AppTypography.body(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: emphasized ? AppColors.textPrimary : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
