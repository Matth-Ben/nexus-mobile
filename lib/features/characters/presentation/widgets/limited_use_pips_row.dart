import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// États 4/5 de la matrice d'états d'une aptitude/d'un don/d'un trait à
/// usage limité (ticket Project #7 #371/#372/#373, spec intégrale
/// direction-artistique #366 §3) : pastilles de charges pleines/vides,
/// suivies du badge "Épuisée" (jamais "Utilisée", décision de Matthias)
/// quand [usesRemaining] est épuisé.
///
/// Composant partagé, introduit par le ticket #373 (traits raciaux) pour
/// éviter une 3e copie quasi identique de
/// `character_class_features_card.dart::_UsagePipsTrailing`/
/// `character_feats_card.dart::_UsagePipsTrailing` — ces deux cartes ont été
/// réalignées sur ce widget dans la même PR, voir leur historique Git pour
/// l'ancienne duplication. Seuls [exhaustedLabel] et [semanticLabel] restent
/// propres à l'appelant (libellé localisé par carte, même précédent que le
/// reste de ce dépôt pour les clés `l10n`).
class LimitedUsePipsRow extends StatelessWidget {
  const LimitedUsePipsRow({
    required this.usesMax,
    required this.usesRemaining,
    required this.exhaustedLabel,
    required this.semanticLabel,
    super.key,
  });

  /// `uses_per_rest->>'amount'` (déjà résolu par l'appelant) — nombre total
  /// de pastilles affichées.
  final int usesMax;

  /// Nombre d'utilisations restantes à afficher pleines — déjà clampé entre
  /// `0` et [usesMax] par l'appelant (voir chaque carte appelante).
  final int usesRemaining;

  /// Libellé localisé du badge affiché quand [usesRemaining] est épuisé
  /// (`<Carte>ExhaustedBadge` — une clé par carte, même précédent que le
  /// reste de ce dépôt pour les chaînes `l10n`).
  final String exhaustedLabel;

  /// Lu par un lecteur d'écran à la place des pastilles muettes — même
  /// convention que les 3 cartes appelantes (`ClassFeatureUsageFormatter
  /// .format`/`.formatCounts`, littéral).
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final total = usesMax < 0 ? 0 : usesMax;
    final remaining = usesRemaining.clamp(0, total);
    final exhausted = remaining <= 0;

    return Semantics(
      label: semanticLabel,
      container: true,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < total; i++) ...[
            if (i > 0) const SizedBox(width: 2),
            _UsagePipDot(filled: i < remaining),
          ],
          if (exhausted) ...[
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                exhaustedLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.body(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.accentBrick,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _UsagePipDot extends StatelessWidget {
  const _UsagePipDot({required this.filled});

  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled ? AppColors.goldEnd : Colors.transparent,
        border: filled
            ? null
            : Border.all(color: AppColors.woodLight, width: 1.5),
      ),
    );
  }
}
