// Bouton d'en-tête bois de la Fiche V3 (tickets Project #7 #417 et #419). Son
// placement dans l'en-tête est vérifié par `wood_back_header_test.dart` et les
// tests de mise en page de chaque onglet.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';
import 'package:personnages/core/widgets/wood_header_icon_button.dart';

Future<void> _pump(WidgetTester tester, VoidCallback? onPressed) =>
    tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topRight,
            // Hauteur de l'en-tête d'un onglet, que le bouton remplit.
            child: SizedBox(
              height: 45,
              child: WoodHeaderIconButton(
                glyph: SheetGlyph.search,
                tooltip: 'Rechercher',
                onPressed: onPressed,
              ),
            ),
          ),
        ),
      ),
    );

void main() {
  testWidgets('glyphe de 18 à 16 du bord, zone de 44×45 tappable aux coins', (
    tester,
  ) async {
    var taps = 0;
    await _pump(tester, () => taps++);

    final box = tester.getRect(find.byType(WoodHeaderIconButton));
    final icon = find.byType(SheetGlyphIcon);
    expect(box.size, const Size(44, 45));
    expect(tester.getSize(icon), const Size.square(18));
    expect(box.right - tester.getRect(icon).right, 16);
    // Centré sur les 28 du titre, entre 3 de marge et 14 de marge et trait.
    expect(tester.getCenter(icon).dy, box.top + 3 + 14);
    expect(tester.widget<SheetGlyphIcon>(icon).color, AppColors.textOnWood);

    final zone = box.deflate(1);
    for (final point in [
      zone.topLeft,
      zone.topRight,
      zone.bottomLeft,
      zone.bottomRight,
    ]) {
      await tester.tapAt(point);
    }
    expect(taps, 4);
  });

  testWidgets('sans action : atténué, inactif', (tester) async {
    await _pump(tester, () {});
    double opacity() => tester
        .widget<Opacity>(
          find.descendant(
            of: find.byType(WoodHeaderIconButton),
            matching: find.byType(Opacity),
          ),
        )
        .opacity;
    expect(opacity(), 1);

    await _pump(tester, null);
    expect(opacity(), 0.6);
    expect(
      tester.widget<IconButton>(find.byType(IconButton)).onPressed,
      isNull,
    );
  });
}
