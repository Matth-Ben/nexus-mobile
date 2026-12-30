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
/// la rangée se réduit à son contenu. Avec [alignBaselines], deux textes de
/// tailles différentes partagent leur ligne de base au lieu d'être centrés.
///
/// Les deux gardent leur largeur naturelle tant qu'ils tiennent avec [gap]
/// entre eux. Sinon :
/// - si [start] est prioritaire et qu'il suffit de le passer à la ligne, sans
///   couper son mot le plus long, pour que [end] tienne en entier, c'est ce
///   qui est fait (titre de carte et son lien en grande police) ;
/// - à défaut, si [start] est prioritaire et [wrapGap] fourni, [end] passe sous
///   [start], toujours calé à droite ;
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
    this.alignBaselines = false,
    this.wrapGap,
    super.key,
  }) : super(children: [start, end]);

  /// Part minimale de la largeur garantie au bloc non prioritaire.
  static const double minShare = 2 / 5;

  /// Écart minimal entre les deux blocs (écart exact si [packed]).
  final double gap;

  final SheetSplitPriority priority;

  /// `true` : blocs collés l'un à l'autre, calés à gauche.
  final bool packed;

  /// `true` : lignes de base (premières lignes) alignées. Un bloc sans ligne de
  /// base est posé sur celle de l'autre.
  final bool alignBaselines;

  /// Écart vertical quand [end] passe sous [start], `null` : il n'y passe
  /// jamais.
  final double? wrapGap;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderSheetSplitRow(
    gap: gap,
    priority: priority,
    packed: packed,
    alignBaselines: alignBaselines,
    wrapGap: wrapGap,
  );

  @override
  void updateRenderObject(
    BuildContext context,
    // ignore: library_private_types_in_public_api
    _RenderSheetSplitRow renderObject,
  ) {
    renderObject
      ..gap = gap
      ..priority = priority
      ..packed = packed
      ..alignBaselines = alignBaselines
      ..wrapGap = wrapGap;
  }
}

class _SplitParentData extends ContainerBoxParentData<RenderBox> {}

/// Mesure d'une [SheetSplitRow] : taille, haut et contraintes de chaque bloc,
/// et taille de la rangée.
typedef _SplitLayout = ({
  Size start,
  Size end,
  double startTop,
  double endTop,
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
    required this._alignBaselines,
    required this._wrapGap,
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

  bool _alignBaselines;
  set alignBaselines(bool value) {
    if (value == _alignBaselines) return;
    _alignBaselines = value;
    markNeedsLayout();
  }

  double? _wrapGap;
  set wrapGap(double? value) {
    if (value == _wrapGap) return;
    _wrapGap = value;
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

  /// Mesure les deux blocs avec [layoutChild] et [baselineOf].
  _SplitLayout _measure(
    BoxConstraints constraints,
    ChildLayouter layoutChild,
    ChildBaselineGetter baselineOf,
  ) {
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
        final wrapGap = _wrapGap;
        if (wrapGap != null && longestWord + end.width > available) {
          return _measureWrapped(constraints, layoutChild, wrapGap);
        }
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
    // Hauts de chaque bloc dans leur hauteur commune.
    var startTop = 0.0;
    var endTop = 0.0;
    if (_alignBaselines) {
      const alphabetic = TextBaseline.alphabetic;
      final shift =
          (baselineOf(_start, startConstraints, alphabetic) ?? start.height) -
          (baselineOf(_end, endConstraints, alphabetic) ?? end.height);
      startTop = math.max(0, -shift);
      endTop = math.max(0, shift);
    } else {
      startTop = math.max(0, (end.height - start.height) / 2);
      endTop = math.max(0, (start.height - end.height) / 2);
    }
    final height = math.max(startTop + start.height, endTop + end.height);
    final self = constraints.constrain(Size(width, height));
    // Rangée plus haute que son contenu : le tout reste centré.
    final inset = (self.height - height) / 2;
    return (
      start: start,
      end: end,
      startTop: startTop + inset,
      endTop: endTop + inset,
      startConstraints: startConstraints,
      endConstraints: endConstraints,
      self: self,
    );
  }

  /// [SheetSplitRow.end] sous [SheetSplitRow.start], chacun sur toute la
  /// largeur.
  _SplitLayout _measureWrapped(
    BoxConstraints constraints,
    ChildLayouter layoutChild,
    double wrapGap,
  ) {
    final full = BoxConstraints(maxWidth: constraints.maxWidth);
    final start = layoutChild(_start, full);
    final end = layoutChild(_end, full);
    final endTop = start.height + wrapGap;
    return (
      start: start,
      end: end,
      startTop: 0,
      endTop: endTop,
      startConstraints: full,
      endConstraints: full,
      self: constraints.constrain(
        Size(constraints.maxWidth, endTop + end.height),
      ),
    );
  }

  @override
  void performLayout() {
    final layout = _measure(
      constraints,
      ChildLayoutHelper.layoutChild,
      ChildLayoutHelper.getBaseline,
    );
    size = layout.self;
    (_start.parentData! as _SplitParentData).offset = Offset(
      0,
      layout.startTop,
    );
    (_end.parentData! as _SplitParentData).offset = Offset(
      _packed ? layout.start.width + _gap : size.width - layout.end.width,
      layout.endTop,
    );
  }

  _SplitLayout _measureDry(BoxConstraints constraints) => _measure(
    constraints,
    ChildLayoutHelper.dryLayoutChild,
    ChildLayoutHelper.getDryBaseline,
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _measureDry(constraints).self;

  /// Même règle que [computeDistanceToActualBaseline] : la ligne de base la
  /// plus haute des deux blocs.
  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final layout = _measureDry(constraints);
    final start = BaselineOffset(
      _start.getDryBaseline(layout.startConstraints, baseline),
    );
    final end = BaselineOffset(
      _end.getDryBaseline(layout.endConstraints, baseline),
    );
    return (start + layout.startTop).minOf(end + layout.endTop).offset;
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
