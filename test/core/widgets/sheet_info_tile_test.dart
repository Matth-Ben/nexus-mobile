// `SheetInfoTile`, sa grille et `SheetNote` (ticket Project #7 #417) : cotes de
// `V3SheetRepos.dc.html:308`, colonnes selon la taille de police.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/theme/app_theme.dart';
import 'package:personnages/core/theme/app_typography.dart';
import 'package:personnages/core/widgets/sheet_info_tile.dart';
import 'package:personnages/core/widgets/sheet_note.dart';

import 'display_scale_helpers.dart';

const _hp = SheetInfoTile(label: 'PV après repos', value: '38 / 38');
const _slots = SheetInfoTile(label: 'Emplacements', value: 'Tous récupérés');
const _dice = SheetInfoTile(label: 'Dés de vie', value: '3 récupérés');

/// Contenu d'une fenêtre : 18 de chaque côté.
Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  double width = 390,
  double scale = 1,
}) async {
  await useScaledView(tester, scale: scale, width: width);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: child,
          ),
        ),
      ),
    ),
  );
}

BoxDecoration _decorationOf(WidgetTester tester, Type type) =>
    tester
            .widget<Container>(
              find
                  .descendant(
                    of: find.byType(type),
                    matching: find.byType(Container),
                  )
                  .first,
            )
            .decoration!
        as BoxDecoration;

void main() {
  setUpAll(loadAppFonts);

  testWidgets('tuile : fond, bordure, rayon, marges 6/9, valeur 1 sous le '
      'libellé, hauteur 40,6', (tester) async {
    await _pump(tester, const SheetInfoTileGrid(tiles: [_hp, _slots]));

    final decoration = _decorationOf(tester, SheetInfoTile);
    expect(decoration.color, AppColors.parchmentBg);
    expect(decoration.borderRadius, BorderRadius.circular(6));
    expect(
      decoration.border,
      Border.all(color: AppColors.dividerMuted, width: 1.5),
    );
    final tile = tester.getRect(find.byType(SheetInfoTile).first);
    final label = tester.getRect(find.text('PV APRÈS REPOS'));
    final value = tester.getRect(find.text('38 / 38'));
    expect(tile.height, closeTo(40.6, 1));
    expect(label.left - tile.left, 10.5);
    expect(label.top - tile.top, 7.5);
    expect(value.top - label.bottom, 1);
    expect(
      tester.widget<Text>(find.text('PV APRÈS REPOS')).style,
      AppTypography.infoTileLabel,
    );
  });

  testWidgets('tuile lue d\'un bloc, en casse normale', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, const SheetInfoTileGrid(tiles: [_hp, _slots]));
    expect(
      tester.getSemantics(find.text('38 / 38')).label,
      'PV après repos\n38 / 38',
    );
    expect(
      tester.getSemantics(find.text('Tous récupérés')).label,
      'Emplacements\nTous récupérés',
    );
    handle.dispose();
  });

  testWidgets(
    'grille : deux colonnes égales, écart 8, dernière tuile seule sur '
    'toute la largeur',
    (tester) async {
      await _pump(tester, const SheetInfoTileGrid(tiles: [_hp, _slots, _dice]));

      final tiles = find.byType(SheetInfoTile);
      final [first, second, last] = [
        for (var i = 0; i < 3; i++) tester.getRect(tiles.at(i)),
      ];
      expect(first.left, 18);
      expect(first.width, 173);
      expect(second.left - first.right, 8);
      expect(second.right, 372);
      expect(last.top - first.bottom, 8);
      expect(last.width, 354);
    },
  );

  testWidgets('texte sur deux lignes : les deux tuiles de la rangée gardent la '
      'même hauteur', (tester) async {
    await _pump(
      tester,
      const SheetInfoTileGrid(
        tiles: [
          _hp,
          SheetInfoTile(
            label: 'Emplacements',
            value: 'Une valeur trop longue pour une seule ligne',
          ),
        ],
      ),
    );
    final tiles = find.byType(SheetInfoTile);
    expect(tester.getSize(tiles.at(1)).height, greaterThan(50));
    expect(tester.getSize(tiles.at(0)), tester.getSize(tiles.at(1)));
  });

  for (final scale in [1.5, 2.0, 3.0]) {
    testWidgets('×$scale sur 320 : une colonne, sans débordement', (
      tester,
    ) async {
      await _pump(
        tester,
        const SheetInfoTileGrid(tiles: [_hp, _slots, _dice]),
        width: 320,
        scale: scale,
      );
      expect(tester.takeException(), isNull);
      final tiles = find.byType(SheetInfoTile);
      for (var i = 0; i < 3; i++) {
        expect(tester.getSize(tiles.at(i)).width, 284);
      }
      expect(
        tester.getRect(tiles.at(1)).top - tester.getRect(tiles.at(0)).bottom,
        8,
      );
    });
  }

  testWidgets('note : fond, bordure dorée, icône de 14, retirée en grande '
      'police', (tester) async {
    const note = SheetNote(
      icon: Icons.info_outline,
      message: 'PV déjà au maximum : ce repos ne restaurera aucun PV.',
    );
    await _pump(tester, note);
    final decoration = _decorationOf(tester, SheetNote);
    expect(decoration.color, AppColors.savingThrowProficientBackground);
    expect(decoration.borderRadius, BorderRadius.circular(6));
    expect(decoration.border, Border.all(color: AppColors.goldEnd, width: 1.5));
    final icon = tester.getRect(find.byIcon(Icons.info_outline));
    final text = tester.getRect(find.textContaining('PV déjà'));
    expect(icon.size, const Size.square(14));
    expect(icon.left, 18 + 10.5);
    expect(text.left - icon.right, 6);

    await _pump(tester, note, width: 320, scale: 3);
    expect(tester.takeException(), isNull);
    expect(find.byIcon(Icons.info_outline), findsNothing);
  });
}
