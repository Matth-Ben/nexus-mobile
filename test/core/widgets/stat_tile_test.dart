// Tests de `StatTile` (T5 de `docs/audit-maquettes-fiche-v3.md`, ticket
// Project #7 #416) : `V3Perso.dc.html:33-48`, `V3Equip.dc.html:30-45`,
// `V3Sac.dc.html:30-41`.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/theme/app_spacing.dart';
import 'package:personnages/core/theme/app_typography.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';
import 'package:personnages/core/widgets/stat_tile.dart';

import 'display_scale_helpers.dart';

Future<void> _pump(WidgetTester tester, Widget tile) {
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(width: 90, child: tile),
        ),
      ),
    ),
  );
}

BoxDecoration _decoration(WidgetTester tester) =>
    tester
            .widget<Container>(
              find
                  .descendant(
                    of: find.byType(StatTile),
                    matching: find.byType(Container),
                  )
                  .first,
            )
            .decoration!
        as BoxDecoration;

Color _borderColor(WidgetTester tester) =>
    (_decoration(tester).border! as Border).top.color;

Color? _textColor(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style!.color;

void main() {
  testWidgets('hauteur fixe 44, rayon 8, bordure 2, libellé au-dessus', (
    tester,
  ) async {
    await _pump(tester, const StatTile(label: 'VITESSE', value: '9 m'));

    expect(tester.getSize(find.byType(StatTile)).height, 44);
    final decoration = _decoration(tester);
    expect(decoration.color, AppColors.parchmentCard);
    expect(decoration.borderRadius, BorderRadius.circular(8));
    final border = decoration.border! as Border;
    expect(border.top.width, 2);
    expect(border.top.color, AppColors.woodLight);
    expect(decoration.boxShadow, isNull);

    final label = tester.getRect(find.text('VITESSE'));
    final value = tester.getRect(find.text('9 m'));
    expect(label.bottom, lessThanOrEqualTo(value.top));
    expect(
      tester.widget<Text>(find.text('VITESSE')).style,
      AppTypography.statLabel,
    );
    final valueStyle = tester.widget<Text>(find.text('9 m')).style!;
    expect(valueStyle.fontSize, 15);
    expect(valueStyle.fontWeight, FontWeight.w800);
    expect(valueStyle.height, 1.1);
  });

  testWidgets('valeur textuelle : 13/800, interligne 1,1', (tester) async {
    await _pump(
      tester,
      const StatTile(label: 'DISCRÉTION', value: 'Normale', textValue: true),
    );
    final style = tester.widget<Text>(find.text('Normale')).style!;
    expect(style.fontSize, 13);
    expect(style.fontWeight, FontWeight.w800);
    expect(style.height, 1.1);
  });

  testWidgets('emphase : bordure et valeur goldEnd (décision A, D405)', (
    tester,
  ) async {
    await _pump(
      tester,
      const StatTile(
        label: 'INSPIRATION',
        value: '✓',
        variant: StatTileVariant.emphasized,
      ),
    );
    expect(_borderColor(tester), AppColors.goldEnd);
    expect((_decoration(tester).border! as Border).top.width, 2);
    expect(_textColor(tester, '✓'), AppColors.goldEnd);
  });

  // Inspiration (ticket Project #7 #420) : le caractère « ✓ » dépendait de la
  // police de repli du téléphone.
  testWidgets('glyphe à la place de la valeur : même ligne, couleur et lecture '
      'que le texte', (tester) async {
    // Hauteurs de ligne arrondies : elles dépendent de la vraie police.
    await loadAppFonts();
    final handle = tester.ensureSemantics();
    await _pump(tester, const StatTile(label: 'INSPIRATION', value: '—'));
    final label = tester.getRect(find.text('INSPIRATION'));
    final text = tester.getRect(find.text('—'));

    await _pump(
      tester,
      const StatTile(
        label: 'INSPIRATION',
        value: '✓',
        valueGlyph: SheetGlyph.check,
        variant: StatTileVariant.emphasized,
      ),
    );
    final glyph = tester.widget<SheetGlyphIcon>(find.byType(SheetGlyphIcon));
    expect(glyph.glyph, SheetGlyph.check);
    expect(glyph.size, 15);
    expect(glyph.color, AppColors.goldEnd);
    expect(find.text('✓'), findsNothing);
    expect(tester.getRect(find.text('INSPIRATION')), label);
    final drawn = tester.getRect(find.byType(SheetGlyphIcon));
    expect(drawn.center.dy, closeTo(text.center.dy, 0.5));
    expect(drawn.center.dx, closeTo(45, 0.01));
    expect(
      tester.getSemantics(find.byType(SheetGlyphIcon)).label,
      contains('✓'),
    );
    handle.dispose();
  });

  testWidgets('alerte, plein, discret', (tester) async {
    await _pump(
      tester,
      const StatTile(
        label: 'HARMONISÉS',
        value: '4 / 3',
        variant: StatTileVariant.alert,
      ),
    );
    expect(_borderColor(tester), AppColors.accentBrick);
    expect(_textColor(tester, '4 / 3'), AppColors.accentBrick);

    await _pump(
      tester,
      const StatTile(
        label: 'HARMONISÉS',
        value: '3 / 3',
        variant: StatTileVariant.full,
      ),
    );
    expect(_borderColor(tester), AppColors.accentViolet);
    expect(_textColor(tester, '3 / 3'), AppColors.textPrimary);

    await _pump(
      tester,
      const StatTile(
        label: 'HARMONISÉS',
        value: '0 / 3',
        variant: StatTileVariant.muted,
      ),
    );
    expect(_borderColor(tester), AppColors.woodLight);
    expect(_textColor(tester, '0 / 3'), AppColors.textMuted);
  });

  testWidgets('suffixe 11/700 sarcelle, à 4 de la valeur', (tester) async {
    await _pump(
      tester,
      const StatTile(label: 'CA', value: '17', valueSuffix: '+2'),
    );
    final style = tester.widget<Text>(find.text('+2')).style!;
    expect(style.fontSize, 11);
    expect(style.fontWeight, FontWeight.w700);
    expect(style.color, AppColors.accentTeal);
    expect(
      tester.getRect(find.text('+2')).left -
          tester.getRect(find.text('17')).right,
      closeTo(4, 0.01),
    );
  });

  testWidgets('cliquable sur toute la tuile', (tester) async {
    var taps = 0;
    await _pump(
      tester,
      StatTile(label: 'INITIATIVE', value: '+2', onTap: () => taps++),
    );
    final rect = tester.getRect(find.byType(StatTile));
    await tester.tapAt(rect.topLeft + const Offset(3, 3));
    expect(taps, 1);
    expect(find.byType(InkWell), findsOneWidget);
  });

  testWidgets('sans onTap : aucun InkWell', (tester) async {
    await _pump(tester, const StatTile(label: 'CA', value: '15'));
    expect(find.byType(InkWell), findsNothing);
  });

  // Vue partagée : seule INITIATIVE est cliquable dans la rangée, elle-même
  // dans un `ListView`. Sans nœud propre, son action s'étend à toute la
  // rangée, annoncée d'un bloc.
  testWidgets('lecteur d’écran : une tuile cliquable est un bouton à part de '
      'ses voisines', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      ListView(
        children: [
          Row(
            children: [
              const Expanded(
                child: StatTile(label: 'VITESSE', value: '9 m'),
              ),
              Expanded(
                child: StatTile(label: 'INITIATIVE', value: '+2', onTap: () {}),
              ),
            ],
          ),
        ],
      ),
    );
    final initiative = tester.getSemantics(find.text('INITIATIVE'));
    expect(initiative, isSemantics(isButton: true, hasTapAction: true));
    expect(initiative.label, isNot(contains('VITESSE')));
    expect(
      tester.getSemantics(find.text('VITESSE')),
      isSemantics(hasTapAction: false),
    );
    handle.dispose();
  });

  testWidgets('libellé et valeur centrés, écart 1', (tester) async {
    await _pump(tester, const StatTile(label: 'CA', value: '15'));
    final tile = tester.getRect(find.byType(StatTile));
    final label = tester.getRect(find.text('CA'));
    final value = tester.getRect(find.text('15'));
    expect(label.center.dx, closeTo(tile.center.dx, 0.01));
    expect(value.center.dx, closeTo(tile.center.dx, 0.01));
    expect(value.top - label.bottom, closeTo(1, 0.01));
    expect(label.top - tile.top, closeTo(tile.bottom - value.bottom, 0.01));
  });

  testWidgets('rangée : écart de 8 entre tuiles', (tester) async {
    await _pump(
      tester,
      const SizedBox(
        width: 200,
        child: Row(
          children: [
            Expanded(
              child: StatTile(label: 'A', value: '1'),
            ),
            SizedBox(width: AppSpacing.statTileGap),
            Expanded(
              child: StatTile(label: 'B', value: '2'),
            ),
          ],
        ),
      ),
    );
    final tiles = find.byType(StatTile);
    final first = tester.getRect(tiles.at(0));
    final second = tester.getRect(tiles.at(1));
    expect(second.left - first.right, 8);
  });

  for (final scale in [2.0, 3.0]) {
    testWidgets('grande police x$scale à 320 dp : 4 tuiles sans débordement, '
        'hauteur 44', (tester) async {
      await pumpScaled(
        tester,
        const SizedBox(
          width: 320 - 32,
          child: Row(
            children: [
              Expanded(
                child: StatTile(label: 'VITESSE', value: '9 m'),
              ),
              SizedBox(width: AppSpacing.statTileGap),
              Expanded(
                child: StatTile(label: 'CA', value: '15', valueSuffix: '+2'),
              ),
              SizedBox(width: AppSpacing.statTileGap),
              Expanded(
                child: StatTile(label: 'INITIATIVE', value: '+2'),
              ),
              SizedBox(width: AppSpacing.statTileGap),
              Expanded(
                child: StatTile(
                  label: 'INSPIRATION',
                  value: '✓',
                  variant: StatTileVariant.emphasized,
                ),
              ),
            ],
          ),
        ),
        scale: scale,
        surface: const Size(320, 800),
      );
      expect(tester.takeException(), isNull);
      for (final element in find.byType(StatTile).evaluate()) {
        expect(tester.getSize(find.byWidget(element.widget)).height, 44);
      }
    });
  }
}
