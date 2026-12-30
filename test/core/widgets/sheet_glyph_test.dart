// Glyphes dessinés de la Fiche V3 (ticket Project #7 #416) : chacun peint,
// dans son carré, à la couleur demandée, et aucun n'est la copie d'un autre.

import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';
import 'package:personnages/core/widgets/sheet_list_row.dart';

/// Pixels RGBA de [glyph] peint sur 48×48 dans une image de 64×64 (marge 8).
Future<List<int>> _pixelsOf(SheetGlyph glyph, Color color) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..translate(8, 8);
  SheetGlyphPainter(
    glyph: glyph,
    color: color,
  ).paint(canvas, const Size(48, 48));
  final picture = recorder.endRecording();
  final image = await picture.toImage(64, 64);
  final data = await image.toByteData();
  picture.dispose();
  image.dispose();
  return data!.buffer.asUint8List();
}

void main() {
  testWidgets('chaque glyphe est peint, dans son carré, et distinct des '
      'autres', (tester) async {
    await tester.runAsync(() async {
      final seen = <String, SheetGlyph>{};
      for (final glyph in SheetGlyph.values) {
        final pixels = await _pixelsOf(glyph, AppColors.accentBrick);
        var painted = 0;
        for (var i = 0; i < 64 * 64; i++) {
          if (pixels[i * 4 + 3] == 0) continue;
          painted++;
          final x = i % 64;
          final y = i ~/ 64;
          expect(
            x >= 8 && x < 56 && y >= 8 && y < 56,
            isTrue,
            reason: '$glyph déborde en ($x, $y)',
          );
        }
        // Ni vide, ni carré plein.
        expect(painted, inInclusiveRange(150, 1600), reason: '$glyph');
        final twin = seen[pixels.join(',')];
        expect(twin, isNull, reason: '$glyph identique à $twin');
        seen[pixels.join(',')] = glyph;
      }
    });
  });

  testWidgets('couleur demandée, au cœur du marteau', (tester) async {
    await tester.runAsync(() async {
      final pixels = await _pixelsOf(SheetGlyph.hammer, AppColors.textOnWood);
      // Tête du marteau : (11, 7) du viewBox, soit (30, 22) dans l'image.
      const index = (22 * 64 + 30) * 4;
      final argb = AppColors.textOnWood.toARGB32();
      expect(pixels.sublist(index, index + 4), [
        (argb >> 16) & 0xff,
        (argb >> 8) & 0xff,
        argb & 0xff,
        0xff,
      ]);
    });
  });

  testWidgets('dans une tuile de ligne : 17, textOnWood, centré', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: SheetRowIconTile.glyph(
            glyph: SheetGlyph.crossbow,
            color: AppColors.accentBrick,
          ),
        ),
      ),
    );
    final icon = find.byType(SheetGlyphIcon);
    expect(tester.getSize(icon), const Size.square(17));
    expect(tester.widget<SheetGlyphIcon>(icon).color, AppColors.textOnWood);
    final tile = tester.getRect(find.byType(SheetRowIconTile));
    expect(tile.size, const Size.square(30));
    expect(tester.getCenter(icon), tile.center);
  });
}
