import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'system_bars.dart';

/// Bois d'un en-tête : fond jusque sous la barre d'état et trait de
/// [traitHeight] en bas (`V3Perso.dc.html:20`, `box-shadow:0 3px 0 #3e2415`,
/// ticket Project #7 #419). Commun à `WoodBackHeader` et aux bandeaux de
/// l'assistant de création, de « Rejoindre » et de l'import XML.
///
/// À placer en tête d'une [WoodHeaderColumn], qui fait passer le contenu de la
/// page sous le trait.
class WoodHeaderSurface extends StatelessWidget {
  const WoodHeaderSurface({
    required this.child,
    this.extendUnderTrait = false,
    super.key,
  });

  static const double traitHeight = AppBorders.cardEmphasis;

  final Widget child;

  /// `true` : [child] descend jusqu'au bas du trait, à lui d'en écarter ses
  /// dessins (zones de toucher de `WoodBackHeader`). `false` : il s'arrête
  /// au-dessus.
  final bool extendUnderTrait;

  @override
  Widget build(BuildContext context) {
    return SystemBars.onDark(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.woodMedium,
          border: Border(
            bottom: BorderSide(color: AppColors.woodDark, width: traitHeight),
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: extendUnderTrait
              ? child
              : Padding(
                  padding: const EdgeInsets.only(bottom: traitHeight),
                  child: child,
                ),
        ),
      ),
    );
  }
}

/// `Column` d'une page à en-tête bois : le premier de [children] est l'en-tête
/// ([WoodHeaderSurface]), peint par-dessus la suite.
///
/// La suite commence sous le bois et non sous le trait : comme dans les
/// planches, où le trait est une ombre, une marge haute se compte depuis le
/// bois et le contenu qui défile passe sous le trait.
class WoodHeaderColumn extends StatelessWidget {
  const WoodHeaderColumn({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    // L'en-tête recouvre la suite de quelques dp : sans ordre explicite, un
    // lecteur d'écran pourrait lire un bandeau avant les icônes de l'en-tête.
    Widget part(_WoodHeaderPart id, Widget child) => LayoutId(
      id: id,
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        sortKey: OrdinalSortKey(id.readingOrder),
        child: child,
      ),
    );

    return CustomMultiChildLayout(
      delegate: _WoodHeaderLayout(),
      children: [
        part(_WoodHeaderPart.page, Column(children: children.sublist(1))),
        part(_WoodHeaderPart.header, children.first),
      ],
    );
  }
}

enum _WoodHeaderPart {
  header(0),
  page(1);

  const _WoodHeaderPart(this.readingOrder);

  final double readingOrder;
}

class _WoodHeaderLayout extends MultiChildLayoutDelegate {
  @override
  void performLayout(Size size) {
    // Hauteur libre, comme dans une `Column` : l'en-tête prend la sienne.
    final header = layoutChild(
      _WoodHeaderPart.header,
      BoxConstraints.tightFor(width: size.width),
    );
    final top = header.height - WoodHeaderSurface.traitHeight;
    layoutChild(
      _WoodHeaderPart.page,
      BoxConstraints.tightFor(
        width: size.width,
        height: math.max(0, size.height - top),
      ),
    );
    positionChild(_WoodHeaderPart.page, Offset(0, top));
  }

  @override
  bool shouldRelayout(_WoodHeaderLayout oldDelegate) => false;
}
