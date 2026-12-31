import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'footer_scroll_view.dart';

/// Zone posée en tête d'une liste (recherche et compteur d'une fenêtre, ticket
/// Project #7 #418) : elle reste en haut tant qu'elle laisse au moins
/// [FooterScrollView.minVisibleContent] à la liste. En dessous (clavier ouvert,
/// très grande police), elle défile avec elle.
///
/// La structure est la même dans les deux cas : un champ garde sa saisie et son
/// focus quand l'ouverture du clavier fait passer de l'un à l'autre.
///
/// Premier sliver de la vue. La liste passe dessous : [child] doit être opaque.
class FixedZoneSliver extends StatelessWidget {
  const FixedZoneSliver({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => _FixedZone(
    // Un seul nœud, que l'objet de rendu peut sortir de la zone défilante.
    child: Semantics(container: true, explicitChildNodes: true, child: child),
  );
}

class _FixedZone extends SingleChildRenderObjectWidget {
  const _FixedZone({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderFixedZone();
}

class _RenderFixedZone extends RenderSliverSingleBoxAdapter {
  bool _isFixed = false;

  @override
  double childMainAxisPosition(RenderBox child) =>
      _isFixed ? 0 : super.childMainAxisPosition(child);

  @override
  void performLayout() {
    final child = this.child!
      ..layout(constraints.asBoxConstraints(), parentUsesSize: true);
    final extent = child.size.height;
    _isFixed =
        constraints.viewportMainAxisExtent - extent >=
        FooterScrollView.minVisibleContent;

    // Part que la liste n'a pas encore recouverte en défilant.
    final uncovered = calculatePaintOffset(constraints, from: 0, to: extent);
    // Négatif quand la liste rebondit au-delà du haut : la zone n'y suit pas.
    final overlap = _isFixed ? constraints.overlap : 0.0;
    geometry = SliverGeometry(
      scrollExtent: extent,
      paintOrigin: overlap,
      paintExtent: _isFixed
          ? math.min(extent, constraints.remainingPaintExtent - overlap)
          : uncovered,
      layoutExtent: uncovered,
      maxPaintExtent: extent,
      maxScrollObstructionExtent: _isFixed ? extent : 0,
      cacheExtent: calculateCacheOffset(constraints, from: 0, to: extent),
      hasVisualOverflow: true,
    );
    (child.parentData! as SliverPhysicalParentData).paintOffset = Offset(
      0,
      _isFixed ? 0 : -constraints.scrollOffset,
    );
  }

  /// Fixe, la zone se voit déjà. Sans ceci, toucher le champ ramènerait la
  /// liste en haut : Flutter veut montrer le curseur avec une marge au-dessus.
  @override
  void showOnScreen({
    RenderObject? descendant,
    Rect? rect,
    Duration duration = Duration.zero,
    Curve curve = Curves.ease,
  }) {
    if (_isFixed) return;
    super.showOnScreen(
      descendant: descendant,
      rect: rect,
      duration: duration,
      curve: curve,
    );
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    if (_isFixed && constraints.scrollOffset > 0) {
      config.addTagForChildren(RenderViewport.excludeFromScrolling);
    }
  }
}
