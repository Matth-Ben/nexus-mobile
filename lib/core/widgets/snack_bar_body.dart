import 'package:flutter/material.dart';

/// Contenu d'un message de l'app (`MainActionsRapides.dc.html:104-108`, ticket
/// Project #7 #419) : marges de 12 et 14, que `SnackBarThemeData` ne sait pas
/// régler. Son `SnackBar` est sans marge interne.
///
/// Posé par `SnackBarAwareScaffoldMessenger` autour de chaque message, et par
/// `showUndoSnackBar` avec son [action].
class SnackBarBody extends StatelessWidget {
  const SnackBarBody({
    required this.child,
    this.action,
    this.maxHeight = double.infinity,
    super.key,
  });

  /// Message, tel que l'appelant l'a demandé.
  final Widget child;

  /// Action, qui porte elle-même [actionPadding] : la marge se touche aussi.
  final Widget? action;

  /// Place libre, calculée par le messager de l'app : au-delà, le message est
  /// réduit.
  final double maxHeight;

  static const EdgeInsets _padding = EdgeInsets.symmetric(
    horizontal: 14,
    vertical: 12,
  );

  static const EdgeInsets actionPadding = EdgeInsets.only(left: 10, right: 14);

  /// Au-delà, l'action passe sous le message : à côté, les mots longs seraient
  /// coupés sur un écran de 320.
  static const double _stackedScale = 1.5;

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
      constraints: BoxConstraints(maxHeight: maxHeight),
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
