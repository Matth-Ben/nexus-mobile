import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'display_text.dart';
import 'sheet_button.dart';
import 'sheet_control_surface.dart';
import 'tap_target_extender.dart';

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
/// Étages facultatifs (ticket Project #7 #418), à [gap] l'un de l'autre :
/// [message] au-dessus des boutons, [caption] dessous, puis [secondRow].
///
/// Porte sa marge haute : elle remplace l'espacement qui précédait le pied.
///
/// Contient un `LayoutBuilder` : ne pas placer sous un `IntrinsicHeight`.
class SheetFooter extends StatelessWidget {
  const SheetFooter({
    required this.right,
    this.left,
    this.message,
    this.caption,
    this.secondRow,
    this.topMargin = 14,
    super.key,
  });

  /// Écart entre les deux boutons, en rangée comme empilés, et entre les étages
  /// du pied.
  static const double gap = AppSpacing.sm;

  static const int _maxLinesInRow = 2;

  static const Key _buttonsKey = ValueKey('buttons');

  final SheetButton right;
  final SheetButton? left;

  /// Bandeau d'erreur, ou ce qui manque pour valider. À l'appelant de
  /// l'annoncer, et de le ramener à l'écran après un échec
  /// (`revealErrorBanner`).
  final Widget? message;

  /// Légende ([AppTypography.sheetHint], centrée) ou [SheetFooterLink].
  final Widget? caption;

  /// Autre rangée de boutons, avec sa propre [caption].
  final SheetFooter? secondRow;

  /// 14 sous le contenu ; [gap] sous un autre pied (fenêtre à trois actions).
  final double topMargin;

  /// Place à garder libre sous le pied : ce que la zone de toucher d'un
  /// [SheetFooterLink] en dernier y prend.
  double get roomBelow =>
      secondRow?.roomBelow ??
      (caption is SheetFooterLink ? SheetFooterLink._roomBelow : 0);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: topMargin),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: gap,
        children: [
          ?message,
          // Les mêmes quand un autre étage apparaît : un lecteur d'écran posé
          // sur un bouton y reste.
          KeyedSubtree(key: _buttonsKey, child: _buildButtons(context)),
          ?caption,
          ?secondRow?._withoutMargin(),
        ],
      ),
    );
  }

  /// Cette rangée, dans une colonne qui pose déjà l'écart.
  SheetFooter _withoutMargin() => SheetFooter(
    key: key,
    right: right,
    left: left,
    message: message,
    caption: caption,
    secondRow: secondRow,
    topMargin: 0,
  );

  Widget _buildButtons(BuildContext context) {
    final left = this.left;
    return left == null
        ? right
        : _buildPair(
            context,
            left: right.isLoading ? left.blocked() : left,
            right: left.isLoading ? right.blocked() : right,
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

/// Lien sous les boutons d'une fenêtre ([SheetFooter.caption]) : « Tout
/// décocher », « Retirer la surcharge » (ticket Project #7 #418, sans
/// équivalent sur les planches). Texte 13/700 [AppColors.textSecondary],
/// centré. Zone de toucher de 44 de haut, sans déplacer le texte ni mordre sur
/// les boutons : elle commence sous eux et descend d'autant plus bas.
///
/// [onPressed] nul : estompé et inerte.
class SheetFooterLink extends StatelessWidget {
  const SheetFooterLink({
    required this.label,
    required this.onPressed,
    this.icon,
    super.key,
  });

  static const double _iconSize = 14;

  /// Zone de 44, moins l'écart avec les boutons et la ligne de texte (15).
  static const double _roomBelow = 19;

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Center(
      heightFactor: 1,
      child: TapTargetExtender(
        enabled: enabled,
        maxAbove: SheetFooter.gap,
        child: Semantics(
          container: true,
          button: true,
          enabled: enabled,
          child: Opacity(
            opacity: enabled ? 1 : SheetControlSurface.disabledOpacity,
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: onPressed,
                borderRadius: BorderRadius.circular(AppRadius.tile),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppSpacing.xs,
                  children: [
                    if (icon != null)
                      Icon(
                        icon,
                        size: _iconSize,
                        color: AppColors.textSecondary,
                      ),
                    Flexible(
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: AppTypography.menuItem.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
