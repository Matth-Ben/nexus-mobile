import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/numeric_amount_stepper.dart';
import '../../../../core/widgets/sheet_button.dart';
import '../../../../core/widgets/sheet_footer.dart';
import '../../../../core/widgets/sheet_segmented_control.dart';
import '../../../../core/widgets/sheet_window.dart';
import '../../../../core/widgets/tap_target_extender.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/hp_adjustment.dart';

enum _HpAdjustmentMode { damage, heal, temporary }

/// Ouvre la feuille d'ajustement PV détaillée (bouton crayon du bandeau PV) —
/// voir `domain/hp_adjustment.dart` pour la logique de calcul (dégâts/soins/
/// PV temporaires). [onApply] reçoit le nouvel état déjà calculé ; l'appelant
/// (`character_detail_screen.dart`) est responsable de l'écrire en base
/// (`CharacterRepository.updateHp`) et de rafraîchir la fiche.
Future<void> showHpAdjustmentSheet(
  BuildContext context, {
  required HpState state,
  required ValueChanged<HpState> onApply,
}) {
  return showSheetWindow<void>(
    context,
    builder: (context) =>
        _HpAdjustmentSheetContent(state: state, onApply: onApply),
  );
}

class _HpAdjustmentSheetContent extends StatefulWidget {
  const _HpAdjustmentSheetContent({required this.state, required this.onApply});

  final HpState state;
  final ValueChanged<HpState> onApply;

  @override
  State<_HpAdjustmentSheetContent> createState() =>
      _HpAdjustmentSheetContentState();
}

class _HpAdjustmentSheetContentState extends State<_HpAdjustmentSheetContent> {
  /// Borne haute de la saisie (4 chiffres : bien au-delà de tout total de PV
  /// réaliste ; les dégâts/soins sont de toute façon bornés à 0..max PV par
  /// `HpAdjustmentCalculator`).
  static const int _maxAmount = 9999;

  /// `true` : la fenêtre s'ouvre avec le clavier. `V3SheetPV.dc.html` la montre
  /// sans ; toucher la valeur l'ouvre.
  static const bool _opensWithKeyboard = false;

  /// Montants rapides (ticket Project #7 #378, spec visuelle
  /// direction-artistique) : un appui REMPLACE le montant saisi (décision de
  /// Matthias du 23/12/2026), jamais une addition.
  static const List<int> _quickAmounts = [1, 5, 8, 10, 20];

  _HpAdjustmentMode _mode = _HpAdjustmentMode.damage;
  int _amount = 0;

  /// Nouvel état si [_amount] était appliqué dans le mode courant — même
  /// calcul que [_apply] ([HpAdjustmentCalculator]), jamais recodé pour
  /// l'aperçu.
  HpState get _preview => switch (_mode) {
    _HpAdjustmentMode.damage => HpAdjustmentCalculator.applyDamage(
      widget.state,
      _amount,
    ),
    _HpAdjustmentMode.heal => HpAdjustmentCalculator.applyHeal(
      widget.state,
      _amount,
    ),
    _HpAdjustmentMode.temporary => HpAdjustmentCalculator.applyTemporaryHp(
      widget.state,
      _amount,
    ),
  };

  /// « Ajouter » des PV temporaires reste désactivé quand le montant ne
  /// dépasse pas les PV temporaires actuels (décision de Matthias du
  /// 23/12/2026 : ils ne se cumulent pas, l'appliquer ne changerait rien —
  /// l'aperçu l'explique). Lu sur le résultat du calculateur ([_preview]),
  /// jamais recodé ici.
  bool get _canApply {
    if (_amount <= 0) return false;
    if (_mode == _HpAdjustmentMode.temporary) {
      return _preview.temporaryHp != widget.state.temporaryHp;
    }
    return true;
  }

