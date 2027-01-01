import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'tap_target_extender.dart';

/// Une puce de [SheetChoiceChips].
class SheetChoiceChipOption<T> {
  const SheetChoiceChipOption({
    required this.value,
    required this.label,
    this.semanticLabel,
    this.key,
  });

  /// Valeur retournée par [SheetChoiceChips.onSelected].
  final T value;

  /// Libellé affiché, sur une seule ligne.
  final String label;

  /// Lu à la place de [label] par un lecteur d'écran.
  final String? semanticLabel;

  /// Clé posée sur la puce.
  final Key? key;
}

/// Puces à choix exclusif d'une fenêtre de la Fiche V3
/// (`V3SheetPV.dc.html:313`) : montants rapides des PV, monnaies (tickets
/// Project #7 #417 et #418).
///
/// Zone de toucher de 44, sans agrandir le dessin : la fenêtre fournit le
/// `TapTargetHost`.
class SheetChoiceChips<T> extends StatelessWidget {
  const SheetChoiceChips({
    required this.options,
    required this.selected,
    required this.onSelected,
    this.columns,
    super.key,
  });

  static const double _gap = 8;
  static const double _minHeight = 30;
  static const double _verticalPadding = 4;

  final List<SheetChoiceChipOption<T>> options;

  /// Valeur choisie, présente ou non dans [options].
  final T selected;

  final ValueChanged<T> onSelected;

  /// `null` : une seule rangée à parts égales, quelles que soient la largeur et
  /// la taille de police ; un libellé trop large est réduit. Pour des libellés
  /// de deux ou trois signes.
  ///
  /// Sinon, nombre de puces par rangée : un libellé trop large garde sa taille,
  /// sa puce s'élargit et les suivantes passent à la ligne.
  final int? columns;

  @override
  Widget build(BuildContext context) {
    // Hauteur commune, calculée : un libellé réduit pour tenir en largeur
    // n'abaisse pas sa puce.
    final style = AppTypography.quickAmount;
    final textHeight =
        MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!;
    final height = math.max(
      _minHeight,
      textHeight + 2 * (_verticalPadding + _SheetChoiceChip.borderWidth),
    );
    final columns = this.columns;
    if (columns == null) {
      return SizedBox(
        height: height,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _gap,
          children: [
            for (final option in options)
              Expanded(child: _buildChip(option, padding: 0)),
          ],
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) => Wrap(
        spacing: _gap,
        // Deux rangées de zones de toucher sans se mordre.
        runSpacing: math.max(_gap, kMinTapTargetSize.height - height),
        children: [
          for (final option in options)
            ConstrainedBox(
              constraints: BoxConstraints(
                minWidth:
                    (constraints.maxWidth - (columns - 1) * _gap) / columns,
                minHeight: height,
              ),
              child: _buildChip(option, padding: AppSpacing.xs),
            ),
        ],
      ),
    );
  }

  Widget _buildChip(
    SheetChoiceChipOption<T> option, {
    required double padding,
  }) => TapTargetExtender(
    child: _SheetChoiceChip(
      key: option.key,
      label: option.label,
      semanticLabel: option.semanticLabel ?? option.label,
      selected: option.value == selected,
      padding: padding,
      onTap: () => onSelected(option.value),
    ),
  );
}

/// Fond [AppColors.parchmentBg], bordure 1,5 [AppColors.dividerMuted]. Choisie :
/// dégradé doré, bordure [AppColors.woodLight], sans ombre.
class _SheetChoiceChip extends StatelessWidget {
  const _SheetChoiceChip({
    required this.label,
    required this.semanticLabel,
    required this.selected,
    required this.padding,
    required this.onTap,
    super.key,
  });

  static const double borderWidth = 1.5;

  final String label;
  final String semanticLabel;
  final bool selected;

  /// De chaque côté du libellé.
  final double padding;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.tile);
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: semanticLabel,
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
              width: borderWidth,
            ),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: padding),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: AppTypography.quickAmount.copyWith(
                      color: AppColors.woodDark,
                    ),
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
