import 'package:flutter/material.dart';

/// Glyphes dessinés des planches Fiche V3 (ticket Project #7 #416,
/// `V3Perso.dc.html:165-182`, `V3Sac.dc.html`), dans un carré de 24×24.
enum SheetGlyph {
  /// Arme de corps à corps.
  hammer,

  /// Arme à distance.
  crossbow,

  /// Armure.
  tunic,
  shield,

  /// Consommable.
  potion,
  tool,

  /// Équipement général.
  bag,

  /// Changement de set d'armes.
  swap,
  search,
  plus,
}

/// [SheetGlyph] dessiné dans un carré de [size] (17 dans une tuile de ligne,
/// `<svg width="17" viewBox="0 0 24 24">`), d'une seule couleur.
///
/// Peint par un [CustomPainter] : l'app n'a pas de dépendance SVG (même choix
/// que `AppleLogo`). Décoratif : rien pour un lecteur d'écran, le libellé est
/// porté par la ligne ou le bouton.
class SheetGlyphIcon extends StatelessWidget {
  const SheetGlyphIcon(
    this.glyph, {
    required this.color,
    this.size = 17,
    super.key,
  });

  final SheetGlyph glyph;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: SheetGlyphPainter(glyph: glyph, color: color),
  );
}

/// Peintre de [SheetGlyphIcon], public pour être testé directement.
class SheetGlyphPainter extends CustomPainter {
  const SheetGlyphPainter({required this.glyph, required this.color});

  final SheetGlyph glyph;
  final Color color;

  /// Côté du `viewBox` des planches.
  static const double _viewBox = 24;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / _viewBox, size.height / _viewBox);
    for (final (:path, :stroke, :roundCap, :roundJoin) in _shapesOf(glyph)) {
      final paint = Paint()..color = color;
      if (stroke != null) {
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = roundCap ? StrokeCap.round : StrokeCap.butt
          ..strokeJoin = roundJoin ? StrokeJoin.round : StrokeJoin.miter;
      }
      canvas.drawPath(path, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(SheetGlyphPainter oldDelegate) =>
      oldDelegate.glyph != glyph || oldDelegate.color != color;
}

/// Un tracé : plein si `stroke` est `null`, sinon l'épaisseur du trait.
typedef _Shape = ({Path path, double? stroke, bool roundCap, bool roundJoin});

_Shape _fill(Path path) =>
    (path: path, stroke: null, roundCap: false, roundJoin: false);

_Shape _line(
  Path path,
  double stroke, {
  bool roundCap = true,
  bool roundJoin = false,
}) => (path: path, stroke: stroke, roundCap: roundCap, roundJoin: roundJoin);

RRect _roundRect(double x, double y, double w, double h, double r) =>
    RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r));

