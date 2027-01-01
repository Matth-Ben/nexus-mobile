import 'package:flutter/material.dart';

import 'size_reporter.dart';

/// Page dont le pied fixe est dans le corps du `Scaffold` [child] : celui-ci ne
/// le connaît pas et poserait ses messages dessus. Ils passent au-dessus
/// (`MainActionsRapides.dc.html:104-122`, ticket Project #7 #419).
///
/// Le pied se déclare avec [SnackBarFooter]. Inutile pour une barre d'onglets
/// ou un bouton flottant, que le `Scaffold` place lui-même.
class SnackBarFooterScope extends StatefulWidget {
  const SnackBarFooterScope({required this.child, super.key});

  final Widget child;

  @override
  State<SnackBarFooterScope> createState() => _SnackBarFooterScopeState();
}

class _SnackBarFooterScopeState extends State<SnackBarFooterScope> {
  /// Pied affiché : en changeant d'étape, le nouveau peut se déclarer avant que
  /// l'ancien ne se retire.
  Object? _footer;
  double _height = 0;

  void _report(Object footer, double height) {
    if (!mounted) return;
    _footer = footer;
    if (height != _height) setState(() => _height = height);
  }

  void _remove(Object footer) {
    if (mounted && identical(footer, _footer)) _report(footer, 0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final snackBar = theme.snackBarTheme;
    final margin = snackBar.insetPadding ?? EdgeInsets.zero;
    return _Scope(
      state: this,
      child: Theme(
        data: _height == 0
            ? theme
            : theme.copyWith(
                snackBarTheme: snackBar.copyWith(
                  insetPadding: margin.copyWith(
                    bottom: margin.bottom + _height,
                  ),
                ),
              ),
        child: widget.child,
      ),
    );
  }
}

class _Scope extends InheritedWidget {
  const _Scope({required this.state, required super.child});

  final _SnackBarFooterScopeState state;

  @override
  bool updateShouldNotify(_Scope oldWidget) => state != oldWidget.state;
}

/// Pied fixe de la page : sa hauteur, hors barre de navigation, est transmise
/// au [SnackBarFooterScope]. Sans effet visuel.
class SnackBarFooter extends StatefulWidget {
  const SnackBarFooter({required this.child, super.key});

  final Widget child;

  @override
  State<SnackBarFooter> createState() => _SnackBarFooterState();
}

class _SnackBarFooterState extends State<SnackBarFooter> {
  _SnackBarFooterScopeState? _scope;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scope = context.dependOnInheritedWidgetOfExactType<_Scope>()?.state;
  }

  @override
  void dispose() {
    final scope = _scope;
    WidgetsBinding.instance.addPostFrameCallback((_) => scope?._remove(this));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Le `Scaffold` compte déjà la barre de navigation.
    final navigationBar = MediaQuery.paddingOf(context).bottom;
    return SizeReporter(
      onSize: (size) {
        if (mounted) _scope?._report(this, size.height - navigationBar);
      },
      child: widget.child,
    );
  }
}
