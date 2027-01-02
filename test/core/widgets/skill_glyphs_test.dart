// Dé et icônes de caractéristique des lignes de compétence (`V3Apt.dc.html`,
// ticket Project #7 #417) : peints dans leur carré, aux couleurs de la planche.

import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/widgets/ability_glyph.dart';
import 'package:personnages/core/widgets/d20_glyph.dart';

/// Pixels RGBA de [painter] peint sur 48×48 dans une image de 64×64 (marge 8).
Future<List<int>> _pixelsOf(CustomPainter painter) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..translate(8, 8);
  painter.paint(canvas, const Size(48, 48));
  final picture = recorder.endRecording();
  final image = await picture.toImage(64, 64);
  final data = await image.toByteData();
  picture.dispose();
  image.dispose();
  return data!.buffer.asUint8List();
}

/// Couleur du point ([x], [y]) du `viewBox` 24×24.
Color _colorAt(List<int> pixels, double x, double y) {
  final index = ((8 + y * 2).round() * 64 + (8 + x * 2).round()) * 4;
  return Color.fromARGB(
    pixels[index + 3],
    pixels[index],
    pixels[index + 1],
    pixels[index + 2],
  );
}

/// Nombre de pixels peints, tous dans le carré.
int _paintedInside(List<int> pixels, String reason) {
  var painted = 0;
  for (var i = 0; i < 64 * 64; i++) {
    if (pixels[i * 4 + 3] == 0) continue;
    painted++;
    final x = i % 64;
    final y = i ~/ 64;
    expect(
      x >= 8 && x < 56 && y >= 8 && y < 56,
      isTrue,
      reason: '$reason déborde en ($x, $y)',
    );
  }
  return painted;
}

void main() {
  testWidgets('d20 : corps doré, arêtes sombres', (tester) async {
    await tester.runAsync(() async {
      final pixels = await _pixelsOf(const D20GlyphPainter());
      expect(_paintedInside(pixels, 'd20'), inInclusiveRange(900, 1600));
      // Milieu de la face avant, hors arête.
      expect(_colorAt(pixels, 12, 13.5), AppColors.goldEnd);
      // Arête de la base de cette face : (7, 16,5) à (17, 16,5).
      final edge = _colorAt(pixels, 12, 16.5);
      expect(edge.computeLuminance(), lessThan(0.2));
      expect(
        AppColors.goldEnd.computeLuminance(),
        greaterThan(edge.computeLuminance() + 0.1),
      );
    });
  });

  testWidgets('caractéristiques : six icônes distinctes, à leur couleur', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final seen = <String, String>{};
      // (caractéristique, couleur, point plein du `viewBox`).
      for (final (id, color, x, y) in [
        ('str', AppColors.accentBrick, 12.0, 12.0),
        ('dex', AppColors.accentTeal, 9.0, 13.0),
        ('con', AppColors.goldEnd, 12.0, 15.0),
        ('int', AppColors.accentBlue, 12.0, 12.0),
        ('wis', AppColors.accentViolet, 12.0, 12.0),
        ('cha', AppColors.accentBrick, 12.0, 14.0),
      ]) {
        expect(AbilityGlyph.isDrawn(id), isTrue);
        final pixels = await _pixelsOf(AbilityGlyphPainter(id));
        expect(_paintedInside(pixels, id), inInclusiveRange(150, 1600));
        expect(_colorAt(pixels, x, y), color, reason: id);
        final key = pixels.join(',');
        expect(seen[key], isNull, reason: '$id identique à ${seen[key]}');
        seen[key] = id;
      }
    });
  });

  testWidgets('taille demandée ; caractéristique sans icône : aucune place', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          D20Glyph(),
          D20Glyph(size: 20),
          AbilityGlyph('dex'),
          AbilityGlyph('con', size: 10),
          AbilityGlyph('inconnue'),
        ],
      ),
    );
    expect(tester.getSize(find.byType(D20Glyph).first), const Size.square(14));
    expect(tester.getSize(find.byType(D20Glyph).last), const Size.square(20));
    expect(tester.getSize(find.byType(AbilityGlyph).first), const Size(9, 9));
    expect(tester.getSize(find.byType(AbilityGlyph).at(1)), const Size(10, 10));
    expect(AbilityGlyph.isDrawn('inconnue'), isFalse);
    expect(tester.getSize(find.byType(AbilityGlyph).last), Size.zero);
  });
}