  void _apply() {
    final newState = switch (_mode) {
      _HpAdjustmentMode.damage => HpAdjustmentCalculator.applyDamage(
        widget.state,
        _amount,
      ),
      _HpAdjustmentMode.heal => HpAdjustmentCalculator.applyHeal(
        widget.state,
        _amount,
      ),
      _HpAdjustmentMode.temporary => HpAdjustmentCalculator.applyTemporaryHp(
        widget.state,
        _amount,
      ),
    };
    widget.onApply(newState);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SheetWindow(
      title: l10n.hpAdjustmentSheetTitle,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetSegmentedControl<_HpAdjustmentMode>(
            options: [
              SegmentedToggleOption(
                value: _HpAdjustmentMode.damage,
                label: l10n.hpAdjustmentSheetDamageOption,
              ),
              SegmentedToggleOption(
                value: _HpAdjustmentMode.heal,
                label: l10n.hpAdjustmentSheetHealOption,
              ),
              SegmentedToggleOption(
                value: _HpAdjustmentMode.temporary,
                label: l10n.hpAdjustmentSheetTemporaryOption,
              ),
            ],
            value: _mode,
            onChanged: (mode) => setState(() => _mode = mode),
          ),
          const SizedBox(height: AppSpacing.md),
          Center(
            child: NumericAmountStepper.sheet(
              value: _amount,
              max: _maxAmount,
              autofocus: _opensWithKeyboard,
              fieldLabel: l10n.hpAdjustmentSheetAmountFieldLabel,
              decrementLabel: l10n.numericAmountDecreaseLabel,
              incrementLabel: l10n.numericAmountIncreaseLabel,
              onChanged: (value) => setState(() => _amount = value),
            ),
          ),
          const SizedBox(height: 12),
          _QuickAmounts(
            amounts: _quickAmounts,
            selected: _amount,
            onSelected: (amount) => setState(() => _amount = amount),
          ),
          const SizedBox(height: 14),
          _HpAdjustmentPreview(
            mode: _mode,
            amount: _amount,
            maxAmount: _maxAmount,
            before: widget.state,
            after: _preview,
          ),
        ],
      ),
      footer: SheetFooter(
        left: SheetButton(
          label: l10n.hpAdjustmentSheetCancelButton,
          role: SheetButtonRole.secondary,
          onPressed: () => Navigator.of(context).pop(),
        ),
        right: SheetButton(
          label: switch (_mode) {
            _HpAdjustmentMode.damage => l10n.hpAdjustmentSheetDamageApplyButton,
            _HpAdjustmentMode.heal => l10n.hpAdjustmentSheetHealApplyButton,
            _HpAdjustmentMode.temporary =>
              l10n.hpAdjustmentSheetTemporaryApplyButton,
          },
          role: SheetButtonRole.primary,
          onPressed: _canApply ? _apply : null,
        ),
      ),
    );
  }
}

/// Montants rapides (`V3SheetPV.dc.html:313`) : une seule rangée à parts
/// égales, quelles que soient la largeur et la taille de police.
class _QuickAmounts extends StatelessWidget {
  const _QuickAmounts({
    required this.amounts,
    required this.selected,
    required this.onSelected,
  });

  static const double _gap = 8;
  static const double _minHeight = 30;
  static const double _verticalPadding = 4;
  static const double _borderWidth = 1.5;

  final List<int> amounts;

