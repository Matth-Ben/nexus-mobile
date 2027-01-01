import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../theme/app_spacing.dart';
import 'snack_bar_body.dart';
import 'snack_bar_footer.dart';

/// `ScaffoldMessenger` de l'app qui expose la `SnackBar` en cours
/// ([SnackBarAwareScaffoldMessengerState.currentSnackBar]) : les signaux
/// flottants posés au-dessus du navigateur (`CombatCallout`) se placent
/// au-dessus d'elle au lieu de la couvrir (revue visuelle du 24/11/2026 :
/// « Annuler » toujours touchable).
///
/// Placé dans `MaterialApp.router(builder: ...)` avec la clé globale de
/// l'app (`scaffoldMessengerKeyProvider`) : c'est le messager le plus proche
/// de toutes les pages, donc celui auquel les `Scaffold` s'inscrivent et que
/// `ScaffoldMessenger.of(context)` renvoie. Chaque message y reçoit les marges
/// de la planche ([SnackBarBody]) et sa place au-dessus du pied de la page
/// ([SnackBarFooter]), sans que les appels s'en occupent.
class SnackBarAwareScaffoldMessenger extends ScaffoldMessenger {
  const SnackBarAwareScaffoldMessenger({required super.child, super.key});

  @override
  ScaffoldMessengerState createState() => SnackBarAwareScaffoldMessengerState();
}

class SnackBarAwareScaffoldMessengerState extends ScaffoldMessengerState {
  /// File des `SnackBar` demandées, dans l'ordre : la première est affichée.
  final List<SnackBar> _queue = [];

  /// `SnackBar` affichée (ou en train d'apparaître ou de disparaître),
  /// `null` sans `SnackBar`.
  final ValueNotifier<SnackBar?> currentSnackBar = ValueNotifier(null);

  @override
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showSnackBar(
    SnackBar snackBar, {
    AnimationStyle? snackBarAnimationStyle,
  }) {
    final controller = super.showSnackBar(
      _PlacedSnackBar(snackBar),
      snackBarAnimationStyle: snackBarAnimationStyle,
    );
    _queue.add(snackBar);
    _publish();
    unawaited(
      controller.closed.whenComplete(() {
        _queue.remove(snackBar);
        if (mounted) _publish();
      }),
    );
    return controller;
  }

  @override
  void clearSnackBars() {
    super.clearSnackBars();
    // Les `SnackBar` en attente sont retirées sans être fermées : seule la
    // courante reste (et se ferme normalement).
    if (_queue.length > 1) _queue.removeRange(1, _queue.length);
    _publish();
  }

  void _publish() {
    currentSnackBar.value = _queue.isEmpty ? null : _queue.first;
  }

  @override
  void dispose() {
    currentSnackBar.dispose();
    super.dispose();
  }
}

/// [request] posé dans chaque page qui l'affiche : au-dessus de son pied fixe,
/// dans la place qui lui reste. Les champs transmis à la classe mère sont ceux
/// que lisent le messager et le `Scaffold`.
class _PlacedSnackBar extends SnackBar {
  _PlacedSnackBar(this.request, {super.animation, Key? key})
    : super(
        key: key ?? request.key,
        content: request.content,
        width: request.width,
        behavior: request.behavior,
        duration: request.duration,
        persist: request.persist,
      );

  final SnackBar request;

  @override
  SnackBar withAnimation(Animation<double> newAnimation, {Key? fallbackKey}) =>
      _PlacedSnackBar(
        request,
        animation: newAnimation,
        key: request.key ?? fallbackKey,
      );

  @override
  State<SnackBar> createState() => _PlacedSnackBarState();
}

class _PlacedSnackBarState extends State<_PlacedSnackBar> {
  /// Barre d'onglets, sans la barre de navigation.
  static const double _tabBar = 57;

  static const double _diceButton =
      AppSpacing.diceButton + kFloatingActionButtonMargin;

  /// Une ligne en police x3, marges comprises.
  static const double _minHeight = 70;

