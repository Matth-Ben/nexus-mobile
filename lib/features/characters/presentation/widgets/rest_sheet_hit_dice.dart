import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sheet_card.dart';
import '../../../../core/widgets/sheet_glyph.dart';
import '../../../../core/widgets/sheet_note.dart';
import '../../../../core/widgets/sheet_segmented_control.dart';
import '../../../../core/widgets/sheet_sub_card.dart';
import '../../../../core/widgets/stepper_counter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/hit_dice_pool.dart';
import '../../domain/hit_dice_recovery_calculator.dart';
import '../../domain/hit_die_method.dart';

/// Écart entre deux sous-cartes de classe.
const double _poolGap = 8;

/// Écart entre une sous-carte, ou un en-tête, et le texte qui la suit.
const double _hintGap = 6;

/// Section « DÉS DE VIE » du repos court (ticket Project #7 #417) : dés à
/// dépenser (règle « dépenser un dé de vie »), puis, dès qu'un dé est dépensé,
/// méthode de jet et résultats.
///
/// Un personnage multiclassé choisit classe par classe combien de dés il
/// dépense (décision chef de projet du 10/10/2026). La méthode reste un choix
/// unique, partagé par toutes les classes.
///
/// [pools] n'est jamais vide : sans dé de vie connu, l'appelant n'affiche pas
/// la section.
class RestHitDiceSection extends StatelessWidget {
  const RestHitDiceSection({
    required this.pools,
    required this.diceToSpendOf,
    required this.onDiceToSpendChanged,
    required this.method,
    required this.onMethodChanged,
    required this.rolledValuesOf,
    required this.onReroll,
    required this.isAtMaxHp,
    super.key,
  });

  static const double _blockGap = 10;
  static const double _noteGap = 8;

  final List<HitDicePool> pools;
  final int Function(HitDicePool pool) diceToSpendOf;
  final void Function(HitDicePool pool, int value) onDiceToSpendChanged;
  final HitDieMethod method;
  final ValueChanged<HitDieMethod> onMethodChanged;
  final List<int> Function(HitDicePool pool) rolledValuesOf;
  final VoidCallback onReroll;

  /// Le repos ne restaurera rien, mais les dés restent dépensables (la règle ne
  /// l'interdit pas).
  final bool isAtMaxHp;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isMulticlass = pools.length > 1;
    final spentPools = [
      for (final pool in pools)
        if (diceToSpendOf(pool) > 0) pool,
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _HitDiceHeader(
          trailing: isMulticlass ? l10n.restSheetDiceToSpendLabel : null,
        ),
        for (final (index, pool) in pools.indexed) ...[
          if (index > 0) const SizedBox(height: _poolGap),
          _PoolCard(
            title: isMulticlass
                ? pool.className
                : l10n.restSheetDiceToSpendLabel,
            subtitle: l10n.restSheetHitDiceAvailableLabel(
              pool.available,
              pool.total,
              pool.hitDie,
            ),
            value: diceToSpendOf(pool),
            canIncrement: diceToSpendOf(pool) < pool.available,
            onChanged: (value) => onDiceToSpendChanged(pool, value),
          ),
        ],
        // Compteurs laissés visibles, désactivés.
        if (pools.every((pool) => pool.available == 0)) ...[
          const SizedBox(height: _hintGap),
          Text(
            l10n.restSheetNoHitDiceAvailable,
            style: AppTypography.sheetHint,
          ),
        ],
        if (spentPools.isNotEmpty) ...[
          const SizedBox(height: _blockGap),
          SheetSegmentedControl<HitDieMethod>(
            options: [
              SegmentedToggleOption(
                value: HitDieMethod.roll,
                label: l10n.restSheetRollMethodOption,
              ),
              SegmentedToggleOption(
                value: HitDieMethod.average,
                label: l10n.restSheetAverageMethodOption,
              ),
            ],
            value: method,
            onChanged: onMethodChanged,
          ),
          const SizedBox(height: _blockGap),
          for (final (index, pool) in spentPools.indexed) ...[
            if (index > 0) const SizedBox(height: _poolGap),
            _PoolResults(
              label: isMulticlass
                  ? l10n.restSheetPoolRolledLabel(pool.className, pool.hitDie)
                  : null,
              values: rolledValuesOf(pool),
            ),
          ],
          if (method == HitDieMethod.roll)
            _RerollLink(onTap: onReroll)
          else ...[
            const SizedBox(height: _noteGap),
            Text(
              l10n.restSheetAverageFormulaHint,
              textAlign: TextAlign.center,
              style: AppTypography.sheetHint,
            ),
          ],
          if (isAtMaxHp) ...[
            const SizedBox(height: _noteGap),
            SheetNote(
              icon: Icons.info_outline,
              message: l10n.restSheetAlreadyMaxHpMessage,
            ),
          ],
        ],
      ],
    );
  }
}

