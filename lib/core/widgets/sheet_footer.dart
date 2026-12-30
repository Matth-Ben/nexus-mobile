import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'display_text.dart';
import 'sheet_button.dart';

/// Pied d'une fenêtre de la Fiche V3 (T8 de `docs/audit-maquettes-fiche-v3.md`,
/// ticket Project #7 #417, `V3SheetPV.dc.html:316`) : la seule rangée de
/// boutons des fenêtres basses. Aucune fenêtre ne recompose ces règles.
///
/// - [right] : l'action qui fait avancer la fenêtre. Seule, elle prend toute la
///   largeur (`V3SheetClasses.dc.html:313`).
/// - [left] : ANNULER, FERMER, ou l'action destructive quand [right] est une
///   action principale.
/// - Deux boutons sont à parts égales et de même hauteur, à 10 l'un de l'autre.
///   Si l'un des libellés demande plus de deux lignes ou couperait un mot, ils
///   s'empilent, [right] en haut.
/// - Pendant le chargement de l'un, l'autre est désactivé.
///
/// Porte sa marge haute : elle remplace l'espacement qui précédait le pied.
///
/// Contient un `LayoutBuilder` : ne pas placer sous un `IntrinsicHeight`.
class SheetFooter extends StatelessWidget {
  const SheetFooter({
    required this.right,
    this.left,
    this.topMargin = 14,
    super.key,
  });

  /// Écart entre les deux boutons, en rangée comme empilés.
  static const double gap = AppSpacing.sm;

  static const int _maxLinesInRow = 2;

  final SheetButton right;
  final SheetButton? left;

  /// 14 sous le contenu ; [gap] sous un autre pied (fenêtre à trois actions).
  final double topMargin;

  @override
  Widget build(BuildContext context) {
    final left = this.left;
    return Padding(
      padding: EdgeInsets.only(top: topMargin),
      child: left == null
          ? right
          : _buildPair(
              context,
              left: right.isLoading ? left.blocked() : left,
              right: left.isLoading ? right.blocked() : right,
            ),
    );
  }

  Widget _buildPair(
    BuildContext context, {
    required SheetButton left,
    required SheetButton right,
  }) {
    // Échelle réellement affichée par le `DisplayText` des boutons.
    final textScaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: DisplayTier.control.maxScaleFactor);
    final textDirection = Directionality.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - gap) / 2;
        final leftHeight = _heightInRow(left, width, textScaler, textDirection);
        final rightHeight = _heightInRow(
          right,
          width,
          textScaler,
          textDirection,
        );
        if (leftHeight == null || rightHeight == null) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            spacing: gap,
            children: [right, left],
          );
        }
        final height = BoxConstraints(
          minHeight: math.max(leftHeight, rightHeight),
        );
        return Row(
          spacing: gap,
          children: [
            for (final button in [left, right])
              Expanded(
                child: ConstrainedBox(constraints: height, child: button),
              ),
          ],
        );
      },
    );
  }

  /// Hauteur de [button] large de [width], ou `null` si son libellé n'y tient
  /// pas en [_maxLinesInRow] lignes sans couper un mot.
  static double? _heightInRow(
    SheetButton button,
    double width,
    TextScaler textScaler,
    TextDirection textDirection,
  ) {
    final room = button.labelWidthIn(width);
    if (room <= 0) return null;
    final painter = TextPainter(
      text: TextSpan(
        text: button.label.toUpperCase(),
        style: AppTypography.pixelButton.merge(SheetButton.labelLeading),
      ),
      textDirection: textDirection,
      textScaler: textScaler,
    )..layout();
    // Avant de borner la largeur : ensuite, un mot coupé ne compte plus en
    // entier.
    final longestWord = painter.minIntrinsicWidth;
    painter.layout(maxWidth: room);
    final fits =
        longestWord <= room &&
        painter.computeLineMetrics().length <= _maxLinesInRow;
    final height = painter.height;
    painter.dispose();
    return fits ? SheetButton.heightFor(height) : null;
  }
}