  /// Montant saisi, présent ou non dans [amounts].
  final int selected;

  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    // Hauteur commune, calculée : un chiffre réduit pour tenir en largeur
    // n'abaisse pas son bouton.
    final style = AppTypography.quickAmount;
    final textHeight =
        MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!;
    final height = math.max(
      _minHeight,
      textHeight + 2 * (_verticalPadding + _borderWidth),
    );
    return Semantics(
      container: true,
      label: AppLocalizations.of(context)!.hpAdjustmentSheetQuickAmountsLabel,
      child: SizedBox(
        height: height,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _gap,
          children: [
            for (final amount in amounts)
              Expanded(
                child: TapTargetExtender(
                  child: _QuickAmountChip(
                    key: Key('hpQuickAmount$amount'),
                    amount: amount,
                    selected: amount == selected,
                    onTap: () => onSelected(amount),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Un montant de [_QuickAmounts] (`V3SheetPV.dc.html:313`) : fond
/// [AppColors.parchmentBg], bordure 1,5 [AppColors.dividerMuted]. Choisi, quand
/// il est égal au montant saisi : dégradé doré, bordure [AppColors.woodLight],
/// sans ombre.
class _QuickAmountChip extends StatelessWidget {
  const _QuickAmountChip({
    required this.amount,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final int amount;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final radius = BorderRadius.circular(AppRadius.tile);
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: l10n.hpAdjustmentSheetQuickAmountLabel(amount),
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          decoration: BoxDecoration(
            color: selected ? null : AppColors.parchmentBg,
            gradient: selected ? AppColors.primaryButtonGradient : null,
            borderRadius: radius,
            border: Border.all(
              color: selected ? AppColors.woodLight : AppColors.dividerMuted,
              width: _QuickAmounts._borderWidth,
            ),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '$amount',
                  style: AppTypography.quickAmount.copyWith(
                    color: AppColors.woodDark,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Aperçu en direct du résultat (`V3SheetPV.dc.html:314`) : un paragraphe
/// centré, « départ → résultat · notes », jamais coupé. Calculé par l'appelant
/// via [HpAdjustmentCalculator] ([before] -> [after]), jamais recalculé ici.
///
/// Pas de `liveRegion` : un libellé sémantique unique « Aperçu : … », dont le
/// détail des PV temporaires est plus complet que le texte affiché.
class _HpAdjustmentPreview extends StatelessWidget {
  const _HpAdjustmentPreview({
    required this.mode,
    required this.amount,
    required this.maxAmount,
    required this.before,
    required this.after,
  });

  static const String _noteSeparator = ' · ';

  final _HpAdjustmentMode mode;
  final int amount;
  final int maxAmount;
  final HpState before;
  final HpState after;

  Color get _resultColor => switch (mode) {
    _HpAdjustmentMode.damage => AppColors.accentBrick,
    _HpAdjustmentMode.heal => AppColors.hpHealthyEnd,
    _HpAdjustmentMode.temporary => AppColors.accentBlueDark,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final maxHint = l10n.numericAmountMaxHint(maxAmount);
    if (amount <= 0) {
      return _buildLine(notes: [l10n.hpAdjustmentSheetPreviewEmpty, maxHint]);
    }

    final String start;
    String? result;
    final notes = <String>[];
    // Seconde phrase lue, et affichée sous l'aperçu si [explanation] l'est.
    String? detail;
    String? explanation;
    String? semantics;
    switch (mode) {
      case _HpAdjustmentMode.damage:
        final absorbed = before.temporaryHp - after.temporaryHp;
        if (absorbed > 0) {
          detail = l10n.hpAdjustmentSheetPreviewTempAbsorbed(
            absorbed,
            before.temporaryHp,
            after.temporaryHp,
          );
        }
        if (after.currentHp == before.currentHp) {
          start = l10n.hpAdjustmentSheetPreviewUnchanged(before.currentHp);
          if (detail != null) notes.add(detail);
        } else {
          start = l10n.hpAdjustmentSheetPreviewHpBefore(before.currentHp);
          result = l10n.hpAdjustmentSheetPreviewHpAfter(after.currentHp);
          semantics = l10n.hpAdjustmentSheetPreviewSemantics(
            before.currentHp,
            after.currentHp,
          );
          if (absorbed > 0) {
            notes.add(l10n.hpAdjustmentSheetPreviewTempLostFirst(absorbed));
          }
        }
      case _HpAdjustmentMode.heal:
        if (before.currentHp >= before.maxHp) {
          start = l10n.hpAdjustmentSheetPreviewAlreadyMax(before.currentHp);
        } else {
          start = l10n.hpAdjustmentSheetPreviewHpBefore(before.currentHp);
          result = l10n.hpAdjustmentSheetPreviewHpAfter(after.currentHp);
          semantics = l10n.hpAdjustmentSheetPreviewSemantics(
            before.currentHp,
            after.currentHp,
          );
          // Plafonné : le calculateur a rendu moins que le montant saisi.
          if (after.currentHp - before.currentHp < amount) {
            detail = l10n.hpAdjustmentSheetPreviewMaxReached(before.maxHp);
            notes.add(detail);
          }
        }
      case _HpAdjustmentMode.temporary:
        if (after.temporaryHp != before.temporaryHp) {
          start = l10n.hpAdjustmentSheetPreviewTempBefore(before.temporaryHp);
          result = l10n.hpAdjustmentSheetPreviewTempAfter(after.temporaryHp);
          semantics = l10n.hpAdjustmentSheetPreviewTempSemantics(
            before.temporaryHp,
            after.temporaryHp,
          );
        } else {
          start = l10n.hpAdjustmentSheetPreviewTempUnchanged(
            before.temporaryHp,
          );
          explanation = l10n.hpAdjustmentSheetPreviewTempNoStack;
          detail = explanation;
        }
    }
    if (amount >= maxAmount) notes.add(maxHint);

    final label =
        semantics ?? l10n.hpAdjustmentSheetPreviewSemanticsGeneric(start);
    return Semantics(
      container: true,
      label: detail == null ? label : '$label. $detail',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: [
          _buildLine(start: start, result: result, notes: notes),
          if (explanation != null)
            Text(
              explanation,
              key: const Key('hpAdjustmentPreviewSecondary'),
              textAlign: TextAlign.center,
              style: AppTypography.sheetHint,
            ),
        ],
      ),
    );
  }

  Widget _buildLine({
    required List<String> notes,
    String? start,
    String? result,
  }) => Text.rich(
    key: const Key('hpAdjustmentPreviewPrimary'),
    textAlign: TextAlign.center,
    style: AppTypography.previewLine,
    TextSpan(
      children: [
        if (start != null)
          TextSpan(
            text: start,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
        if (result != null)
          TextSpan(
            text: ' $result',
            style: TextStyle(color: _resultColor, fontWeight: FontWeight.w800),
          ),
        if (notes.isNotEmpty)
          TextSpan(
            text: [if (start != null) '', ...notes].join(_noteSeparator),
            style: const TextStyle(color: AppColors.textMuted),
          ),
      ],
    ),
  );
}
