import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/stepper_counter.dart';

/// Une ligne de la section "Répartition par classe" de `LevelStepScreen` —
/// `docs/spec-creation-niveau-n.md` section 2.
///
/// Carte `parchment.card`/`wood.light` composant : nom de classe,
/// `StepperCounter` (niveau DANS cette classe), bouton radio "Classe de
/// départ" (choix exclusif entre toutes les lignes), et une icône corbeille
/// optionnelle ([onRemove], absente pour la classe de départ — pas de
/// corbeille sur sa propre ligne, voir la spec).
///
/// [errorMessage], s'il est non nul, s'affiche sous la ligne en
/// `accent.brick` — réservé au message de prérequis de multiclassage non
/// rempli (RAW doc section 8.1) : laissé à `null` par
/// `LevelStepScreen` tant que les scores de caractéristiques finaux ne sont
/// pas encore connus (étape "Caractéristiques" plus tard dans l'assistant,
/// voir le rapport de tâche du ticket Project #7).
class ClassLevelRow extends StatelessWidget {
  const ClassLevelRow({
    required this.className,
    required this.level,
    required this.isPrimary,
    required this.onIncrement,
    required this.onDecrement,
    required this.onSelectAsPrimary,
    this.onRemove,
    this.errorMessage,
    super.key,
  });

  final String className;
  final int level;
  final bool isPrimary;

  /// `null` désactive le "+" — soit le niveau de cette classe ferait
  /// dépasser le niveau total, soit aucune marge n'est disponible (garde-fou
  /// "vivant" de la spec, section 7 : jamais de somme > N possible à
  /// l'écran).
  final VoidCallback? onIncrement;

  /// `null` désactive le "-" — borné à 1 (`StepperCounter`/`StepperButton`
  /// gèrent déjà l'estompage visuel).
  final VoidCallback? onDecrement;

  final VoidCallback onSelectAsPrimary;

  /// `null` masque l'icône corbeille (classe de départ, jamais supprimable
  /// directement — voir la doc de classe).
  final VoidCallback? onRemove;

  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.parchmentCard,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.woodLight, width: AppBorders.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            className,
            style: AppTypography.body(
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          // `Wrap` plutôt qu'un `Row` strict : à grande taille de police
          // (D192), le compteur/le radio/la corbeille passent à la ligne
          // suivante au lieu de déborder, même principe que les bandeaux
          // d'étape de ce module.
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StepperCounter(
                value: level,
                onIncrement: onIncrement,
                onDecrement: onDecrement,
                decrementLabel: 'Diminuer le niveau de $className',
                incrementLabel: 'Augmenter le niveau de $className',
              ),
              _StartingClassRadio(
                selected: isPrimary,
                onTap: onSelectAsPrimary,
                className: className,
              ),
              if (onRemove != null)
                IconButton(
                  onPressed: onRemove,
                  tooltip: 'Retirer $className du personnage',
                  icon: const Icon(
                    Icons.delete_outline,
                    color: AppColors.textMuted,
                  ),
                ),
            ],
          ),
          if (errorMessage != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              errorMessage!,
              style: AppTypography.body(
                fontSize: 12,
                color: AppColors.accentBrick,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Bouton radio "Classe de départ" étiqueté — même rendu visuel que le
/// `_RadioIndicator` privé de `core/widgets/selectable_option_tile.dart`,
/// dupliqué ici (widget privé lui aussi) plutôt que partagé : cette ligne a
/// PLUSIEURS zones interactives distinctes (compteur, radio, corbeille),
/// contrairement à `SelectableOptionTile` (toute la tuile est une seule zone
/// de tap) — voir la doc de classe de [ClassLevelRow].
class _StartingClassRadio extends StatelessWidget {
  const _StartingClassRadio({
    required this.selected,
    required this.onTap,
    required this.className,
  });

  final bool selected;
  final VoidCallback onTap;
  final String className;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? AppColors.goldEnd : Colors.transparent,
                  border: Border.all(
                    color: selected ? AppColors.woodDark : AppColors.woodLight,
                    width: 2,
                  ),
                ),
                child: selected
                    ? const Icon(Icons.check, size: 14, color: Colors.white)
                    : null,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                'Classe de départ',
                semanticsLabel: '$className, classe de départ',
                style: AppTypography.body(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
