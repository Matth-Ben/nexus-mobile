import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Bloc d'une [SheetSplitRow] qui garde sa largeur naturelle quand la place
/// manque.
enum SheetSplitPriority { start, end }

/// Deux blocs sur une rangée, [start] calé à gauche et [end] à droite,
/// centrés en hauteur (`justify-content:space-between; align-items:center`
/// des planches Fiche V3, ticket Project #7 #416). Avec [packed], [end] suit
/// [start] à [gap] au lieu d'être calé à droite (badge collé à un titre), et
/// la rangée se réduit à son contenu.
///
/// Les deux gardent leur largeur naturelle tant qu'ils tiennent avec [gap]
/// entre eux. Sinon :
/// - si [start] est prioritaire et qu'il suffit de le passer à la ligne, sans
///   couper son mot le plus long, pour que [end] tienne en entier, c'est ce
///   qui est fait (titre de carte et son lien en grande police) ;
/// - à défaut, le bloc [priority] garde sa largeur naturelle et l'autre prend
///   le reste, sans jamais descendre sous [minShare] de la largeur (ou sous sa
///   largeur naturelle si elle est plus petite) : un lien ou un titre reste
///   donc toujours visible, et la rangée ne déborde pas tant que ses blocs
///   acceptent d'être bornés (texte sur plusieurs lignes ou en ellipse).
///
/// Des `Flexible` dans un `Row` ne conviennent pas : ils bornent chaque bloc
/// à sa part même quand l'autre n'utilise pas la sienne.
///
/// De gauche à droite seulement (l'app n'existe qu'en français et en
/// anglais).
class SheetSplitRow extends MultiChildRenderObjectWidget {
  SheetSplitRow({
    required Widget start,
    required Widget end,
    this.gap = 8,
    this.priority = SheetSplitPriority.start,
    this.packed = false,
    super.key,
  }) : super(children: [start, end]);

  /// Part minimale de la largeur garantie au bloc non prioritaire.
  static const double minShare = 2 / 5;

  /// Écart minimal entre les deux blocs (écart exact si [packed]).
  final double gap;

  final SheetSplitPriority priority;

  /// `true` : blocs collés l'un à l'autre, calés à gauche.
  final bool packed;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSheetSplitRow(gap: gap, priority: priority, packed: packed);

  @override
  void updateRenderObject(
    BuildContext context,
    // ignore: library_private_types_in_public_api
    _RenderSheetSplitRow renderObject,
  ) {
    renderObject
      ..gap = gap
      ..priority = priority
      ..packed = packed;
  }
}

class _SplitParentData extends ContainerBoxParentData<RenderBox> {}

/// Mesure d'une [SheetSplitRow] : taille et contraintes de chaque bloc, et
/// taille de la rangée.
typedef _SplitLayout = ({
  Size start,
  Size end,
  BoxConstraints startConstraints,
  BoxConstraints endConstraints,
  Size self,
});

class _RenderSheetSplitRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _SplitParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _SplitParentData> {
  _RenderSheetSplitRow({
    required this._gap,
    required this._priority,
    required this._packed,
  });

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  SheetSplitPriority _priority;
  set priority(SheetSplitPriority value) {
    if (value == _priority) return;
    _priority = value;
    markNeedsLayout();
  }

  bool _packed;
  set packed(bool value) {
    if (value == _packed) return;
    _packed = value;
    markNeedsLayout();
  }

  RenderBox get _start => firstChild!;
  RenderBox get _end => lastChild!;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _SplitParentData) {
      child.parentData = _SplitParentData();
    }
  }

  /// Mesure les deux blocs avec [layoutChild].
  _SplitLayout _measure(BoxConstraints constraints, ChildLayouter layoutChild) {
    final available = math.max(0.0, constraints.maxWidth - _gap);
    BoxConstraints upTo(double maxWidth) =>
        BoxConstraints(maxWidth: maxWidth, maxHeight: constraints.maxHeight);

    var startConstraints = upTo(available);
    var endConstraints = startConstraints;
    var start = layoutChild(_start, startConstraints);
    var end = layoutChild(_end, endConstraints);
    if (start.width + end.width > available) {
      final floor = available * SheetSplitRow.minShare;
      final double startWidth;
      if (_priority == SheetSplitPriority.start) {
        // Largeur du mot le plus long de `start`.
        final longestWord = _start.getMinIntrinsicWidth(double.infinity);
        final endWidth = longestWord + end.width <= available
            ? end.width
            : math.max(available - start.width, math.min(end.width, floor));
        startWidth = available - endWidth;
      } else {
        startWidth = math.max(
          available - end.width,
          math.min(start.width, floor),
        );
      }
      startConstraints = upTo(startWidth);
      endConstraints = upTo(available - startWidth);
      start = layoutChild(_start, startConstraints);
      end = layoutChild(_end, endConstraints);
    }

    final width = constraints.hasBoundedWidth && !_packed
        ? constraints.maxWidth
        : start.width + _gap + end.width;
    final height = math.max(start.height, end.height);
    return (
      start: start,
      end: end,
      startConstraints: startConstraints,
      endConstraints: endConstraints,
      self: constraints.constrain(Size(width, height)),
    );
  }

  /// Centre un bloc de hauteur [childHeight] dans la rangée.
  static double _top(Size self, double childHeight) =>
      (self.height - childHeight) / 2;

  @override
  void performLayout() {
    final (:start, :end, startConstraints: _, endConstraints: _, :self) =
        _measure(constraints, ChildLayoutHelper.layoutChild);
    size = self;
    (_start.parentData! as _SplitParentData).offset = Offset(
      0,
      _top(self, start.height),
    );
    (_end.parentData! as _SplitParentData).offset = Offset(
      _packed ? start.width + _gap : self.width - end.width,
      _top(self, end.height),
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _measure(constraints, ChildLayoutHelper.dryLayoutChild).self;

  /// Même règle que [computeDistanceToActualBaseline] : la ligne de base la
  /// plus haute des deux blocs.
  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final layout = _measure(constraints, ChildLayoutHelper.dryLayoutChild);
    final start = BaselineOffset(
      _start.getDryBaseline(layout.startConstraints, baseline),
    );
    final end = BaselineOffset(
      _end.getDryBaseline(layout.endConstraints, baseline),
    );
    return (start + _top(layout.self, layout.start.height))
        .minOf(end + _top(layout.self, layout.end.height))
        .offset;
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _start.getMinIntrinsicWidth(height) +
      _gap +
      _end.getMinIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _start.getMaxIntrinsicWidth(height) +
      _gap +
      _end.getMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToHighestActualBaseline(baseline);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
