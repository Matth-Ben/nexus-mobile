import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'snack_bar_footer.dart';

/// Contenu défilant au-dessus d'un pied fixe (ticket Project #7 #417).
///
/// Le pied reste fixe tant qu'il laisse au moins [minVisibleContent] au contenu,
/// ou que tout tient sans défiler. En dessous (clavier ouvert, très grande
/// police), contenu et pied défilent ensemble, depuis le haut : un pied fixe ne
/// laisserait rien à lire, ou sortirait de l'écran. Une barre de défilement
/// signale alors que les boutons sont plus bas (ticket Project #7 #418).
///
/// La structure est la même dans les deux cas : un champ garde sa saisie et son
/// focus quand l'ouverture du clavier fait passer de l'un à l'autre.
///
/// [content] et [footer] portent leurs propres marges.
class FooterScrollView extends StatelessWidget {
  const FooterScrollView({
    required this.content,
    required this.footer,
    this.showScrollbar = false,
    this.raisesSnackBars = false,
    super.key,
  });

  static const double minVisibleContent = 96;

  final Widget content;
  final Widget footer;

  /// Barre aussi sous un pied fixe, dès que le contenu dépasse. Les fenêtres
  /// basses n'en montrent pas.
  final bool showScrollbar;

  /// Dans une page : ses messages passent au-dessus du pied tant qu'il est fixe
  /// ([SnackBarFooter]).
  final bool raisesSnackBars;

  /// Au-delà, le pied défile avec le contenu.
  static double _maxFooterHeight(BoxConstraints viewport) =>
      viewport.maxHeight - minVisibleContent;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => _ScrollArea(
      // Rien à défiler ici, donc aucune barre, tant que le pied est fixe.
      showScrollbar: true,
      child: _FooterLayout(
        viewport: constraints,
        content: _ScrollArea(showScrollbar: showScrollbar, child: content),
        footer: raisesSnackBars
            ? SnackBarFooter(
                maxHeight: _maxFooterHeight(constraints),
                child: footer,
              )
            : footer,
      ),
    ),
  );
}

class _ScrollArea extends StatefulWidget {
  const _ScrollArea({required this.showScrollbar, required this.child});

  final bool showScrollbar;
  final Widget child;

  @override
  State<_ScrollArea> createState() => _ScrollAreaState();
}

class _ScrollAreaState extends State<_ScrollArea> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scrollView = SingleChildScrollView(
      controller: _controller,
      child: widget.child,
    );
    if (!widget.showScrollbar) return scrollView;
    return RawScrollbar(
      controller: _controller,
      thumbVisibility: true,
      // Repère seulement : ne prend aucun appui aux boutons qu'il longe.
      interactive: false,
      padding: EdgeInsets.zero,
      crossAxisMargin: AppSpacing.xs,
      thickness: AppSpacing.xs,
      radius: const Radius.circular(AppRadius.sm),
      thumbColor: AppColors.woodLight,
      child: scrollView,
    );
  }
}

/// Place le pied sous le contenu et borne la hauteur de ce dernier : la hauteur
/// du pied n'est connue qu'une fois mesuré, d'où un objet de rendu.
class _FooterLayout extends MultiChildRenderObjectWidget {
  _FooterLayout({
    required this.viewport,
    required Widget content,
    required Widget footer,
  }) : super(children: [content, footer]);

  /// Place offerte à l'ensemble, hors défilement.
  final BoxConstraints viewport;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFooterLayout(viewport);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderFooterLayout renderObject,
  ) => renderObject.viewport = viewport;
}

class _FooterLayoutParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderFooterLayout extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _FooterLayoutParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _FooterLayoutParentData> {
  _RenderFooterLayout(this._viewport);

  BoxConstraints _viewport;
  set viewport(BoxConstraints value) {
    if (value == _viewport) return;
    _viewport = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _FooterLayoutParentData) {
      child.parentData = _FooterLayoutParentData();
    }
  }

  @override
  void performLayout() {
    final content = firstChild!;
    final footer = lastChild!;
    final width = constraints.maxWidth;

    footer.layout(BoxConstraints.tightFor(width: width), parentUsesSize: true);
    final footerHeight = footer.size.height;
    final pinned = footerHeight <= FooterScrollView._maxFooterHeight(_viewport);
    content.layout(
      BoxConstraints(
        minWidth: width,
        maxWidth: width,
        minHeight: math.max(0, _viewport.minHeight - footerHeight),
        maxHeight: pinned
            ? _viewport.maxHeight - footerHeight
            : double.infinity,
      ),
      parentUsesSize: true,
    );
    (footer.parentData! as _FooterLayoutParentData).offset = Offset(
      0,
      content.size.height,
    );
    size = Size(width, content.size.height + footerHeight);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}
