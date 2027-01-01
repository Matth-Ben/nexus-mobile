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

  static final _heights = Expando<ValueNotifier<double>>();

  /// Hauteur à laisser sous les messages de [page], hors barre de navigation.
  static ValueNotifier<double> heightIn(ScaffoldState page) =>
      _heights[page] ??= ValueNotifier(0);

  @override
  State<SnackBarFooter> createState() => _SnackBarFooterState();
}

class _SnackBarFooterState extends State<SnackBarFooter> {
  late final ValueNotifier<double> _height;

  @override
  void initState() {
    super.initState();
    _height = SnackBarFooter.heightIn(Scaffold.of(context));
  }

  /// Avant la mise en page, donc avant que le pied qui le remplace (étape
  /// suivante) ne donne sa hauteur.
  @override
  void deactivate() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _height.value = 0);
    super.deactivate();
  }

  @override
  Widget build(BuildContext context) {
    // Le `Scaffold` compte déjà la barre de navigation.
    final navigationBar = MediaQuery.paddingOf(context).bottom;
    final maxHeight = widget.maxHeight;
    return SizeReporter(
      onSize: (size) {
        if (!mounted) return;
        _height.value = size.height > maxHeight
            ? 0
            : size.height - navigationBar;
      },
      child: widget.child,
    );
  }
}
