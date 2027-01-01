import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'size_reporter.dart';

/// Pied fixe placé dans le corps d'un `Scaffold`, qui ne le connaît pas et
/// poserait ses messages dessus : ils passent au-dessus
/// (`MainActionsRapides.dc.html:104-122`, ticket Project #7 #419). Sans effet
/// visuel.
///
/// Ne vaut que pour ce `Scaffold`, jamais pour une fenêtre ouverte depuis la
/// page. Inutile pour une barre d'onglets ou un bouton flottant, que le
/// `Scaffold` place lui-même.
class SnackBarFooter extends StatefulWidget {
  const SnackBarFooter({
    required this.child,
    this.maxHeight = double.infinity,
    super.key,
  });

  final Widget child;

  /// Plus haut, il défile avec la page (`FooterScrollView`) : rien à réserver.
  final double maxHeight;

  static final _heights = Expando<_FooterHeight>();

  static _FooterHeight _heightIn(ScaffoldState page) =>
      _heights[page] ??= _FooterHeight();

  /// Hauteur à laisser sous les messages de [page], hors barre de navigation.
  static ValueListenable<double> heightIn(ScaffoldState page) =>
      _heightIn(page);

  @override
  State<SnackBarFooter> createState() => _SnackBarFooterState();
}

class _FooterHeight extends ValueNotifier<double> {
  _FooterHeight() : super(0);

  /// Dernier pied à avoir donné sa hauteur : pendant un fondu, l'ancien part
  /// après que le nouveau a donné la sienne.
  State<SnackBarFooter>? footer;
}

class _SnackBarFooterState extends State<SnackBarFooter> {
  late final _FooterHeight _height;

  @override
  void initState() {
    super.initState();
    _height = SnackBarFooter._heightIn(Scaffold.of(context));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (identical(_height.footer, this)) _height.value = 0;
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Le `Scaffold` compte déjà la barre de navigation.
    final navigationBar = MediaQuery.paddingOf(context).bottom;
    final maxHeight = widget.maxHeight;
    return SizeReporter(
      onSize: (size) {
        if (!mounted) return;
        _height
          ..footer = this
          ..value = size.height > maxHeight ? 0 : size.height - navigationBar;
      },
      child: widget.child,
    );
  }
}