/// Tracés recopiés des planches (données SVG en commentaire).
List<_Shape> _shapesOf(SheetGlyph glyph) => switch (glyph) {
  // rect 4,4 14×7 r1,5 ; M11 11v10
  SheetGlyph.hammer => [
    _fill(Path()..addRRect(_roundRect(4, 4, 14, 7, 1.5))),
    _line(
      Path()
        ..moveTo(11, 11)
        ..lineTo(11, 21),
      3,
    ),
  ],
  // M5 4c9 1 14 7 14 16 ; M5 4l14 16 ; M4 16l9-3
  SheetGlyph.crossbow => [
    _line(
      Path()
        ..moveTo(5, 4)
        ..relativeCubicTo(9, 1, 14, 7, 14, 16),
      2.2,
    ),
    _line(
      Path()
        ..moveTo(5, 4)
        ..lineTo(19, 20),
      1.5,
      roundCap: false,
    ),
    _line(
      Path()
        ..moveTo(4, 16)
        ..lineTo(13, 13),
      2,
    ),
  ],
  // M7 4l5 2 5-2 3 4-3 2v10H7V10L4 8z
  SheetGlyph.tunic => [
    _fill(
      Path()
        ..moveTo(7, 4)
        ..lineTo(12, 6)
        ..lineTo(17, 4)
        ..lineTo(20, 8)
        ..lineTo(17, 10)
        ..lineTo(17, 20)
        ..lineTo(7, 20)
        ..lineTo(7, 10)
        ..lineTo(4, 8)
        ..close(),
    ),
  ],
  // M12 3l8 3v6c0 5-3.4 8-8 9.5C7.4 20 4 17 4 12V6z
  SheetGlyph.shield => [
    _fill(
      Path()
        ..moveTo(12, 3)
        ..lineTo(20, 6)
        ..lineTo(20, 12)
        ..cubicTo(20, 17, 16.6, 20, 12, 21.5)
        ..cubicTo(7.4, 20, 4, 17, 4, 12)
        ..lineTo(4, 6)
        ..close(),
    ),
  ],
  // M9 3h6M10 3v5l-5 9a3 3 0 002.6 4.5h8.8A3 3 0 0019 17l-5-9V3
  SheetGlyph.potion => [
    _line(
      Path()
        ..moveTo(9, 3)
        ..lineTo(15, 3)
        ..moveTo(10, 3)
        ..lineTo(10, 8)
        ..lineTo(5, 17)
        ..arcToPoint(
          const Offset(7.6, 21.5),
          radius: const Radius.circular(3),
          clockwise: false,
        )
        ..lineTo(16.4, 21.5)
        ..arcToPoint(
          const Offset(19, 17),
          radius: const Radius.circular(3),
          clockwise: false,
        )
        ..lineTo(14, 8)
        ..lineTo(14, 3),
      1.9,
      roundCap: false,
      roundJoin: true,
    ),
  ],
  // M14.5 5.5a4 4 0 014.9 4.9l-9 9-2.8-2.8 9-9a4 4 0 01-2.1-2.1z
  SheetGlyph.tool => [
    _fill(
      Path()
        ..moveTo(14.5, 5.5)
        ..arcToPoint(const Offset(19.4, 10.4), radius: const Radius.circular(4))
        ..lineTo(10.4, 19.4)
        ..lineTo(7.6, 16.6)
        ..lineTo(16.6, 7.6)
        ..arcToPoint(const Offset(14.5, 5.5), radius: const Radius.circular(4))
        ..close(),
    ),
  ],
  // rect 5,8 14×12 r2 ; M9 8V6a3 3 0 016 0v2M9 13h6
  SheetGlyph.bag => [
    _line(Path()..addRRect(_roundRect(5, 8, 14, 12, 2)), 1.9, roundCap: false),
    _line(
      Path()
        ..moveTo(9, 8)
        ..lineTo(9, 6)
        ..arcToPoint(const Offset(15, 6), radius: const Radius.circular(3))
        ..lineTo(15, 8)
        ..moveTo(9, 13)
        ..lineTo(15, 13),
      1.9,
    ),
  ],
  // M7 8h11l-3-3M17 16H6l3 3
  SheetGlyph.swap => [
    _line(
      Path()
        ..moveTo(7, 8)
        ..lineTo(18, 8)
        ..lineTo(15, 5)
        ..moveTo(17, 16)
        ..lineTo(6, 16)
        ..lineTo(9, 19),
      2,
      roundJoin: true,
    ),
  ],
  // cercle 11,11 r6,5 ; M20 20l-4-4
  SheetGlyph.search => [
    _line(
      Path()
        ..addOval(Rect.fromCircle(center: const Offset(11, 11), radius: 6.5)),
      2,
      roundCap: false,
    ),
    _line(
      Path()
        ..moveTo(20, 20)
        ..lineTo(16, 16),
      2.2,
    ),
  ],
  // M12 5v14M5 12h14
  SheetGlyph.plus => [
    _line(
      Path()
        ..moveTo(12, 5)
        ..lineTo(12, 19)
        ..moveTo(5, 12)
        ..lineTo(19, 12),
      2.6,
    ),
  ],
};
