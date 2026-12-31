import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sheet_search_field.dart';
import '../../../../core/widgets/tap_target_extender.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/spell_list_filter.dart';
import 'spell_filter_labels.dart';

/// Bouton « Filtres » de l'onglet « Sorts », à droite du champ de recherche
/// ouvert (ticket Project #7 #417, décision Q4) : 34×34 comme le champ, icône
/// `tune` de 16 à toutes les tailles de police, zone de tap de 44×44.
///
/// Pastille du nombre de filtres actifs : le compte est aussi porté par le
/// `Semantics`, la pastille seule n'étant pas un moyen suffisant de le
/// transmettre.
class SpellFilterButton extends StatelessWidget {
  const SpellFilterButton({
    required this.count,
    required this.onPressed,
    super.key,
  });

  static const double _size = SheetSearchField.minHeight;

  final int count;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final radius = BorderRadius.circular(AppRadius.card);
    return TapTargetExtender(
      child: Semantics(
        container: true,
        button: true,
        label: count > 0
            ? l10n.spellFilterButtonActiveSemanticLabel(count)
            : l10n.spellFilterButtonLabel,
        excludeSemantics: true,
        onTap: onPressed,
        child: SizedBox.square(
          dimension: _size,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.parchmentCard,
                    borderRadius: radius,
                    border: Border.all(
                      color: AppColors.woodLight,
                      width: AppBorders.card,
                    ),
                  ),
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      key: const Key('spellFilterButton'),
                      borderRadius: radius,
                      onTap: onPressed,
                      child: const Icon(
                        Icons.tune,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
              if (count > 0)
                Positioned(
                  top: -8,
                  right: -8,
                  child: IgnorePointer(child: _CountBadge(count: count)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Couleur du chiffre de la pastille : `parchmentCard` sur `accentTeal`
/// (contraste supérieur à 4,5:1, vérifié par un test).
const Color spellFilterBadgeTextColor = AppColors.parchmentCard;

/// Pastille de compteur : disque `accentTeal`, chiffre en corps 11 px minimum.
class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('spellFilterCountBadge'),
      constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.accentTeal,
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: Text(
          '$count',
          style: AppTypography.body(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: spellFilterBadgeTextColor,
          ),
        ),
      ),
    );
  }
}

/// Puces récapitulatives des filtres actifs, puis « Tout effacer ». À ne
/// monter que si [filter] est actif.
class SpellActiveFiltersRow extends StatelessWidget {
  const SpellActiveFiltersRow({
    required this.filter,
    required this.onChanged,
    super.key,
  });

  static const double _gap = 6;

  final SpellListFilter filter;
  final ValueChanged<SpellListFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final levels = filter.levels.toList()..sort();
    final schools = filter.schools.toList()
      ..sort((a, b) => a.index.compareTo(b.index));
    return Wrap(
      spacing: _gap,
      runSpacing: _gap,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final level in levels)
          _ActiveChip(
            key: ValueKey('spellActiveFilter-level-$level'),
            label: l10n.spellFilterLevelLabel(level),
            onRemove: () => onChanged(
              filter.copyWith(levels: {...filter.levels}..remove(level)),
            ),
          ),
        for (final school in schools)
          _ActiveChip(
            key: ValueKey('spellActiveFilter-school-${school.name}'),
            label: l10n.spellFilterSchoolLabel(school),
            onRemove: () => onChanged(
              filter.copyWith(schools: {...filter.schools}..remove(school)),
            ),
          ),
        if (filter.concentration != SpellConcentrationFilter.all)
          _ActiveChip(
            key: const ValueKey('spellActiveFilter-concentration'),
            label: l10n.spellFilterConcentrationLabel(filter.concentration),
            onRemove: () => onChanged(
              filter.copyWith(concentration: SpellConcentrationFilter.all),
            ),
          ),
        TapTargetExtender(
          child: Semantics(
            container: true,
            button: true,
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                key: const Key('spellFilterClearAll'),
                borderRadius: BorderRadius.circular(AppRadius.sm),
                onTap: () => onChanged(SpellListFilter.none),
                child: Text(
                  l10n.spellFilterClearAll,
                  style: AppTypography.cardMeta,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ActiveChip extends StatelessWidget {
  const _ActiveChip({required this.label, required this.onRemove, super.key});

  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final radius = BorderRadius.circular(AppRadius.md);
    return TapTargetExtender(
      child: Semantics(
        container: true,
        button: true,
        excludeSemantics: true,
        label: l10n.spellFilterRemoveSemanticLabel(label),
        onTap: onRemove,
        child: Material(
          color: AppColors.parchmentCard,
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: onRemove,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(color: AppColors.accentTeal, width: 1.5),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.xs,
                children: [
                  Flexible(child: Text(label, style: AppTypography.nameTag)),
                  const Icon(
                    Icons.close,
                    size: 10,
                    color: AppColors.textSecondary,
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
