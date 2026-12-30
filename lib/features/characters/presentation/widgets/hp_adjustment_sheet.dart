import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/numeric_amount_stepper.dart';
import '../../../../core/widgets/sheet_button.dart';
import '../../../../core/widgets/sheet_footer.dart';
import '../../../../core/widgets/sheet_segmented_control.dart';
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
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.parchmentCard,
    isScrollControlled: true,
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
    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.lg + MediaQuery.of(context).viewInsets.bottom,
          ),
          // Hôte : la zone de tap du sélecteur dépasse un peu sa piste.
          child: TapTargetHost(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.hpAdjustmentSheetTitle,
                  style: AppTypography.body(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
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
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      NumericAmountStepper(
                        value: _amount,
                        max: _maxAmount,
                        autofocus: true,
                        fieldLabel: l10n.hpAdjustmentSheetAmountFieldLabel,
                        decrementLabel: l10n.numericAmountDecreaseLabel,
                        incrementLabel: l10n.numericAmountIncreaseLabel,
                        onChanged: (value) => setState(() => _amount = value),
                      ),
                      _AmountHint(l10n.numericAmountMaxHint(_maxAmount)),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Semantics(
                  container: true,
                  label: l10n.hpAdjustmentSheetQuickAmountsLabel,
                  // `Center` : la colonne parente est calée à gauche
                  // (`crossAxisAlignment.start`), `WrapAlignment.center` seul
                  // ne centrerait que les lignes à l'intérieur du Wrap.
                  child: Center(
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        for (final amount in _quickAmounts)
                          _QuickAmountChip(
                            key: Key('hpQuickAmount$amount'),
                            amount: amount,
                            selected: amount == _amount,
                            onTap: () => setState(() => _amount = amount),
                          ),
                      ],
                    ),
                  ),
                ),
                Center(
                  child: _HpAdjustmentPreview(
                    mode: _mode,
                    amount: _amount,
                    before: widget.state,
                    after: _preview,
                  ),
                ),
                SheetFooter(
                  left: SheetButton(
                    label: l10n.hpAdjustmentSheetCancelButton,
                    role: SheetButtonRole.secondary,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  right: SheetButton(
                    label: switch (_mode) {
                      _HpAdjustmentMode.damage =>
                        l10n.hpAdjustmentSheetDamageApplyButton,
                      _HpAdjustmentMode.heal =>
                        l10n.hpAdjustmentSheetHealApplyButton,
                      _HpAdjustmentMode.temporary =>
                        l10n.hpAdjustmentSheetTemporaryApplyButton,
                    },
                    role: SheetButtonRole.primary,
                    onPressed: _canApply ? _apply : null,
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

/// Aide sous le champ de montant (borne saisissable), `text.muted` 11 px.
class _AmountHint extends StatelessWidget {
  const _AmountHint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: AppTypography.body(fontSize: 11, color: AppColors.textMuted),
      ),
    );
  }
}