/// Répartition des dés de vie récupérés au repos long entre les classes d'un
/// personnage multiclassé, quand [recoveredCount] ne suffit pas à tout
/// récupérer : le joueur choisit (décision chef de projet du 10/10/2026, les
/// règles n'en disent rien).
///
/// Chaque compteur reste entre 0 et les dés dépensés de sa classe, et leur
/// somme ne dépasse jamais [recoveredCount] : en retirer à une classe permet
/// d'en donner à une autre.
class RestHitDiceRecoverySection extends StatelessWidget {
  const RestHitDiceRecoverySection({
    required this.pools,
    required this.recoveredCount,
    required this.allocated,
    required this.allocationOf,
    required this.onAllocationChanged,
    super.key,
  });

  final List<HitDicePool> pools;
  final int recoveredCount;
  final int allocated;
  final int Function(HitDicePool pool) allocationOf;
  final void Function(HitDicePool pool, int value) onAllocationChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final remaining = recoveredCount - allocated;
    final spentPools = HitDiceRecoveryCalculator.spentPools(pools);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _HitDiceHeader(
          trailing: l10n.restSheetRemainingToAllocateLabel(remaining),
        ),
        Text(
          l10n.restSheetRecoveredAllocationTitle(recoveredCount),
          style: AppTypography.sheetHint,
        ),
        const SizedBox(height: _hintGap),
        for (final (index, pool) in spentPools.indexed) ...[
          if (index > 0) const SizedBox(height: _poolGap),
          _PoolCard(
            title: l10n.restSheetPoolRolledLabel(pool.className, pool.hitDie),
            subtitle: l10n.restSheetSpentDiceLabel(pool.spent),
            value: allocationOf(pool),
            canIncrement: allocationOf(pool) < pool.spent && remaining > 0,
            onChanged: (value) => onAllocationChanged(pool, value),
          ),
        ],
      ],
    );
  }
}

class _HitDiceHeader extends StatelessWidget {
  const _HitDiceHeader({this.trailing});

  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final trailing = this.trailing;
    return SheetCardHeader(
      title: AppLocalizations.of(context)!.restSheetHitDiceSectionTitle,
      leading: const SheetGlyphIcon(
        SheetGlyph.heart,
        color: AppColors.accentBrick,
        size: 12,
      ),
      trailing: trailing == null ? null : SheetCardMeta(trailing, wraps: true),
    );
  }
}

/// Une classe et son compteur de dés. À 0, le compteur ne descend plus.
class _PoolCard extends StatelessWidget {
  const _PoolCard({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.canIncrement,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final int value;
  final bool canIncrement;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SheetSubCard(
      title: title,
      subtitle: subtitle,
      wraps: true,
      showBottomGap: false,
      trailing: StepperCounter.compact(
        value: value,
        decrementLabel: l10n.numericAmountDecreaseLabel,
        incrementLabel: l10n.numericAmountIncreaseLabel,
        onDecrement: value > 0 ? () => onChanged(value - 1) : null,
        onIncrement: canIncrement ? () => onChanged(value + 1) : null,
      ),
    );
  }
}

/// Résultats des dés d'une classe, sous son nom quand il y en a plusieurs.
class _PoolResults extends StatelessWidget {
  const _PoolResults({required this.values, this.label});

  final String? label;
  final List<int> values;

  @override
  Widget build(BuildContext context) {
    final label = this.label;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        if (label != null)
          Text(
            label,
            style: AppTypography.sheetGroupTitle.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [for (final value in values) _HitDieResultTile(value)],
        ),
      ],
    );
  }
}

/// Résultat d'un dé : 28×28, plus grand si la police le demande.
class _HitDieResultTile extends StatelessWidget {
  const _HitDieResultTile(this.value);

  static const double _minSize = 28;

  final int value;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: _minSize, minHeight: _minSize),
    padding: const EdgeInsets.symmetric(horizontal: 3),
    decoration: BoxDecoration(
      color: AppColors.parchmentCardAlt,
      borderRadius: BorderRadius.circular(AppRadius.tile),
      border: Border.all(color: AppColors.woodLight, width: 1.5),
    ),
    child: Center(
      widthFactor: 1,
      heightFactor: 1,
      child: Text('$value', style: AppTypography.dieResult),
    ),
  );
}

class _RerollLink extends StatelessWidget {
  const _RerollLink({required this.onTap});

  static const double _minHeight = 44;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Center(
    child: Semantics(
      container: true,
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.tile),
          child: Container(
            constraints: const BoxConstraints(minHeight: _minHeight),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(
                AppLocalizations.of(context)!.restSheetRerollLink,
                textAlign: TextAlign.center,
                style: AppTypography.rowTitle.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
