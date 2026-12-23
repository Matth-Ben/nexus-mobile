import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/dice_type_badge.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/sheet_header_bar.dart';
import '../../../../core/widgets/stepper_counter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/dice_roller.dart';
import '../../domain/signed_modifier_formatter.dart';
import 'damage_roll_sheet.dart';

/// Dés proposés par le sélecteur de type de dé, dans l'ordre d'affichage de
/// la grille (`Wrap`, 2 rangées) — voir la doc de classe de
/// [showFreeDiceRollSheet].
const List<int> _freeDiceSides = [4, 6, 8, 10, 12, 20, 100];

/// Bornes du nombre de dés (hors d100, toujours un seul jet — voir
/// [DamageRollSpec]).
const int _minCount = 1;
const int _maxCount = 10;

/// Bornes du modificateur manuel.
const int _minModifier = -20;
const int _maxModifier = 20;

/// Ouvre la feuille de configuration "LANCER UN DÉ" du bouton dé libre fixe
/// (`FreeDiceRollButton` — ticket "Bouton dé libre fixe (lancer un dé hors
/// sort/arme)", feu vert de Matthias 11/12/2026) : choix d'un type de dé (d4
/// à d100), d'un nombre de dés (masqué pour le d100, toujours un seul jet —
/// voir [DamageRollSpec.notation]) et d'un modificateur manuel (-20 à +20),
/// puis délègue l'affichage animé du résultat à [showDamageRollSheet].
///
/// Même coquille que [showDiceRollSheet]/[showDamageRollSheet] (`
/// SheetHeaderBar`, fond `AppColors.parchmentBg`) : ce dé n'est lié à aucun
/// sort ni arme particulier, c'est un pur confort de jeu local (jamais écrit
/// en base, jamais partagé).
///
/// Le type de dé par défaut à l'ouverture est toujours d20 (jamais persisté
/// entre deux ouvertures, même convention que `showDiceRollSheet`).
Future<void> showFreeDiceRollSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (sheetContext) => const _FreeDiceRollSheetContent(),
  );
}

class _FreeDiceRollSheetContent extends StatefulWidget {
  const _FreeDiceRollSheetContent();

  @override
  State<_FreeDiceRollSheetContent> createState() =>
      _FreeDiceRollSheetContentState();
}

class _FreeDiceRollSheetContentState extends State<_FreeDiceRollSheetContent> {
  // Jamais persisté entre deux ouvertures (même convention que
  // `showDiceRollSheet`) : toujours d20 / 1 dé / modificateur 0 à l'ouverture.
  int _sides = 20;
  int _count = 1;
  int _modifier = 0;

  void _selectSides(int sides) => setState(() => _sides = sides);

  void _incrementCount() {
    if (_count < _maxCount) setState(() => _count++);
  }

  void _decrementCount() {
    if (_count > _minCount) setState(() => _count--);
  }

  void _incrementModifier() {
    if (_modifier < _maxModifier) setState(() => _modifier++);
  }

  void _decrementModifier() {
    if (_modifier > _minModifier) setState(() => _modifier--);
  }

