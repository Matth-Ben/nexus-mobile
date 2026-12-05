import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// Badge de progression "Classe {index} sur {total} — {className} (niveau
/// {classLevel})" — `docs/spec-creation-niveau-n.md` sections 3/5-6/13 point
/// 2, ticket Project #7 PR 2/6.
///
/// Même apparence que `_QuotaBadge` existant (motif dupliqué par écran dans
/// ce module, voir `docs/spec-creation-niveau-n.md` section 12) : fond
/// `parchment.card-alt`, bordure `wood.light`, `font.body` 12/700
/// `textSecondary` — SEUL ce composant est factorisé dans `widgets/`
/// plutôt que dupliqué, car il est réutilisé par plusieurs écrans NOUVEAUX
/// de ce ticket (boucle "Sous-classe"/"Choix nommé" ET boucle "Sorts"),
/// contrairement à `_QuotaBadge` (un seul badge par écran existant).
///
/// À afficher UNIQUEMENT si [total] > 1 (jamais pour une seule itération —
/// même règle que `SpellLevelTabSelector`, "pas de sélecteur à un seul
/// choix") : l'appelant est responsable de cette condition, ce widget
/// n'applique aucune logique de masquage lui-même.
class ClassProgressBadge extends StatelessWidget {
  const ClassProgressBadge({
    required this.index,
    required this.total,
    required this.className,
    required this.classLevel,
    super.key,
  });

  /// Index 1-based de l'itération courante (pas 0-based).
  final int index;
  final int total;
  final String className;
  final int classLevel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: AppColors.parchmentCardAlt,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.woodLight, width: 1),
      ),
      child: Text(
        'Classe $index sur $total — $className (niveau $classLevel)',
        style: AppTypography.body(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
