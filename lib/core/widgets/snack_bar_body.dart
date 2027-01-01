import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

/// Contenu d'un message de l'app (`MainActionsRapides.dc.html:104-108`, ticket
/// Project #7 #419) : marges de 12 et 14, que `SnackBarThemeData` ne sait pas
/// régler. Son `SnackBar` est sans marge interne.
///
/// Posé par `SnackBarAwareScaffoldMessenger` autour de chaque message, et par
/// `showUndoSnackBar` avec son [action].
class SnackBarBody extends StatelessWidget {
  const SnackBarBody({required this.child, this.action, super.key});

  /// Message, tel que l'appelant l'a demandé.
  final Widget child;

  /// Action, qui porte elle-même [actionPadding] : la marge se touche aussi.
  final Widget? action;

  static const EdgeInsets _padding = EdgeInsets.symmetric(
    horizontal: 14,
    vertical: 12,
  );

  static const EdgeInsets actionPadding = EdgeInsets.only(left: 10, right: 14);

  /// Au-delà, l'action passe sous le message : à côté, les mots longs seraient
  /// coupés sur un écran de 320.
  static const double _stackedScale = 1.5;

  /// Une ligne en police x3, marges comprises.
  static const double _minHeight = 70;

  /// Place au-dessus de ce que le message ne couvre jamais : sans cette borne,
  /// un long message en grande police sortirait par le haut de l'écran.
  static double _maxHeight(BuildContext context) {
    const statusBar = 47.0;
    const navigationBar = 48.0;
    const tabBar = 57.0;
    const diceButton = AppSpacing.diceButton + kFloatingActionButtonMargin;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    // Marge du message, pied fixe compris (`SnackBarFooterScope`).
    final margin = Theme.of(context).snackBarTheme.insetPadding?.bottom ?? 0;
    final bars = keyboard > 0
        ? keyboard + diceButton
        : navigationBar + tabBar + diceButton;
    return math.max(
      MediaQuery.sizeOf(context).height - statusBar - bars - margin,
      _minHeight,
    );
  }

  @override
  Widget build(BuildContext context) {
    final action = this.action;
    final stacked =
        action != null &&
        MediaQuery.textScalerOf(context).scale(12) / 12 > _stackedScale;

    final message = Padding(
      padding: _padding.copyWith(
        right: action == null || stacked ? null : 0,
        bottom: stacked ? 0 : null,
      ),
      // Trop long même ainsi : réduit plutôt que défilant, le message ne reste
      // que quelques secondes.
      child: LayoutBuilder(
        builder: (context, constraints) => FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.topLeft,
          child: SizedBox(width: constraints.maxWidth, child: child),
        ),
      ),
    );

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: _maxHeight(context)),
      child: switch (action) {
        null => message,
        _ when stacked => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(child: message),
            Align(alignment: Alignment.centerRight, child: action),
          ],
        ),
        _ => Row(
          children: [
            Expanded(child: message),
            action,
          ],
        ),
      },
    );
  }
}