  /// Ferme cette feuille puis ouvre `showDamageRollSheet` avec un seul
  /// lancer correspondant au choix courant — `navigator.context` (capturé
  /// avant `pop`) survit à la fermeture de cette feuille, même principe que
  /// `currency_adjustment_sheet.dart::_openConversion`.
  void _roll() {
    final navigator = Navigator.of(context);
    final spec = DamageRollSpec(
      count: _count,
      sides: _sides,
      modifier: _modifier,
    );
    navigator.pop();
    showDamageRollSheet(
      navigator.context,
      label: spec.notation.toUpperCase(),
      rolls: [spec],
      // Lancer libre : pas un jet de dégâts, les totaux négatifs restent
      // affichés tels quels (décision de Matthias du 23/12/2026).
      floorTotalAtZero: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sectionLabelStyle = AppTypography.body(
      fontSize: 14,
      fontWeight: FontWeight.w700,
    );

    return SafeArea(
      top: false,
      child: Container(
        decoration: const BoxDecoration(color: AppColors.parchmentBg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SheetHeaderBar(title: l10n.freeDiceRollSheetTitle.toUpperCase()),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.freeDiceRollSheetDiceTypeGroupLabel,
                      style: sectionLabelStyle,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Semantics(
                      container: true,
                      label: l10n.freeDiceRollSheetDiceTypeGroupLabel,
                      child: Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          for (final sides in _freeDiceSides)
                            _DiceTypeTile(
                              sides: sides,
                              selected: sides == _sides,
                              onTap: () => _selectSides(sides),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      l10n.freeDiceRollSheetCountGroupLabel,
                      style: sectionLabelStyle,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (_sides == 100)
                      Text(
                        l10n.freeDiceRollSheetD100CountNote,
                        style: AppTypography.body(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      )
                    else
                      StepperCounter(
                        value: _count,
                        onIncrement: _count < _maxCount
                            ? _incrementCount
                            : null,
                        onDecrement: _count > _minCount
                            ? _decrementCount
                            : null,
                        decrementLabel:
                            l10n.freeDiceRollSheetCountDecrementLabel,
                        incrementLabel:
                            l10n.freeDiceRollSheetCountIncrementLabel,
                      ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      l10n.freeDiceRollSheetModifierGroupLabel,
                      style: sectionLabelStyle,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        StepperButton(
                          icon: Icons.remove,
                          onPressed: _modifier > _minModifier
                              ? _decrementModifier
                              : null,
                          semanticLabel:
                              l10n.freeDiceRollSheetModifierDecrementLabel,
                        ),
                        SizedBox(
                          width: 56,
                          child: Text(
                            SignedModifierFormatter.format(_modifier),
                            textAlign: TextAlign.center,
                            style: AppTypography.body(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        StepperButton(
                          icon: Icons.add,
                          onPressed: _modifier < _maxModifier
                              ? _incrementModifier
                              : null,
                          semanticLabel:
                              l10n.freeDiceRollSheetModifierIncrementLabel,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _RangePreview(
                    count: _count,
                    sides: _sides,
                    modifier: _modifier,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  PrimaryButton(
                    key: const Key('freeDiceRollButton'),
                    label: l10n.freeDiceRollSheetRollButton,
                    onPressed: _roll,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ligne d'aperçu du pied fixe (ticket Project #7 #378, spec visuelle
/// direction-artistique) : « 2d6 + 3 — résultat entre 5 et 15 », notation en
/// body 14 w800 `textPrimary`, reste en body 14 `textSecondary`, centrée.
/// Bornes : nombre de dés + modificateur / nombre de dés × faces +
/// modificateur ; d100 (un seul jet) : 1 + modificateur / 100 +
/// modificateur. Jamais de plancher ici : les bornes peuvent être négatives
/// (le lancer libre n'est pas un jet de dégâts, décision de Matthias du
/// 23/12/2026).
class _RangePreview extends StatelessWidget {
  const _RangePreview({
    required this.count,
    required this.sides,
    required this.modifier,
  });

  final int count;
  final int sides;
  final int modifier;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final range = FreeDiceRange.of(
      count: count,
      sides: sides,
      modifier: modifier,
    );
    return Semantics(
      container: true,
      label: l10n.freeDiceRollSheetRangeSemantics(range.min, range.max),
      excludeSemantics: true,
      child: Text.rich(
        key: const Key('freeDiceRollRangePreview'),
        TextSpan(
          children: [
            TextSpan(
              text: range.notation,
              style: AppTypography.body(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            TextSpan(
              text: l10n.freeDiceRollSheetRangeSuffix(range.min, range.max),
              style: AppTypography.body(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

/// Notation et bornes d'un lancer libre (pur, testé) — voir
/// [_RangePreview].
@visibleForTesting
class FreeDiceRange {
  const FreeDiceRange._({
    required this.notation,
    required this.min,
    required this.max,
  });

  /// [count] est ignoré pour un d100 (toujours un seul jet, voir
  /// [DamageRollSpec.notation]).
  factory FreeDiceRange.of({
    required int count,
    required int sides,
    required int modifier,
  }) {
    final spec = DamageRollSpec(count: count, sides: sides);
    final dice = sides == 100 ? 1 : count;
    final sign = modifier < 0 ? '−' : '+';
    return FreeDiceRange._(
      notation: modifier == 0
          ? spec.notation
          : '${spec.notation} $sign ${modifier.abs()}',
      min: dice + modifier,
      max: dice * sides + modifier,
    );
  }

  /// « 2d6 + 3 », « 1d20 », « 1d8 − 2 ».
  final String notation;
  final int min;
  final int max;
}

/// Tuile carrée ~64×64 du sélecteur de type de dé — même patron bordure/
/// sélection que `SelectableOptionTile` (`core/widgets/selectable_option_tile
/// .dart:96-103`) : fond `parchment.card` constant, bordure `wood.light` 2px
/// normale ou `gold-end` 3px sélectionnée.
class _DiceTypeTile extends StatelessWidget {
  const _DiceTypeTile({
    required this.sides,
    required this.selected,
    required this.onTap,
  });

  final int sides;
  final bool selected;
  final VoidCallback onTap;

  static const double _size = 64;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      button: true,
      selected: selected,
      label: l10n.freeDiceRollSheetDieOptionLabel(sides),
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Container(
            width: _size,
            height: _size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.parchmentCard,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: selected ? AppColors.goldEnd : AppColors.woodLight,
                width: selected ? AppBorders.cardEmphasis : AppBorders.card,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomPaint(
                  size: const Size(28, 28),
                  painter: DiceShapePainter(sides: sides),
                ),
                const SizedBox(height: 2),
                Text(
                  'd$sides',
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
    );
  }
}