/// Puce de montant rapide (1/5/8/10/20) — nouveau composant, tokens
/// existants seulement (spec visuelle direction-artistique, ticket Project
/// #7 #378), PAS la pilule : fond `parchment.card-alt`, bordure `wood.light`
/// 2 px, `radius.sm`, au moins 44×44 ; bordure `gold-end` 3 px quand elle
/// est égale au montant courant (même patron que `_DiceTypeTile` du lancer
/// libre), et `selected` sémantique.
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

  static const double _minSize = 44;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: l10n.hpAdjustmentSheetQuickAmountLabel(amount),
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: Container(
            constraints: const BoxConstraints(
              minWidth: _minSize,
              minHeight: _minSize,
            ),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.parchmentCardAlt,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(
                color: selected ? AppColors.goldEnd : AppColors.woodLight,
                width: selected ? AppBorders.cardEmphasis : AppBorders.card,
              ),
            ),
            child: Text(
              '$amount',
              style: AppTypography.body(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Aperçu en direct du résultat (ticket Project #7 #378) : centré, sans
/// boîte ; ligne principale (body 18 w800) et éventuelle ligne secondaire
/// (body 13 `textSecondary`). Calculé par l'appelant via
/// [HpAdjustmentCalculator] ([before] -> [after]), jamais recalculé ici.
/// Pas de `liveRegion` (spec) : un libellé sémantique unique « Aperçu :
/// … ». Rien dessous : l'écart avec les boutons est celui du [SheetFooter].
class _HpAdjustmentPreview extends StatelessWidget {
  const _HpAdjustmentPreview({
    required this.mode,
    required this.amount,
    required this.before,
    required this.after,
  });

  final _HpAdjustmentMode mode;
  final int amount;
  final HpState before;
  final HpState after;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (amount <= 0) {
      return Padding(
        padding: const EdgeInsets.only(top: AppSpacing.sm),
        child: Text(
          l10n.hpAdjustmentSheetPreviewEmpty,
          key: const Key('hpAdjustmentPreviewPrimary'),
          textAlign: TextAlign.center,
          style: AppTypography.body(fontSize: 13, color: AppColors.textMuted),
        ),
      );
    }

    final String primary;
    String? secondary;
    String? semantics;
    switch (mode) {
      case _HpAdjustmentMode.damage:
        final absorbed = before.temporaryHp - after.temporaryHp;
        if (after.currentHp == before.currentHp) {
          primary = l10n.hpAdjustmentSheetPreviewUnchanged(before.currentHp);
        } else {
          primary = l10n.hpAdjustmentSheetPreviewChange(
            before.currentHp,
            after.currentHp,
          );
          semantics = l10n.hpAdjustmentSheetPreviewSemantics(
            before.currentHp,
            after.currentHp,
          );
        }
        if (absorbed > 0) {
          secondary = l10n.hpAdjustmentSheetPreviewTempAbsorbed(
            absorbed,
            before.temporaryHp,
            after.temporaryHp,
          );
        }
      case _HpAdjustmentMode.heal:
        if (before.currentHp >= before.maxHp) {
          primary = l10n.hpAdjustmentSheetPreviewAlreadyMax(before.currentHp);
        } else {
          primary = l10n.hpAdjustmentSheetPreviewChange(
            before.currentHp,
            after.currentHp,
          );
          semantics = l10n.hpAdjustmentSheetPreviewSemantics(
            before.currentHp,
            after.currentHp,
          );
          // Plafonné : le calculateur a rendu moins que le montant saisi.
          if (after.currentHp - before.currentHp < amount) {
            secondary = l10n.hpAdjustmentSheetPreviewMaxReached(before.maxHp);
          }
        }
      case _HpAdjustmentMode.temporary:
        if (after.temporaryHp != before.temporaryHp) {
          primary = l10n.hpAdjustmentSheetPreviewTempChange(
            before.temporaryHp,
            after.temporaryHp,
          );
          semantics = l10n.hpAdjustmentSheetPreviewTempSemantics(
            before.temporaryHp,
            after.temporaryHp,
          );
        } else {
          primary = l10n.hpAdjustmentSheetPreviewTempUnchanged(
            before.temporaryHp,
          );
          secondary = l10n.hpAdjustmentSheetPreviewTempNoStack;
        }
    }
    final label =
        semantics ?? l10n.hpAdjustmentSheetPreviewSemanticsGeneric(primary);

    return Semantics(
      container: true,
      label: secondary == null ? label : '$label. $secondary',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              primary,
              key: const Key('hpAdjustmentPreviewPrimary'),
              textAlign: TextAlign.center,
              style: AppTypography.body(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            if (secondary != null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Text(
                  secondary,
                  key: const Key('hpAdjustmentPreviewSecondary'),
                  textAlign: TextAlign.center,
                  style: AppTypography.body(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