  @override
  Widget build(BuildContext context) {
    final page = Scaffold.of(context);
    final margin = SnackBarTheme.of(context).insetPadding ?? EdgeInsets.zero;

    // Ce que le message ne couvre jamais : barre d'état, puis clavier ou barres
    // du bas, bouton du dé. Lu sur la page : le `Scaffold` retire ces barres des
    // marges du message.
    final bars = MediaQuery.viewPaddingOf(page.context);
    final tabBar = page.widget.bottomNavigationBar == null ? 0 : _tabBar;
    // `of` et non `viewInsetsOf` : recalculé aussi quand la barre d'onglets
    // apparaît, à la fin du chargement de la page.
    final keyboard = MediaQuery.of(context).viewInsets.bottom;
    final taken =
        bars.top +
        math.max(keyboard, bars.bottom + tabBar) +
        (page.hasFloatingActionButton ? _diceButton : 0) +
        margin.vertical;

    return ValueListenableBuilder(
      valueListenable: SnackBarFooter.heightIn(page),
      // Autour du message, pas dans sa marge : ni le glissement qui le ferme, ni
      // son nœud d'accessibilité ne s'étendent au pied.
      builder: (context, footer, _) => Padding(
        padding: EdgeInsets.only(bottom: footer),
        child: LayoutBuilder(
          builder: (context, constraints) =>
              _snackBar(math.max(constraints.maxHeight - taken, _minHeight)),
        ),
      ),
    );
  }

  /// Copie de la demande (mêmes champs que `SnackBar.withAnimation`) au contenu
  /// posé dans un [SnackBarBody].
  SnackBar _snackBar(double maxHeight) {
    final request = widget.request;
    final content = request.content;
    return SnackBar(
      content: SnackBarBody(
        action: content is SnackBarBody ? content.action : null,
        maxHeight: maxHeight,
        child: _messageOf(request),
      ),
      backgroundColor: request.backgroundColor,
      elevation: request.elevation,
      margin: request.margin,
      padding: request.padding ?? EdgeInsets.zero,
      width: request.width,
      shape: request.shape,
      hitTestBehavior: request.hitTestBehavior,
      behavior: request.behavior,
      action: request.action,
      actionOverflowThreshold: request.actionOverflowThreshold,
      showCloseIcon: request.showCloseIcon,
      closeIconColor: request.closeIconColor,
      duration: request.duration,
      persist: request.persist,
      animation: widget.animation,
      onVisible: request.onVisible,
      dismissDirection: request.dismissDirection,
      clipBehavior: request.clipBehavior,
    );
  }
}

/// Message de [snackBar], sans le [SnackBarBody] qui l'entoure.
Widget _messageOf(SnackBar snackBar) => switch (snackBar.content) {
  SnackBarBody(:final child) => child,
  final content => content,
};

/// Haut (coordonnée globale) de l'emprise **finale** de [snackBar] dans la
/// page [scope] (`ModalRoute.subtreeContext` de la page affichée), `null` si
/// elle n'y est pas (encore) disposée.
///
/// Le `Scaffold` affiche une copie de la `SnackBar` demandée
/// (`SnackBar.withAnimation`), au-dessus du pied de la page : elle est reconnue
/// à son message, transmis tel quel.
///
/// L'entrée d'une `SnackBar` anime une hauteur partielle ancrée en bas
/// (`Align(heightFactor)`) : la hauteur pleine est lue sur l'enfant de cet
/// `Align`, pour que le signal se pose d'emblée à sa place définitive.
double? snackBarTopIn(BuildContext scope, SnackBar snackBar) {
  Element? found;
  void visit(Element element) {
    if (found != null) return;
    final widget = element.widget;
    if (widget is SnackBar &&
        widget is! _PlacedSnackBar &&
        identical(_messageOf(widget), _messageOf(snackBar))) {
      found = element;
      return;
    }
    element.visitChildElements(visit);
  }

  scope.visitChildElements(visit);
  final box = found?.renderObject;
  if (box is! RenderBox || !box.attached || !box.hasSize) return null;
  final bottom = box.localToGlobal(Offset(0, box.size.height)).dy;
  return bottom - (_fullHeightBelow(box) ?? box.size.height);
}

/// Hauteur de l'enfant du premier `Align` (animation d'entrée) sous [box].
double? _fullHeightBelow(RenderBox box) {
  RenderObject? node = box;
  for (var depth = 0; depth < 16 && node != null; depth++) {
    if (node is RenderPositionedBox) {
      final child = node.child;
      return child != null && child.hasSize ? child.size.height : null;
    }
    node = node is RenderObjectWithChildMixin ? node.child : null;
  }
  return null;
}
