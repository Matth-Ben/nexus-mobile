import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';

/// d20 à facettes des planches Fiche V3 (`V3Apt.dc.html:48`, ticket Project #7
/// #417) : corps [AppColors.goldEnd], arêtes [AppColors.woodDark], dans un
/// carré de [size].
///
/// À part de `SheetGlyphIcon`, qui n'a qu'une couleur. Décoratif : rien pour un
/// lecteur d'écran.
class D20Glyph extends StatelessWidget {
  const D20Glyph({this.size = 14, super.key});

  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: const D20GlyphPainter());
}

/// Peintre de [D20Glyph], public pour être testé directement.
class D20GlyphPainter extends CustomPainter {
  const D20GlyphPainter();

  /// Côté du `viewBox` des planches.
  static const double _viewBox = 24;

  @override
  void paint(Canvas canvas, Size size) {
    // M12 2.5l8.2 4.7v9.6L12 21.5l-8.2-4.7V7.2z
    final body = Path()
      ..moveTo(12, 2.5)
      ..lineTo(20.2, 7.2)
      ..lineTo(20.2, 16.8)
      ..lineTo(12, 21.5)
      ..lineTo(3.8, 16.8)
      ..lineTo(3.8, 7.2)
      ..close();
    // M12 2.5v6M3.8 7.2L12 8.5l8.2-1.3M12 8.5l-5 8M12 8.5l5 8M7 16.5h10
    // M3.8 16.8l3.2-.3M20.2 16.8l-3.2-.3M12 21.5l-5-5M12 21.5l5-5
    final edges = Path()
      ..moveTo(12, 2.5)
      ..lineTo(12, 8.5)
      ..moveTo(3.8, 7.2)
      ..lineTo(12, 8.5)
      ..lineTo(20.2, 7.2)
      ..moveTo(12, 8.5)
      ..lineTo(7, 16.5)
      ..moveTo(12, 8.5)
      ..lineTo(17, 16.5)
      ..moveTo(7, 16.5)
      ..lineTo(17, 16.5)
      ..moveTo(3.8, 16.8)
      ..lineTo(7, 16.5)
      ..moveTo(20.2, 16.8)
      ..lineTo(17, 16.5)
      ..moveTo(12, 21.5)
      ..lineTo(7, 16.5)
      ..moveTo(12, 21.5)
      ..lineTo(17, 16.5);
    canvas
      ..save()
      ..scale(size.width / _viewBox, size.height / _viewBox)
      ..drawPath(body, Paint()..color = AppColors.goldEnd)
      ..drawPath(
        edges,
        Paint()
          ..color = AppColors.woodDark
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(D20GlyphPainter oldDelegate) => false;
}
