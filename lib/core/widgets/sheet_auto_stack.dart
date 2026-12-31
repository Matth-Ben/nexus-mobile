import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../theme/app_typography.dart';

/// Choisit entre les deux dispositions d'une ligne de la Fiche V3 : [builder]
/// reçoit `false` (tout sur une rangée) ou `true` (empilée, titre entier et
/// pastilles dessous). Ticket Project #7 #416.
///
/// Empilée :
/// - en grande police ([AppTypography.isStackedText]) ;
/// - ou quand le titre ne tient pas en entier et qu'il lui reste moins de
///   [minTitleWidth], agrandi comme la police (ligne chargée de pastilles sur un
///   petit écran). Au-delà, il s'ellipse, sauf avec [keepsTitleWhole] : la ligne
///   s'empile alors dès que le titre ne tient plus.
///
/// [builder] entoure le titre d'un [SheetAutoStackTitle] et chaque élément qui
/// partage sa rangée d'un [SheetAutoStackAside], **dans les deux dispositions** :
/// la place du titre est la largeur offerte moins leurs largeurs naturelles et
/// leurs écarts, jamais un nombre de pastilles.
///
/// Le choix ne dépend que de ces largeurs, jamais de la disposition précédente.
/// Il est fait pendant la mise en page, comme avec un `LayoutBuilder`, mais
/// [builder] a déjà été appelé avant elle : seule une ligne qui change de
/// disposition est reconstruite, et le widget accepte un parent qui demande des
/// dimensions intrinsèques (celles de la dernière disposition retenue).
class SheetAutoStack extends StatelessWidget {
  const SheetAutoStack({
    required this.builder,
    this.keepsTitleWhole = false,
    super.key,
  });

  /// Place minimale d'un titre coupé, à la taille de police ×1.
  static const double minTitleWidth = 80;

  final Widget Function(bool stacked) builder;

  /// `true` : jamais d'ellipse, le titre est ce qu'on cherche dans la liste.
  final bool keepsTitleWhole;

  @override
  Widget build(BuildContext context) => AppTypography.isStackedText(context)
      ? builder(true)
      : _WidthStack(
          minTitleWidth: keepsTitleWhole
              ? double.infinity
              : minTitleWidth * AppTypography.textScaleOf(context),
          builder: builder,
        );
}

/// Titre d'un [SheetAutoStack].
class SheetAutoStackTitle extends SingleChildRenderObjectWidget {
  const SheetAutoStackTitle({required Widget super.child, super.key});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderTitle();
}

/// Élément à côté du titre dans un [SheetAutoStack] : tuile, pastille, bouton.
class SheetAutoStackAside extends SingleChildRenderObjectWidget {
  const SheetAutoStackAside({
    required Widget super.child,
    this.gap = 0,
    super.key,
  });

  /// Écart entre cet élément et son voisin sur la rangée, non compris dans
  /// [child] (ce widget ne le dessine pas).
  final double gap;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderAside(gap);

  @override
  void updateRenderObject(
    BuildContext context,
    // ignore: library_private_types_in_public_api
    _RenderAside renderObject,
  ) => renderObject.gap = gap;
}

class _RenderTitle extends RenderProxyBox {}

class _RenderAside extends RenderProxyBox {
  _RenderAside(this._gap);

  double _gap;
  double get gap => _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }
}

/// Part de [SheetAutoStack] qui dépend de la largeur.
class _WidthStack extends StatefulWidget {
  const _WidthStack({required this.minTitleWidth, required this.builder});

  final double minTitleWidth;
  final Widget Function(bool stacked) builder;

  @override
  State<_WidthStack> createState() => _WidthStackState();
}

class _WidthStackState extends State<_WidthStack> {
  bool _stacked = false;

  /// Appelé pendant la mise en page : reconstruit tout de suite la ligne dans
  /// l'autre disposition, sans attendre l'image suivante (même procédé que les
  /// listes défilantes de Flutter).
  void _switchTo(bool stacked) {
    final element = context as Element;
    element.owner!.buildScope(
      element,
      () => setState(() => _stacked = stacked),
    );
  }

  @override
  Widget build(BuildContext context) => _WidthStackLayout(
    minTitleWidth: widget.minTitleWidth,
    stacked: _stacked,
    onSwitch: _switchTo,
    child: widget.builder(_stacked),
  );
}

class _WidthStackLayout extends SingleChildRenderObjectWidget {
  const _WidthStackLayout({
    required this.minTitleWidth,
    required this.stacked,
    required this.onSwitch,
    required Widget super.child,
  });

  final double minTitleWidth;
  final bool stacked;
  final ValueChanged<bool> onSwitch;

  @override
  _RenderWidthStack createRenderObject(BuildContext context) =>
      _RenderWidthStack(minTitleWidth, stacked, onSwitch);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderWidthStack renderObject,
  ) {
    renderObject
      ..minTitleWidth = minTitleWidth
      ..stacked = stacked;
  }
}

class _RenderWidthStack extends RenderProxyBox {
  _RenderWidthStack(this._minTitleWidth, this.stacked, this.onSwitch);

  final ValueChanged<bool> onSwitch;

  /// Disposition construite dans [child].
  bool stacked;

  double _minTitleWidth;
  set minTitleWidth(double value) {
    if (value == _minTitleWidth) return;
    _minTitleWidth = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    // Avant la mise en page, qui n'a donc lieu qu'une fois.
    if (_needsStack() != stacked) {
      invokeLayoutCallback((_) => onSwitch(!stacked));
    }
    super.performLayout();
  }

  /// Règle de [SheetAutoStack], d'après les seules largeurs naturelles : la
  /// même réponse dans les deux dispositions.
  bool _needsStack() {
    var room = constraints.maxWidth;
    _RenderTitle? title;
    _visitParts((part) {
      if (part is _RenderAside) room -= part.gap + _naturalWidthOf(part);
      if (part is _RenderTitle) title = part;
    });
    final titleBox = title;
    return titleBox != null &&
        room < _minTitleWidth &&
        _naturalWidthOf(titleBox) > room;
  }

  /// Largeur de [box] sans contrainte. Pas `getMaxIntrinsicWidth`, qui ignore
  /// les écarts d'un `Wrap`.
  static double _naturalWidthOf(RenderBox box) =>
      box.getDryLayout(const BoxConstraints()).width;

  /// Parcourt les [_RenderTitle] et [_RenderAside] de [child].
  void _visitParts(ValueChanged<RenderBox> onPart) {
    void visit(RenderObject node) {
      if (node is _RenderTitle || node is _RenderAside) {
        onPart(node as RenderBox);
      } else {
        node.visitChildren(visit);
      }
    }

    final child = this.child;
    if (child != null) visit(child);
  }
}
