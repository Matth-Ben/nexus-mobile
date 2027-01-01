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

  /// Contrôles des fenêtres (ticket Project #7 #417).
  minus,
  close,
  check,

  /// Sorts préparés.
  bookmark,

  /// Points de vie, dés de vie.
  heart,

  /// Harmonisation.
  link,

  /// Maîtrises d'armes et langues (`V3Apt.dc.html`, ticket Project #7 #417).
  sword,
  scroll,

  /// Sort toujours prêt, sort non préparé, correction des emplacements
  /// (`V3Sorts.dc.html`, ticket Project #7 #417).
  lock,
  bookmarkOutline,
  pencil,

  /// Fin d'une ligne qui ouvre un détail.
  chevron,

  /// Actions des menus (`V3SheetPortrait.dc.html:304-314`,
  /// `V3Menu.dc.html:298-300`, ticket Project #7 #418), avec [link] et
  /// [pencil].
  camera,
  picture,
  archive,
  skull,
  trash,

  /// Barre d'onglets, avec [shield], [bag] et [scroll] (`V3Perso.dc.html:
  /// 270-287`, ticket Project #7 #419).
  person,
  star,
  wand,

  /// Membres d'un groupe (`Main.dc.html:30`).
  group,

  /// En-tête bois (`V3Perso.dc.html:22-28`, ticket Project #7 #419), avec
  /// [link], [search], [plus] et [check].
  back,
  info,
  more,

  /// Réglages du groupe (`GroupeTableauDeBord.dc.html:26`).
  settings,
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
    for (final (:path, :stroke, :cap, :roundJoin) in _shapesOf(glyph)) {
      final paint = Paint()..color = color;
      if (stroke != null) {
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = cap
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
typedef _Shape = ({Path path, double? stroke, StrokeCap cap, bool roundJoin});

_Shape _fill(Path path) =>
    (path: path, stroke: null, cap: StrokeCap.butt, roundJoin: false);

_Shape _line(
  Path path,
  double stroke, {
  StrokeCap cap = StrokeCap.round,
  bool roundJoin = false,
}) => (path: path, stroke: stroke, cap: cap, roundJoin: roundJoin);

Path _circle(double x, double y, double radius) =>
    Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: radius));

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
      cap: StrokeCap.butt,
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
      cap: StrokeCap.butt,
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
    _line(
      Path()..addRRect(_roundRect(5, 8, 14, 12, 2)),
      1.9,
      cap: StrokeCap.butt,
    ),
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
      cap: StrokeCap.butt,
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
  // M5 12h14 (V3SheetPV.dc.html:309)
  SheetGlyph.minus => [
    _line(
      Path()
        ..moveTo(5, 12)
        ..lineTo(19, 12),
      2.6,
    ),
  ],
  // M6 6l12 12M18 6L6 18 (V3SheetPV.dc.html:299)
  SheetGlyph.close => [
    _line(
      Path()
        ..moveTo(6, 6)
        ..lineTo(18, 18)
        ..moveTo(18, 6)
        ..lineTo(6, 18),
      2.6,
    ),
  ],
  // M5 12.5l4.5 4.5L19 7.5 (V3SheetEtats.dc.html)
  SheetGlyph.check => [
    _line(
      Path()
        ..moveTo(5, 12.5)
        ..lineTo(9.5, 17)
        ..lineTo(19, 7.5),
      2.8,
      roundJoin: true,
    ),
  ],
  // M7 4h10v16l-5-4-5 4z (V3SheetRepos.dc.html:309)
  SheetGlyph.bookmark => [
    _fill(
      Path()
        ..moveTo(7, 4)
        ..lineTo(17, 4)
        ..lineTo(17, 20)
        ..lineTo(12, 16)
        ..lineTo(7, 20)
        ..close(),
    ),
  ],
  // M12 21s-8-5-8-11.2A4.6 4.6 0 0112 7a4.6 4.6 0 018 2.8C20 16 12 21 12 21z
  // (V3AptAptitudes.dc.html)
  SheetGlyph.heart => [
    _fill(
      Path()
        ..moveTo(12, 21)
        ..cubicTo(12, 21, 4, 16, 4, 9.8)
        ..arcToPoint(const Offset(12, 7), radius: const Radius.circular(4.6))
        ..arcToPoint(const Offset(20, 9.8), radius: const Radius.circular(4.6))
        ..cubicTo(20, 16, 12, 21, 12, 21)
        ..close(),
    ),
  ],
  // M10 14a4 4 0 005.7 0l3-3a4 4 0 00-5.7-5.7l-1 1
  // M14 10a4 4 0 00-5.7 0l-3 3a4 4 0 005.7 5.7l1-1 (V3DeAvant.dc.html)
  SheetGlyph.link => [
    _line(
      Path()
        ..moveTo(10, 14)
        ..arcToPoint(
          const Offset(15.7, 14),
          radius: const Radius.circular(4),
          clockwise: false,
        )
        ..lineTo(18.7, 11)
        ..arcToPoint(
          const Offset(13, 5.3),
          radius: const Radius.circular(4),
          clockwise: false,
        )
        ..lineTo(12, 6.3)
        ..moveTo(14, 10)
        ..arcToPoint(
          const Offset(8.3, 10),
          radius: const Radius.circular(4),
          clockwise: false,
        )
        ..lineTo(5.3, 13)
        ..arcToPoint(
          const Offset(11, 18.7),
          radius: const Radius.circular(4),
          clockwise: false,
        )
        ..lineTo(12, 17.7),
      1.9,
    ),
  ],
  // M19 4l-10 10 1.5 1.5L20 6z ; M6 12l6 6M4 20l4-4 (V3Apt.dc.html:180)
  SheetGlyph.sword => [
    _fill(
      Path()
        ..moveTo(19, 4)
        ..lineTo(9, 14)
        ..lineTo(10.5, 15.5)
        ..lineTo(20, 6)
        ..close(),
    ),
    _line(
      Path()
        ..moveTo(6, 12)
        ..lineTo(12, 18)
        ..moveTo(4, 20)
        ..lineTo(8, 16),
      2.2,
    ),
  ],
  // M7 4h11v13a3 3 0 01-3 3H6a2 2 0 01-2-2v-1h10 ; M10 9h5M10 12.5h5
  // (V3Apt.dc.html:194)
  SheetGlyph.scroll => [
    _line(
      Path()
        ..moveTo(7, 4)
        ..lineTo(18, 4)
        ..lineTo(18, 17)
        ..arcToPoint(const Offset(15, 20), radius: const Radius.circular(3))
        ..lineTo(6, 20)
        ..arcToPoint(const Offset(4, 18), radius: const Radius.circular(2))
        ..lineTo(4, 17)
        ..lineTo(14, 17),
      1.9,
      cap: StrokeCap.butt,
      roundJoin: true,
    ),
    _line(
      Path()
        ..moveTo(10, 9)
        ..lineTo(15, 9)
        ..moveTo(10, 12.5)
        ..lineTo(15, 12.5),
      1.7,
    ),
  ],
  // rect 6,11 12×9 r1,5 ; M8.5 11V8a3.5 3.5 0 017 0v3 (V3Sorts.dc.html:67)
  SheetGlyph.lock => [
    _fill(Path()..addRRect(_roundRect(6, 11, 12, 9, 1.5))),
    _line(
      Path()
        ..moveTo(8.5, 11)
        ..lineTo(8.5, 8)
        ..arcToPoint(const Offset(15.5, 8), radius: const Radius.circular(3.5))
        ..lineTo(15.5, 11),
      2,
      cap: StrokeCap.butt,
    ),
  ],
  // M7 4h10v16l-5-4-5 4z (V3Sorts.dc.html:128)
  SheetGlyph.bookmarkOutline => [
    _line(
      Path()
        ..moveTo(7, 4)
        ..lineTo(17, 4)
        ..lineTo(17, 20)
        ..lineTo(12, 16)
        ..lineTo(7, 20)
        ..close(),
      1.9,
      cap: StrokeCap.butt,
      roundJoin: true,
    ),
  ],
  // M4 20l1-4 11-11 3 3-11 11z (V3Sorts.dc.html:49)
  SheetGlyph.pencil => [
    _line(
      Path()
        ..moveTo(4, 20)
        ..lineTo(5, 16)
        ..lineTo(16, 5)
        ..lineTo(19, 8)
        ..lineTo(8, 19)
        ..close(),
      1.9,
      cap: StrokeCap.butt,
      roundJoin: true,
    ),
  ],
  // M9 5l7 7-7 7 (V3Sorts.dc.html:72)
  SheetGlyph.chevron => [
    _line(
      Path()
        ..moveTo(9, 5)
        ..lineTo(16, 12)
        ..lineTo(9, 19),
      2.6,
      roundJoin: true,
    ),
  ],
  // M4 8h3l2-2h6l2 2h3v11H4z ; cercle 12,13 r3,2
  // (V3SheetPortrait.dc.html:304)
  SheetGlyph.camera => [
    _line(
      Path()
        ..moveTo(4, 8)
        ..lineTo(7, 8)
        ..lineTo(9, 6)
        ..lineTo(15, 6)
        ..lineTo(17, 8)
        ..lineTo(20, 8)
        ..lineTo(20, 19)
        ..lineTo(4, 19)
        ..close(),
      1.9,
      cap: StrokeCap.butt,
      roundJoin: true,
    ),
    _line(
      Path()
        ..addOval(Rect.fromCircle(center: const Offset(12, 13), radius: 3.2)),
      1.9,
      cap: StrokeCap.butt,
    ),
  ],
  // rect 4,5 16×14 r2 ; M7 16l3.5-4 2.5 3 2-2 2 3z
  // (V3SheetPortrait.dc.html:309)
  SheetGlyph.picture => [
    _line(
      Path()..addRRect(_roundRect(4, 5, 16, 14, 2)),
      1.9,
      cap: StrokeCap.butt,
    ),
    _fill(
      Path()
        ..moveTo(7, 16)
        ..lineTo(10.5, 12)
        ..lineTo(13, 15)
        ..lineTo(15, 13)
        ..lineTo(17, 16)
        ..close(),
    ),
  ],
  // rect 4,5 16×4 r1 ; M6 9v10h12V9M10 13h4 (V3Menu.dc.html:298)
  SheetGlyph.archive => [
    _line(
      Path()..addRRect(_roundRect(4, 5, 16, 4, 1)),
      1.9,
      cap: StrokeCap.butt,
    ),
    _line(
      Path()
        ..moveTo(6, 9)
        ..lineTo(6, 19)
        ..lineTo(18, 19)
        ..lineTo(18, 9)
        ..moveTo(10, 13)
        ..lineTo(14, 13),
      1.9,
    ),
  ],
  // M5 11a7 7 0 0114 0c0 2.5-1 4-2.5 5v3h-9v-3C6 15 5 13.5 5 11z ; cercles
  // 9,5 et 14,5 en 11,5 r1,4 (V3Menu.dc.html:299)
  SheetGlyph.skull => [
    _line(
      Path()
        ..moveTo(5, 11)
        ..arcToPoint(const Offset(19, 11), radius: const Radius.circular(7))
        ..cubicTo(19, 13.5, 18, 15, 16.5, 16)
        ..lineTo(16.5, 19)
        ..lineTo(7.5, 19)
        ..lineTo(7.5, 16)
        ..cubicTo(6, 15, 5, 13.5, 5, 11)
        ..close(),
      1.9,
      cap: StrokeCap.butt,
      roundJoin: true,
    ),
    _fill(
      Path()
        ..addOval(Rect.fromCircle(center: const Offset(9.5, 11.5), radius: 1.4))
        ..addOval(
          Rect.fromCircle(center: const Offset(14.5, 11.5), radius: 1.4),
        ),
    ),
  ],
  // M5 7h14M9 7V5h6v2M7 7l1 13h8l1-13 (V3Menu.dc.html:300)
  SheetGlyph.trash => [
    _line(
      Path()
        ..moveTo(5, 7)
        ..lineTo(19, 7)
        ..moveTo(9, 7)
        ..lineTo(9, 5)
        ..lineTo(15, 5)
        ..lineTo(15, 7)
        ..moveTo(7, 7)
        ..lineTo(8, 20)
        ..lineTo(16, 20)
        ..lineTo(17, 7),
      1.9,
      roundJoin: true,
    ),
  ],
  // cercle 12,8 r4 ; M4 20c0-4.4 3.6-7 8-7s8 2.6 8 7 (V3Perso.dc.html:271)
  SheetGlyph.person => [
    _fill(_circle(12, 8, 4)),
    _fill(
      Path()
        ..moveTo(4, 20)
        ..cubicTo(4, 15.6, 7.6, 13, 12, 13)
        ..cubicTo(16.4, 13, 20, 15.6, 20, 20)
        ..close(),
    ),
  ],
  // M12 3l2.7 5.8 6.3.8-4.6 4.3 1.2 6.3L12 17.2 6.4 20.2l1.2-6.3L3 9.6l6.3-.8z
  // (V3Perso.dc.html:275)
  SheetGlyph.star => [
    _line(
      Path()
        ..moveTo(12, 3)
        ..lineTo(14.7, 8.8)
        ..lineTo(21, 9.6)
        ..lineTo(16.4, 13.9)
        ..lineTo(17.6, 20.2)
        ..lineTo(12, 17.2)
        ..lineTo(6.4, 20.2)
        ..lineTo(7.6, 13.9)
        ..lineTo(3, 9.6)
        ..lineTo(9.3, 8.8)
        ..close(),
      1.8,
      cap: StrokeCap.butt,
      roundJoin: true,
    ),
  ],
  // M5 19L15 9 ; M17 3l1 2.4L20.4 6 18 7l-1 2.4L16 7l-2.4-1L16 5.4z
  // (V3Perso.dc.html:279)
  SheetGlyph.wand => [
    _line(
      Path()
        ..moveTo(5, 19)
        ..lineTo(15, 9),
      2.4,
    ),
    _fill(
      Path()
        ..moveTo(17, 3)
        ..lineTo(18, 5.4)
        ..lineTo(20.4, 6)
        ..lineTo(18, 7)
        ..lineTo(17, 9.4)
        ..lineTo(16, 7)
        ..lineTo(13.6, 6)
        ..lineTo(16, 5.4)
        ..close(),
    ),
  ],
  // cercles 8,8 r3 et 17,9 r2,4 ; M2.5 20c0-3.6 2.6-6 5.5-6s5.5 2.4 5.5 6 ;
  // M14.5 14.3c2.6.3 4.5 2.4 4.5 5.2 (Main.dc.html:30)
  SheetGlyph.group => [
    _line(
      _circle(8, 8, 3)
        ..addPath(_circle(17, 9, 2.4), Offset.zero)
        ..moveTo(2.5, 20)
        ..cubicTo(2.5, 16.4, 5.1, 14, 8, 14)
        ..cubicTo(10.9, 14, 13.5, 16.4, 13.5, 20),
      1.6,
      cap: StrokeCap.butt,
    ),
    _line(
      Path()
        ..moveTo(14.5, 14.3)
        ..cubicTo(17.1, 14.6, 19, 16.7, 19, 19.5),
      1.6,
    ),
  ],
  // M15 5l-7 7 7 7, bouts carrés (V3Perso.dc.html:22)
  SheetGlyph.back => [
    _line(
      Path()
        ..moveTo(15, 5)
        ..lineTo(8, 12)
        ..lineTo(15, 19),
      2.4,
      cap: StrokeCap.square,
    ),
  ],
  // cercle 12,12 r9 ; M12 11v6 ; cercle 12,7.6 r1,2 (V3Perso.dc.html:28)
  SheetGlyph.info => [
    _line(_circle(12, 12, 9), 1.8, cap: StrokeCap.butt),
    _line(
      Path()
        ..moveTo(12, 11)
        ..lineTo(12, 17),
      2,
    ),
    _fill(_circle(12, 7.6, 1.2)),
  ],
  // cercles 12,5, 12,12 et 12,19 r1,7 (V3Perso.dc.html:28)
  SheetGlyph.more => [
    _fill(
      _circle(12, 5, 1.7)
        ..addPath(_circle(12, 12, 1.7), Offset.zero)
        ..addPath(_circle(12, 19, 1.7), Offset.zero),
    ),
  ],
  // cercle 12,12 r3 ; M19.4 13.5a1.7 1.7 0 000-3l1-1.7-1.7-1.7-1.7 1a1.7 1.7 0
  // 00-3 0l-1-1.7-1.7 1.7 1 1.7a1.7 1.7 0 000 3l-1 1.7 1.7 1.7 1.7-1a1.7 1.7 0
  // 003 0l1.7 1 1.7-1.7z (GroupeTableauDeBord.dc.html:26)
  SheetGlyph.settings => [
    _line(_circle(12, 12, 3), 1.6, cap: StrokeCap.butt),
    _line(
      Path()
        ..moveTo(19.4, 13.5)
        ..arcToPoint(
          const Offset(19.4, 10.5),
          radius: const Radius.circular(1.7),
          clockwise: false,
        )
        ..lineTo(20.4, 8.8)
        ..lineTo(18.7, 7.1)
        ..lineTo(17, 8.1)
        ..arcToPoint(
          const Offset(14, 8.1),
          radius: const Radius.circular(1.7),
          clockwise: false,
        )
        ..lineTo(13, 6.4)
        ..lineTo(11.3, 8.1)
        ..lineTo(12.3, 9.8)
        ..arcToPoint(
          const Offset(12.3, 12.8),
          radius: const Radius.circular(1.7),
          clockwise: false,
        )
        ..lineTo(11.3, 14.5)
        ..lineTo(13, 16.2)
        ..lineTo(14.7, 15.2)
        ..arcToPoint(
          const Offset(17.7, 15.2),
          radius: const Radius.circular(1.7),
          clockwise: false,
        )
        ..lineTo(19.4, 16.2)
        ..lineTo(21.1, 14.5)
        ..close(),
      1.3,
      cap: StrokeCap.butt,
      roundJoin: true,
    ),
  ],
};
