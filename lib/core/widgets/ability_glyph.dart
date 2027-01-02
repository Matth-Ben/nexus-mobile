import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';

/// Icône d'une caractéristique, de sa couleur, dans un carré de [size]
/// (`V3Apt.dc.html:46`, `V3Perso.dc.html:76-110`, tickets Project #7 #417 et
/// #420). [abilityId] : 'str', 'dex', 'con', 'int', 'wis' ou 'cha', comme
/// `skills.ability_id`.
///
/// Toute autre clé ne dessine rien et ne prend aucune place : vérifier
/// [isDrawn] pour l'écart qui suit l'icône.
///
/// Décoratif : rien pour un lecteur d'écran.
class AbilityGlyph extends StatelessWidget {
  const AbilityGlyph(this.abilityId, {this.size = 9, super.key});

  final String abilityId;
  final double size;

  /// `true` si [abilityId] a une icône.
  static bool isDrawn(String abilityId) => _glyphs.containsKey(abilityId);

  @override
  Widget build(BuildContext context) => isDrawn(abilityId)
      ? CustomPaint(
          size: Size.square(size),
          painter: AbilityGlyphPainter(abilityId),
        )
      : const SizedBox.shrink();
}

/// Peintre de [AbilityGlyph], public pour être testé directement.
class AbilityGlyphPainter extends CustomPainter {
  const AbilityGlyphPainter(this.abilityId);

  final String abilityId;

  /// Côté du `viewBox` des planches.
  static const double _viewBox = 24;

  @override
  void paint(Canvas canvas, Size size) {
    final glyph = _glyphs[abilityId];
    if (glyph == null) return;
    canvas
      ..save()
      ..scale(size.width / _viewBox, size.height / _viewBox);
    glyph.draw(canvas, glyph.color);
    canvas.restore();
  }

  @override
  bool shouldRepaint(AbilityGlyphPainter oldDelegate) =>
      oldDelegate.abilityId != abilityId;
}

/// Tracés recopiés de la planche (données SVG en commentaire).
final Map<String, ({Color color, void Function(Canvas, Color) draw})> _glyphs =
    {
      'str': (color: AppColors.accentBrick, draw: _drawStrength),
      'dex': (color: AppColors.accentTeal, draw: _drawDexterity),
      'con': (color: AppColors.goldEnd, draw: _drawConstitution),
      'int': (color: AppColors.accentBlue, draw: _drawIntelligence),
      'wis': (color: AppColors.accentViolet, draw: _drawWisdom),
      'cha': (color: AppColors.accentBrick, draw: _drawCharisma),
    };

// M12 3l3 6 6 1-4.5 4.5L18 21l-6-3-6 3 1.5-6.5L3 10l6-1z
void _drawStrength(Canvas canvas, Color color) => canvas.drawPath(
  Path()
    ..moveTo(12, 3)
    ..lineTo(15, 9)
    ..lineTo(21, 10)
    ..lineTo(16.5, 14.5)
    ..lineTo(18, 21)
    ..lineTo(12, 18)
    ..lineTo(6, 21)
    ..lineTo(7.5, 14.5)
    ..lineTo(3, 10)
    ..lineTo(9, 9)
    ..close(),
  Paint()..color = color,
);

// M4 20l7-16 2 4-5 12z ; M13 8l6 12-4-2-4-8z
void _drawDexterity(Canvas canvas, Color color) {
  final paint = Paint()..color = color;
  canvas
    ..drawPath(
      Path()
        ..moveTo(4, 20)
        ..lineTo(11, 4)
        ..lineTo(13, 8)
        ..lineTo(8, 20)
        ..close(),
      paint,
    )
    ..drawPath(
      Path()
        ..moveTo(13, 8)
        ..lineTo(19, 20)
        ..lineTo(15, 18)
        ..lineTo(11, 10)
        ..close(),
      paint,
    );
}

// rect 6,10 12×9 ; M12 4l8 6H4z (V3Perso.dc.html:90)
void _drawConstitution(Canvas canvas, Color color) {
  final paint = Paint()..color = color;
  canvas
    ..drawRect(const Rect.fromLTWH(6, 10, 12, 9), paint)
    ..drawPath(
      Path()
        ..moveTo(12, 4)
        ..lineTo(20, 10)
        ..lineTo(4, 10)
        ..close(),
      paint,
    );
}

// cercle 12,12 r8, trait 2,4 ; cercle 12,12 r2,6 plein
void _drawIntelligence(Canvas canvas, Color color) {
  const center = Offset(12, 12);
  canvas
    ..drawCircle(
      center,
      8,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    )
    ..drawCircle(center, 2.6, Paint()..color = color);
}

// M12 4c-3 3-6 4-6 8 0 4 3 7 6 8 3-1 6-4 6-8 0-4-3-5-6-8z
void _drawWisdom(Canvas canvas, Color color) => canvas.drawPath(
  Path()
    ..moveTo(12, 4)
    ..cubicTo(9, 7, 6, 8, 6, 12)
    ..cubicTo(6, 16, 9, 19, 12, 20)
    ..cubicTo(15, 19, 18, 16, 18, 12)
    ..cubicTo(18, 8, 15, 7, 12, 4)
    ..close(),
  Paint()..color = color,
);

// M12 21s-7-4.6-7-10a4 4 0 018-1 4 4 0 018 1c0 5.4-9 10-9 10z
void _drawCharisma(Canvas canvas, Color color) {
  const radius = Radius.circular(4);
  canvas.drawPath(
    Path()
      ..moveTo(12, 21)
      ..cubicTo(12, 21, 5, 16.4, 5, 11)
      ..arcToPoint(const Offset(13, 10), radius: radius)
      ..arcToPoint(const Offset(21, 11), radius: radius)
      ..cubicTo(21, 16.4, 12, 21, 12, 21)
      ..close(),
    Paint()..color = color,
  );
}
