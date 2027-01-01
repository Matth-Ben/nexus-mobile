// Tests de `SheetListRow`, `SheetRowIconTile`, `SheetRowMarker` et
// `SheetSubCard` (T3 de `docs/audit-maquettes-fiche-v3.md`, ticket Project
// #7 #416) : `V3Sac.dc.html:60-67`, `V3Perso.dc.html:195-207`,
// `V3AptAptitudes.dc.html:40-59`.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/theme/app_typography.dart';
import 'package:personnages/core/widgets/dashed_border_painter.dart';
import 'package:personnages/core/widgets/sheet_auto_stack.dart';
import 'package:personnages/core/widgets/sheet_badge.dart';
import 'package:personnages/core/widgets/sheet_card.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';
import 'package:personnages/core/widgets/sheet_list_row.dart';
import 'package:personnages/core/widgets/sheet_sub_card.dart';

import 'display_scale_helpers.dart';
import '../../support/sheet_glyph_finders.dart';

Future<void> _pump(WidgetTester tester, Widget child) {
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(width: 340, child: child),
        ),
      ),
    ),
  );
}

BoxDecoration _decorationOf(WidgetTester tester, Finder finder) =>
    tester
            .widget<Container>(
              find
                  .descendant(of: finder, matching: find.byType(Container))
                  .first,
            )
            .decoration!
        as BoxDecoration;

/// [text] tient sur une seule ligne et y est coupé par une ellipse.
void _expectEllipsedOnOneLine(WidgetTester tester, String text) {
  final widget = tester.widget<Text>(find.text(text));
  expect(widget.maxLines, 1, reason: text);
  expect(widget.overflow, TextOverflow.ellipsis, reason: text);
  final paragraph = tester.renderObject<RenderParagraph>(
    find.descendant(of: find.text(text), matching: find.byType(RichText)),
  );
  expect(paragraph.didExceedMaxLines, isTrue, reason: text);
}

const _longTitle = 'Bâton de sorcier de la confrérie des mages oubliés';
const _longSubtitle =
    'Objet merveilleux · harmonisation requise par un lanceur de sorts';

void main() {
  group('SheetListRow (deux lignes)', () {
    testWidgets('titre et sous-titre longs : une ligne chacun, en ellipse', (
      tester,
    ) async {
      await _pump(
        tester,
        const SheetListRow(
          title: _longTitle,
          subtitle: _longSubtitle,
          leading: SheetRowIconTile(
            icon: Icons.gavel,
            color: AppColors.accentViolet,
          ),
        ),
      );
      _expectEllipsedOnOneLine(tester, _longTitle);
      _expectEllipsedOnOneLine(tester, _longSubtitle);
    });

    testWidgets(
      'bouton à droite : 6 après les pastilles, 9 après le texte sans '
      'pastille, et il garde son propre tap',
      (tester) async {
        final taps = <String>[];
        Widget row({required bool badge}) => SheetListRow(
          title: 'Trait de feu',
          marker: const SheetRowMarker.minorSpell('M'),
          trailing: [
            if (badge)
              const SheetBadge('1d10', variant: SheetBadgeVariant.filled),
          ],
          action: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => taps.add('lancer'),
            child: const SizedBox.square(
              key: ValueKey('action'),
              dimension: 26,
            ),
          ),
          onTap: () => taps.add('ligne'),
        );
        final action = find.byKey(const ValueKey('action'));

        await _pump(tester, row(badge: true));
        expect(
          tester.getRect(action).left -
              tester.getRect(find.byType(SheetBadge)).right,
          6,
        );
        expect(
          tester.getRect(action).right,
          tester.getRect(find.byType(SheetListRow)).right,
        );
        await tester.tap(action);
        await tester.tap(find.text('Trait de feu'));
        expect(taps, ['lancer', 'ligne']);

        await _pump(tester, row(badge: false));
        final column = find
            .ancestor(
              of: find.text('Trait de feu'),
              matching: find.byType(Expanded),
            )
            .first;
        expect(tester.getRect(action).left - tester.getRect(column).right, 9);
      },
    );

    testWidgets('tuile 30, écart 9, padding vertical 5, styles de texte', (
      tester,
    ) async {
      await _pump(
        tester,
        const SheetListRow(
          title: 'Marteau de guerre',
          subtitle: 'Corps à corps · contondant',
          leading: SheetRowIconTile(
            icon: Icons.gavel,
            color: AppColors.accentBrick,
          ),
          trailing: [
            SheetBadge('+7', variant: SheetBadgeVariant.strong),
            SheetBadge('1d8+4', variant: SheetBadgeVariant.filled),
          ],
        ),
      );

      final tile = tester.getRect(find.byType(SheetRowIconTile));
      expect(tile.size, const Size(30, 30));
      final title = tester.getRect(find.text('Marteau de guerre'));
      expect(title.left - tile.right, 9);
      final row = tester.getRect(find.byType(SheetListRow));
      // Padding 5 en haut, tuile 30, padding 5 + séparateur 1 en bas.
      expect(tile.top - row.top, 5);
      expect(row.height, 30 + 5 + 5 + 1);

      expect(
        tester.widget<Text>(find.text('Marteau de guerre')).style,
        AppTypography.rowTitle,
      );
      expect(
        tester.widget<Text>(find.text('Corps à corps · contondant')).style,
        AppTypography.rowSubtitle,
      );
      final badges = find.byType(SheetBadge);
      expect(
        tester.getRect(badges.at(1)).left - tester.getRect(badges.at(0)).right,
        5,
      );
    });

    testWidgets('rond 22 : padding vertical 4', (tester) async {
      await _pump(
        tester,
        const SheetListRow(
          title: 'Acide fusant',
          subtitle: 'Action · 18 m',
          marker: SheetRowMarker.minorSpell('M'),
          showDivider: false,
        ),
      );
      final marker = tester.getRect(find.byType(SheetRowMarker));
      expect(marker.size, const Size(22, 22));
      final row = tester.getRect(find.byType(SheetListRow));
      // Texte plus haut que le rond : le padding se lit sous le texte.
      final texts = tester.getRect(
        find
            .descendant(
              of: find.byType(SheetListRow),
              matching: find.byType(Column),
            )
            .first,
      );
      expect(texts.top - row.top, 4);
    });

    testWidgets('rond enveloppé : toujours 4', (tester) async {
      await _pump(
        tester,
        const SheetListRow(
          title: 'Acide fusant',
          marker: Tooltip(
            message: 'Sort mineur',
            child: SheetRowMarker.minorSpell('M'),
          ),
          showDivider: false,
        ),
      );
      final row = tester.getRect(find.byType(SheetListRow));
      expect(row.height, 22 + 2 * 4);
      expect(tester.getRect(find.byType(SheetRowMarker)).top - row.top, 4);
    });

    testWidgets('chevron : 9 après le texte, 6 après une pastille ou un bouton '
        '(V3Sorts.dc.html:80, :88)', (tester) async {
      Future<double> gapTo(Widget row, Finder before) async {
        await _pump(tester, row);
        return tester.getRect(findSheetGlyph(SheetGlyph.chevron)).left -
            tester.getRect(before).right;
      }

      // Bloc de texte, tête comprise : tout ce qui précède le chevron.
      final texts = find
          .descendant(
            of: find.byType(SheetListRow),
            matching: find.byType(Expanded),
          )
          .first;
      expect(
        await gapTo(
          const SheetListRow(title: 'Lumière', showChevron: true),
          texts,
        ),
        9,
      );
      expect(
        await gapTo(
          const SheetListRow(
            title: 'Glas',
            trailing: [SheetBadge('2d12')],
            showChevron: true,
          ),
          find.byType(SheetBadge),
        ),
        6,
      );
      expect(
        await gapTo(
          const SheetListRow(
            title: 'Glas',
            action: SizedBox.square(key: ValueKey('action'), dimension: 26),
            showChevron: true,
          ),
          find.byKey(const ValueKey('action')),
        ),
        6,
      );
      expect(await gapTo(SheetListRow.compact(title: 'Incantation'), texts), 8);
    });

    testWidgets('séparateur rowDivider sauf showDivider: false', (
      tester,
    ) async {
      await _pump(tester, const SheetListRow(title: 'A'));
      final decorated = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(SheetListRow),
              matching: find.byType(Container),
            )
            .first,
      );
      final border = (decorated.decoration! as BoxDecoration).border! as Border;
      expect(border.bottom.color, AppColors.rowDivider);
      expect(border.bottom.width, 1);

      await _pump(tester, const SheetListRow(title: 'A', showDivider: false));
      final plain = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(SheetListRow),
              matching: find.byType(Container),
            )
            .first,
      );
      expect(plain.decoration, isNull);
    });

    testWidgets('toute la ligne est cliquable, sans hauteur minimale 44 '
        '(décision B)', (tester) async {
      var taps = 0;
      await _pump(tester, SheetListRow(title: 'Bouclier', onTap: () => taps++));
      final row = tester.getRect(find.byType(SheetListRow));
      expect(row.height, lessThan(44));
      await tester.tapAt(row.centerRight - const Offset(4, 0));
      expect(taps, 1);
    });

    testWidgets('un seul libellé sémantique : titre et sous-titre', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        SheetListRow(
          title: 'Bouclier',
          subtitle: 'Main secondaire',
          onTap: () {},
        ),
      );
      expect(
        find.bySemanticsLabel(RegExp('^Bouclier, Main secondaire')),
        findsOneWidget,
      );
      handle.dispose();
    });
  });

  group('titleBadge (V3Sorts.dc.html:85, :115)', () {
    setUpAll(loadAppFonts);

    SheetListRow row(String title, Widget badge) => SheetListRow(
      title: title,
      subtitle: 'Enchantement · action',
      titleBadge: badge,
      marker: const SheetRowMarker.level('1'),
      trailing: const [SheetBadge('DD 15', variant: SheetBadgeVariant.strong)],
      onTap: () {},
    );

    RenderParagraph paragraph(WidgetTester tester, String text) =>
        tester.renderObject<RenderParagraph>(
          find.descendant(of: find.text(text), matching: find.byType(RichText)),
        );

    for (final (name, badge) in [
      ('C', const SheetBadge.concentration('C')),
      ('Aasimar', const SheetBadge.origin('Aasimar')),
    ]) {
      testWidgets('« $name » : à une espace du titre, ligne de base relevée '
          'de 1, sans agrandir la ligne', (tester) async {
        await _pump(tester, row('Héroïsme', badge));
        final title = tester.getRect(find.text('Héroïsme'));
        final chip = tester.getRect(find.byWidget(badge));
        final space = TextPainter(
          text: TextSpan(text: '\u00A0', style: AppTypography.rowTitle),
          textDirection: TextDirection.ltr,
        )..layout();
        addTearDown(space.dispose);
        expect(chip.left - title.right, closeTo(space.width, 0.05));

        double baseline(String text) =>
            tester.getRect(find.text(text)).top +
            paragraph(tester, text).getDryBaseline(
              paragraph(tester, text).constraints,
              TextBaseline.alphabetic,
            )!;
        expect(baseline('Héroïsme') - baseline(name), closeTo(1, 0.3));
        // 15 (titre) + 13 (sous-titre) + 2 × 4 + 1 (séparateur).
        expect(tester.getRect(find.byType(SheetListRow)).height, 37);
      });

      for (final scale in [1.0, 1.4]) {
        testWidgets('« $name » x$scale, titre long : le titre s’ellipse, le '
            'badge reste entier', (tester) async {
          await pumpScaled(
            tester,
            // Assez large pour garder 80 × l'échelle au titre.
            SizedBox(width: 300, child: row(_longTitle, badge)),
            scale: scale,
            surface: const Size(360, 800),
          );
          expect(tester.takeException(), isNull);
          _expectEllipsedOnOneLine(tester, _longTitle);
          final label = paragraph(tester, name);
          expect(label.didExceedMaxLines, isFalse);
          expect(
            label.size.width,
            closeTo(label.getMaxIntrinsicWidth(double.infinity), 0.01),
          );
          expect(
            tester.getRect(find.byWidget(badge)).left,
            greaterThan(tester.getRect(find.text(_longTitle)).right),
          );
        });
      }
    }

    testWidgets('lecteur d’écran : le libellé du badge et celui du rond sont '
        'lus avec la ligne, jamais leur texte brut', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        SheetListRow(
          title: 'Héroïsme',
          subtitle: 'Enchantement · action',
          titleBadge: Semantics(
            label: 'Concentration',
            excludeSemantics: true,
            child: const SheetBadge.concentration('C'),
          ),
          marker: const SheetRowMarker.level('1', semanticsLabel: 'Niveau 1'),
          onTap: () {},
        ),
      );
      expect(
        tester.getSemantics(find.text('Héroïsme')),
        isSemantics(
          label: 'Niveau 1\nHéroïsme, Enchantement · action\nConcentration',
          isButton: true,
          hasTapAction: true,
        ),
      );

      // Sans libellé, le rond ne dit rien.
      await _pump(
        tester,
        const SheetListRow(
          title: 'Acide fusant',
          marker: SheetRowMarker.minorSpell('M'),
        ),
      );
      expect(
        tester.getSemantics(find.text('Acide fusant')).label,
        'Acide fusant',
      );
      handle.dispose();
    });
  });

  group('SheetListRow.compact', () {
    testWidgets('hauteur 30, écart 8, 12,5/500, badge puis chevron', (
      tester,
    ) async {
      await _pump(
        tester,
        SheetListRow.compact(
          title: 'Incantation',
          badge: const SheetBadge('Niv. 1'),
          onTap: () {},
        ),
      );
      final row = tester.getRect(find.byType(SheetListRow));
      expect(row.height, 30);
      final style = tester.widget<Text>(find.text('Incantation')).style!;
      expect(style, AppTypography.rowTitleCompact);
      expect(style.fontSize, 12.5);
      expect(style.fontWeight, FontWeight.w500);
      final badge = tester.getRect(find.byType(SheetBadge));
      final chevron = tester.getRect(findSheetGlyph(SheetGlyph.chevron));
      expect(chevron.left - badge.right, 8);
      final icon = tester.widget<SheetGlyphIcon>(
        findSheetGlyph(SheetGlyph.chevron),
      );
      expect(icon.size, 12);
      expect(icon.color, AppColors.textMuted);
    });
  });

  testWidgets('SheetRowIconTile : rayon 6, icône Material textOnWood de 14 (16 '
      'en sous-carte), glyphe de 17, fond d’accent', (tester) async {
    await _pump(
      tester,
      const Row(
        children: [
          SheetRowIconTile(icon: Icons.gavel, color: AppColors.accentBrick),
          SheetRowIconTile.subCard(
            icon: Icons.shield,
            color: AppColors.accentBlue,
          ),
          SheetRowIconTile.glyph(
            glyph: SheetGlyph.bag,
            color: AppColors.woodMedium,
          ),
        ],
      ),
    );
    final glyph = tester.widget<SheetGlyphIcon>(find.byType(SheetGlyphIcon));
    expect((glyph.size, glyph.color), (17, AppColors.textOnWood));
    for (final (index, icon, size, color) in [
      (0, Icons.gavel, 14.0, AppColors.accentBrick),
      (1, Icons.shield, 16.0, AppColors.accentBlue),
    ]) {
      final decoration = _decorationOf(
        tester,
        find.byType(SheetRowIconTile).at(index),
      );
      expect(decoration.color, color);
      expect(decoration.borderRadius, BorderRadius.circular(6));
      final widget = tester.widget<Icon>(find.byIcon(icon));
      expect(widget.size, size);
      expect(widget.color, AppColors.textOnWood);
    }
  });

  testWidgets('SheetRowIconTile.dashed (FicheInventaire.dc.html:118-119) : '
      '30×30, fond parchmentCardAlt, pointillé 2 placeholder dans la tuile, '
      'icône de 14 ou glyphe de 17 dans la couleur donnée', (tester) async {
    await _pump(
      tester,
      const Row(
        children: [
          SheetRowIconTile.dashed(
            icon: Icons.add,
            color: AppColors.placeholder,
          ),
          SheetRowIconTile.dashed(
            glyph: SheetGlyph.potion,
            color: AppColors.accentTeal,
          ),
        ],
      ),
    );
    for (var i = 0; i < 2; i++) {
      final tile = find.byType(SheetRowIconTile).at(i);
      expect(tester.getSize(tile), const Size.square(30));
      final outline = find.descendant(
        of: tile,
        matching: find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is DashedBorderPainter,
        ),
      );
      final painter =
          tester.widget<CustomPaint>(outline).painter! as DashedBorderPainter;
      expect(painter.color, AppColors.placeholder);
      expect(painter.strokeWidth, 2);
      // Trait rentré de 1 : son bord extérieur est celui de la tuile (rayon 6).
      expect(tester.getSize(outline), const Size.square(28));
      expect(painter.borderRadius, 5);
      final decoration = _decorationOf(tester, tile);
      expect(decoration.color, AppColors.parchmentCardAlt);
      expect(decoration.borderRadius, BorderRadius.circular(6));
    }
    final icon = tester.widget<Icon>(find.byIcon(Icons.add));
    expect((icon.size, icon.color), (14, AppColors.placeholder));
    final glyph = tester.widget<SheetGlyphIcon>(
      find.byWidgetPredicate(
        (w) => w is SheetGlyphIcon && w.glyph == SheetGlyph.potion,
      ),
    );
    expect((glyph.size, glyph.color), (17, AppColors.accentTeal));
  });

  group('SheetRowMarker', () {
    testWidgets('sort mineur et niveau : fond, bordure 1,5, texte', (
      tester,
    ) async {
      await _pump(
        tester,
        const Row(
          children: [SheetRowMarker.minorSpell('M'), SheetRowMarker.level('1')],
        ),
      );
      for (final (index, label, background, border, size, color) in [
        (
          0,
          'M',
          AppColors.parchmentCardAlt,
          AppColors.woodLight,
          9.0,
          AppColors.abilityModifierPillText,
        ),
        (
          1,
          '1',
          AppColors.accentBlue,
          AppColors.accentBlueDark,
          10.0,
          AppColors.textOnWood,
        ),
      ]) {
        final decoration = _decorationOf(
          tester,
          find.byType(SheetRowMarker).at(index),
        );
        expect(decoration.shape, BoxShape.circle);
        expect(decoration.color, background);
        expect(decoration.border, Border.all(color: border, width: 1.5));
        final style = tester.widget<Text>(find.text(label)).style!;
        expect(style.fontFamily, 'WorkSans');
        expect(style.fontSize, size);
        expect(style.fontWeight, FontWeight.w800);
        expect(style.color, color);
      }
    });

    testWidgets('statuts doré, sarcelle, pointillé : fond, bordure, icône', (
      tester,
    ) async {
      await _pump(
        tester,
        const Row(
          children: [
            SheetRowMarker.gold(SheetGlyph.bookmark),
            SheetRowMarker.teal(SheetGlyph.lock),
            SheetRowMarker.dashed(glyph: SheetGlyph.bookmarkOutline),
          ],
        ),
      );
      final gold = _decorationOf(tester, find.byType(SheetRowMarker).at(0));
      expect(gold.gradient, AppColors.primaryButtonGradient);
      expect(gold.border, Border.all(color: AppColors.woodLight, width: 1.5));
      final teal = _decorationOf(tester, find.byType(SheetRowMarker).at(1));
      expect(teal.color, AppColors.activeSlotBadgeBackground);
      expect(teal.border, Border.all(color: AppColors.accentTeal, width: 1.5));
      final dashed = find.byType(SheetRowMarker).at(2);
      expect(
        find.descendant(of: dashed, matching: find.byType(Container)),
        findsNothing,
      );
      final painter =
          tester
                  .widget<CustomPaint>(
                    find.descendant(
                      of: dashed,
                      matching: find.byWidgetPredicate(
                        (widget) =>
                            widget is CustomPaint &&
                            widget.painter is DashedBorderPainter,
                      ),
                    ),
                  )
                  .painter!
              as DashedBorderPainter;
      expect(painter.color, AppColors.placeholder);
      expect(painter.strokeWidth, 1.5);
      expect(painter.shape, BoxShape.circle);
      expect((painter.dashLength, painter.dashCount), (3, 18));

      for (final (index, (glyph, size, color)) in [
        (SheetGlyph.bookmark, 13.0, AppColors.woodDark),
        (SheetGlyph.lock, 12.0, AppColors.activeSlotBadgeText),
        (SheetGlyph.bookmarkOutline, 13.0, AppColors.placeholder),
      ].indexed) {
        final widget = tester.widget<SheetGlyphIcon>(
          find.byType(SheetGlyphIcon).at(index),
        );
        expect(widget.glyph, glyph);
        expect(widget.size, size);
        expect(widget.color, color);
      }
    });

    testWidgets('niveau 22 bleu, statuts 26', (tester) async {
      await _pump(
        tester,
        const Row(
          children: [
            SheetRowMarker.level('1'),
            SheetRowMarker.gold(SheetGlyph.bookmark),
            SheetRowMarker.teal(SheetGlyph.lock),
            SheetRowMarker.dashed(),
          ],
        ),
      );
      final markers = find.byType(SheetRowMarker);
      expect(tester.getSize(markers.at(0)), const Size(22, 22));
      for (var i = 1; i < 4; i++) {
        expect(tester.getSize(markers.at(i)), const Size(26, 26));
      }
      final level = tester.widget<Text>(find.text('1')).style!;
      expect(level.fontSize, 10);
      expect(level.color, AppColors.textOnWood);
    });
  });

  group('SheetSubCard', () {
    testWidgets('fond parchmentBg, bordure 1,5 dividerMuted, rayon 7, '
        'padding 6/8, marge basse 6', (tester) async {
      await _pump(
        tester,
        const SheetSubCard(
          title: 'Bricolage magique',
          subtitle: 'Action · 1 objet actif sur 4',
          leading: SheetRowIconTile.subCard(
            icon: Icons.auto_fix_high,
            color: AppColors.accentViolet,
          ),
        ),
      );
      final container = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(SheetSubCard),
              matching: find.byType(Container),
            )
            .first,
      );
      final decoration = container.decoration! as BoxDecoration;
      expect(decoration.color, AppColors.parchmentBg);
      expect(decoration.borderRadius, BorderRadius.circular(7));
      final border = decoration.border! as Border;
      expect(border.top.color, AppColors.dividerMuted);
      expect(border.top.width, 1.5);
      expect(
        container.padding,
        const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      );
      expect(tester.getSize(find.byType(SheetRowIconTile)), const Size(28, 28));
      final card = tester.getRect(find.byType(SheetSubCard));
      final box = tester.getRect(find.byWidget(container));
      expect(card.bottom - box.bottom, 6);
    });

    testWidgets('écart 9 de part et d’autre du texte, rowTitle/rowSubtitle en '
        'ellipse, tap sur toute la sous-carte', (tester) async {
      var taps = 0;
      await _pump(
        tester,
        SheetSubCard(
          title: _longTitle,
          subtitle: _longSubtitle,
          leading: const SheetRowIconTile.subCard(
            icon: Icons.auto_fix_high,
            color: AppColors.accentViolet,
          ),
          trailing: const SheetBadge('Utilisée'),
          onTap: () => taps++,
        ),
      );
      final title = find.text(_longTitle);
      expect(tester.widget<Text>(title).style, AppTypography.rowTitle);
      expect(
        tester.widget<Text>(find.text(_longSubtitle)).style,
        AppTypography.rowSubtitle,
      );
      _expectEllipsedOnOneLine(tester, _longTitle);
      _expectEllipsedOnOneLine(tester, _longSubtitle);

      final texts = tester.getRect(
        find.ancestor(of: title, matching: find.byType(Expanded)).first,
      );
      final icon = tester.getRect(find.byType(SheetRowIconTile));
      final badge = tester.getRect(find.byType(SheetBadge));
      expect(texts.left - icon.right, 9);
      expect(badge.left - texts.right, 9);

      final box = tester.getRect(find.byType(InkWell));
      await tester.tapAt(box.topLeft + const Offset(4, 4));
      await tester.tapAt(badge.center);
      expect(taps, 2);
    });
  });

  testWidgets('SheetSubCard(showBottomGap: false) : aucune marge basse '
      '(V3AptAptitudes.dc.html:136)', (tester) async {
    await _pump(
      tester,
      const SheetSubCard(title: 'Braise du géant du feu', showBottomGap: false),
    );
    expect(
      tester.getRect(find.byType(SheetSubCard)).bottom,
      tester
          .getRect(
            find
                .descendant(
                  of: find.byType(SheetSubCard),
                  matching: find.byType(DecoratedBox),
                )
                .first,
          )
          .bottom,
    );
  });

  group('SheetSubCard(wraps: true) (ticket Project #7 #417)', () {
    const trailing = SizedBox(key: Key('trailing'), width: 124, height: 44);
    Rect trailingRect(WidgetTester tester) =>
        tester.getRect(find.byKey(const Key('trailing')));
    void expectWhole(WidgetTester tester, String text) => expect(
      tester
          .renderObject<RenderParagraph>(
            find.descendant(
              of: find.text(text),
              matching: find.byType(RichText),
            ),
          )
          .didExceedMaxLines,
      isFalse,
      reason: text,
    );

    testWidgets('texte sur plusieurs lignes sans ellipse, trailing à 10', (
      tester,
    ) async {
      await _pump(
        tester,
        const SheetSubCard(
          title: _longTitle,
          subtitle: _longSubtitle,
          wraps: true,
          trailing: trailing,
        ),
      );
      expectWhole(tester, _longTitle);
      expectWhole(tester, _longSubtitle);
      final texts = tester.getRect(
        find
            .ancestor(
              of: find.text(_longTitle),
              matching: find.byType(Expanded),
            )
            .first,
      );
      expect(trailingRect(tester).left - texts.right, 10);
    });

    testWidgets('×1,5 : trailing 6 sous le texte, calé à gauche', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _pump(
        tester,
        const SheetSubCard(
          title: 'Guerrier',
          subtitle: 'Sous-titre',
          wraps: true,
          trailing: trailing,
        ),
      );
      final subtitle = tester.getRect(find.text('Sous-titre'));
      expect(trailingRect(tester).left, subtitle.left);
      expect(trailingRect(tester).top - subtitle.bottom, closeTo(6, 0.01));
    });
  });

  // Dans un `ListView`, deux éléments à la suite, comme dans une carte : sans
  // nœud propre, tout se fond en un seul élément cliquable.
  group('lecteur d’écran', () {
    final taps = <String>[];
    setUp(taps.clear);

    // Les deux façons de poser une cible dans la ligne : un bouton Material
    // et un simple `GestureDetector` sans rôle.
    final builders =
        <String, Widget Function(String, {required bool tappable})>{
          'SheetListRow, bouton dans trailing': (title, {required tappable}) =>
              SheetListRow(
                title: title,
                subtitle: 'Main secondaire',
                trailing: [
                  const SheetBadge('+2 CA'),
                  IconButton(
                    tooltip: 'Retirer $title',
                    icon: const Icon(Icons.close),
                    onPressed: () => taps.add('retirer $title'),
                  ),
                ],
                onTap: tappable ? () => taps.add(title) : null,
              ),
          'SheetListRow, bouton dans action': (title, {required tappable}) =>
              SheetListRow(
                title: title,
                subtitle: 'Main secondaire',
                trailing: const [SheetBadge('+2 CA')],
                action: GestureDetector(
                  onTap: () => taps.add('retirer $title'),
                  child: Text('Retirer $title'),
                ),
                onTap: tappable ? () => taps.add(title) : null,
              ),
          'SheetSubCard, bouton dans trailing': (title, {required tappable}) =>
              SheetSubCard(
                title: title,
                subtitle: 'Main secondaire',
                trailing: IconButton(
                  tooltip: 'Retirer $title',
                  icon: const Icon(Icons.close),
                  onPressed: () => taps.add('retirer $title'),
                ),
                onTap: tappable ? () => taps.add(title) : null,
              ),
        };

    for (final MapEntry(key: name, value: build) in builders.entries) {
      for (final tappable in [true, false]) {
        testWidgets('$name : ligne ${tappable ? 'bouton' : 'sans action'} et '
            'bouton interne, éléments distincts', (tester) async {
          final handle = tester.ensureSemantics();
          await _pump(
            tester,
            ListView(
              children: [
                for (final title in ['Bouclier', 'Épée'])
                  build(title, tappable: tappable),
              ],
            ),
          );
          for (final title in ['Bouclier', 'Épée']) {
            final row = tester.getSemantics(find.text(title));
            expect(
              row,
              isSemantics(isButton: tappable, hasTapAction: tappable),
              reason: title,
            );
            expect(row.label, startsWith(title));
            expect(row.label, contains('Main secondaire'));
            expect(row.label, isNot(contains('Retirer')));
            expect('Main secondaire'.allMatches(row.label), hasLength(1));

            if (tappable) {
              tester.semantics.tap(find.semantics.byLabel(row.label));
            }
            final inner = find.semantics.byPredicate(
              (node) =>
                  node.label == 'Retirer $title' ||
                  node.tooltip == 'Retirer $title',
            );
            expect(inner, findsOne, reason: title);
            // Un nœud fondu dans la ligne n'est pas transmis au lecteur
            // d'écran, même si le test le trouve.
            expect(
              inner.evaluate().single.isMergedIntoParent,
              isFalse,
              reason: title,
            );
            tester.semantics.tap(inner);
          }
          expect(taps, [
            for (final title in ['Bouclier', 'Épée']) ...[
              if (tappable) title,
              'retirer $title',
            ],
          ]);
          handle.dispose();
        });
      }
    }
  });

  group('note et action de la tuile (ticket #416)', () {
    setUpAll(loadAppFonts);

    // Dans une `SheetCard` : elle porte les zones de tap étendues.
    Future<void> pumpRow(WidgetTester tester, SheetListRow row, double scale) =>
        pumpScaled(
          tester,
          SizedBox(
            width: 340,
            child: SheetCard(
              title: 'Armes',
              padding: SheetCardPadding.list,
              child: row,
            ),
          ),
          scale: scale,
        );

    SheetListRow row(List<String> taps, {String? note}) => SheetListRow(
      title: _longTitle,
      subtitle: _longSubtitle,
      note: note,
      leading: const SheetRowIconTile.glyph(
        glyph: SheetGlyph.hammer,
        color: AppColors.accentBrick,
      ),
      leadingAction: SheetRowLeadingAction(
        key: const ValueKey('detail'),
        tooltip: 'Détails',
        onTap: () => taps.add('détail'),
      ),
      trailing: const [SheetBadge('+7'), SheetBadge('1d8+4')],
      onTap: () => taps.add('ligne'),
    );

    testWidgets('note : 13 de plus, accentBrick par défaut, lue avec la '
        'ligne', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpRow(tester, row([]), 1);
      expect(tester.getSize(find.byType(SheetListRow)).height, 41);
      // Textes de 15 + 13 + 13, padding 5 + 5, filet 1.
      await pumpRow(tester, row([], note: 'Non maîtrisé'), 1);
      expect(tester.getSize(find.byType(SheetListRow)).height, 52);
      final note = find.text('Non maîtrisé');
      expect(tester.getSize(note).height, 13);
      expect(
        tester.widget<Text>(note).style,
        AppTypography.rowNote.copyWith(color: AppColors.accentBrick),
      );
      expect(
        tester.getSemantics(find.text(_longTitle)).label,
        startsWith('$_longTitle, $_longSubtitle, Non maîtrisé'),
      );
      handle.dispose();
    });

    testWidgets('toucher la tuile, son écart ou 5 dp dans la marge : son '
        'action ; le reste : celle de la ligne', (tester) async {
      final taps = <String>[];
      await pumpRow(tester, row(taps), 1);
      final tile = tester.getRect(find.byType(SheetRowIconTile));
      final top = tester.getRect(find.byType(SheetListRow)).top;
      for (final point in [
        tile.center,
        // 44 de large : 5 dans la marge de la carte, 30, 9.
        Offset(tile.left - 4.5, tile.center.dy),
        Offset(tile.right + 8.5, tile.center.dy),
        // 40 de haut : la ligne sans son filet.
        Offset(tile.center.dx, top + 0.5),
        Offset(tile.center.dx, top + 39.5),
      ]) {
        await tester.tapAt(point);
      }
      expect(taps, List.filled(5, 'détail'));
      taps.clear();
      await tester.tap(find.text(_longTitle));
      await tester.tap(find.text('+7'));
      expect(taps, ['ligne', 'ligne']);
      // Pas de réponse au double tap ni à l'appui long en attente.
      await tester.pumpAndSettle();
    });

    SheetListRow markerRow(List<String> taps, {bool enabled = true}) =>
        SheetListRow(
          title: 'Soins',
          subtitle: 'Évocation · action · contact',
          marker: const SheetRowMarker.gold(SheetGlyph.bookmark),
          leadingAction: SheetRowLeadingAction(
            key: const ValueKey('toggle'),
            tooltip: 'Ne plus préparer Soins',
            enabled: enabled,
            onTap: () => taps.add('rond'),
          ),
          showChevron: true,
          onTap: () => taps.add('ligne'),
        );

    testWidgets('rond de statut : son action sur toute la hauteur de la ligne, '
        'sa largeur et ses écarts', (tester) async {
      final taps = <String>[];
      await pumpRow(tester, markerRow(taps), 1);
      final marker = tester.getRect(find.byType(SheetRowMarker));
      final row = tester.getRect(find.byType(SheetListRow));
      expect(marker.size, const Size(26, 26));
      expect(row.height, 37);
      for (final point in [
        marker.center,
        Offset(marker.left - 8, marker.center.dy),
        Offset(marker.right + 8, marker.center.dy),
        Offset(marker.center.dx, row.top + 0.5),
        Offset(marker.center.dx, row.bottom - 1.5),
      ]) {
        await tester.tapAt(point);
      }
      expect(taps, List.filled(5, 'rond'));
      taps.clear();
      await tester.tap(find.text('Soins'));
      expect(taps, ['ligne']);
      await tester.pumpAndSettle();
    });

    testWidgets('enabled à false : tête à 0,6, bouton inactif, toucher sans '
        'effet, même sur la ligne', (tester) async {
      final handle = tester.ensureSemantics();
      final taps = <String>[];
      await pumpRow(tester, markerRow(taps), 1);
      final toggle = find.byTooltip('Ne plus préparer Soins');
      expect(
        tester.getSemantics(toggle),
        isSemantics(
          tooltip: 'Ne plus préparer Soins',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      Finder dimmed() => find.ancestor(
        of: find.byType(SheetRowMarker),
        matching: find.byWidgetPredicate(
          (widget) => widget is Opacity && widget.opacity == 0.6,
        ),
      );
      expect(dimmed(), findsNothing);

      await pumpRow(tester, markerRow(taps, enabled: false), 1);
      expect(dimmed(), findsOneWidget);
      expect(
        tester.getSemantics(toggle),
        isSemantics(
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
          hasTapAction: false,
        ),
      );
      await tester.tapAt(tester.getCenter(find.byType(SheetRowMarker)));
      expect(taps, isEmpty);
      await tester.tap(find.text('Soins'));
      expect(taps, ['ligne']);
      await tester.pumpAndSettle();
      handle.dispose();
    });

    for (final scale in [1.5, 2.0, 3.0]) {
      testWidgets('x$scale, mode empilé : textes entiers sans ellipse, tuile '
          'fixe en haut, action de la tuile conservée', (tester) async {
        final taps = <String>[];
        await pumpRow(tester, row(taps, note: 'Non maîtrisé'), scale);
        expect(tester.takeException(), isNull);
        final tile = tester.getRect(find.byType(SheetRowIconTile));
        expect(tile.size, const Size(30, 30));
        expect(tile.top - tester.getRect(find.byType(SheetListRow)).top, 5);
        for (final text in [_longTitle, _longSubtitle, 'Non maîtrisé']) {
          final paragraph = tester.renderObject<RenderParagraph>(
            find.descendant(
              of: find.text(text),
              matching: find.byType(RichText),
            ),
          );
          expect(paragraph.maxLines, isNull, reason: text);
          expectNoSplitWord(paragraph);
        }
        await tester.tap(find.byKey(const ValueKey('detail')));
        await tester.tap(find.text(_longTitle));
        expect(taps, ['détail', 'ligne']);
        await tester.pumpAndSettle();
      });
    }

    testWidgets('x1.4 : encore sur une ligne', (tester) async {
      await pumpRow(tester, row([]), 1.4);
      expect(tester.takeException(), isNull);
      _expectEllipsedOnOneLine(tester, _longTitle);
    });

    testWidgets('titleBadge x2.0 : le titre passe à la ligne, le badge reste '
        'entier', (tester) async {
      await pumpRow(
        tester,
        const SheetListRow(
          title: _longTitle,
          titleBadge: SheetBadge.magic('Infusion'),
        ),
        2,
      );
      expect(tester.takeException(), isNull);
      final badge = tester.widget<SheetBadge>(find.byType(SheetBadge));
      expect(badge.variant, SheetBadgeVariant.violet);
      final paragraph = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.text('Infusion'),
          matching: find.byType(RichText),
        ),
      );
      expect(paragraph.didExceedMaxLines, isFalse);
      expect(
        tester
            .getRect(find.byType(SheetBadge))
            .overlaps(tester.getRect(find.text(_longTitle))),
        isFalse,
      );
    });
  });

  // Pastille violette longue d'un trait racial ou d'une aptitude (« Sort : … »,
  // `V3AptAptitudes.dc.html:116`) sur la largeur utile d'une carte à 320 dp
  // (16 de marge de page, 2 de bordure et 12 de padding de chaque côté).
  group('pastille longue sur 320 dp', () {
    setUpAll(loadAppFonts);
    const badge = 'Sort : Protection contre le mal et le bien';
    const title = 'Résistance céleste';
    final rows = <String, Widget Function(List<Widget>)>{
      'deux lignes': (badges) => SheetListRow(
        title: title,
        subtitle: 'Action · 18 m',
        marker: const SheetRowMarker.level('1'),
        trailing: badges,
        onTap: () {},
      ),
      'compacte': (badges) => SheetListRow.compact(
        title: title,
        badge: badges.single,
        onTap: () {},
      ),
    };
    for (final MapEntry(key: name, value: build) in rows.entries) {
      for (final scale in displayScaleFactors) {
        testWidgets(
          'ligne $name, x$scale : sans débordement, titre et pastille '
          'visibles',
          (tester) async {
            await pumpScaled(
              tester,
              SizedBox(
                width: 320 - 60,
                child: build(const [
                  SheetBadge(badge, variant: SheetBadgeVariant.violet),
                ]),
              ),
              scale: scale,
              surface: const Size(320, 800),
            );

            expect(tester.takeException(), isNull);
            final row = tester.getRect(find.byType(SheetListRow));
            final badgeRect = tester.getRect(find.byType(SheetBadge));
            final titleRect = tester.getRect(find.text(title));
            expect(badgeRect.right, lessThanOrEqualTo(row.right));
            if (name == 'deux lignes') {
              // Empilée dès x1.0, faute de place pour le titre : la pastille
              // est sous le sous-titre, à 4.
              final subtitle = tester.getRect(find.text('Action · 18 m'));
              expect(badgeRect.top - subtitle.bottom, 4);
              expect(badgeRect.left, titleRect.left);
            } else {
              expect(titleRect.right, lessThanOrEqualTo(badgeRect.left));
            }
            expect(titleRect.width, greaterThan(60));
            expect(badgeRect.width, greaterThan(60));
          },
        );
      }
    }

    testWidgets('plusieurs pastilles x3.0 : sous le texte, calées à gauche, '
        'à la ligne si besoin, entières', (tester) async {
      await pumpScaled(
        tester,
        SizedBox(
          width: 320 - 60,
          child: rows['deux lignes']!(const [
            SheetBadge('+11', variant: SheetBadgeVariant.strong),
            SheetBadge('2d10+15', variant: SheetBadgeVariant.filled),
            SheetBadge('Harmonisé'),
          ]),
        ),
        scale: 3,
        surface: const Size(320, 800),
      );

      expect(tester.takeException(), isNull);
      final row = tester.getRect(find.byType(SheetListRow));
      final left = tester.getRect(find.text(title)).left;
      final badges = find.byType(SheetBadge);
      expect(tester.getRect(badges.first).left, left);
      expect(
        tester.getRect(badges.at(1)).left - tester.getRect(badges.first).right,
        5,
      );
      expect(tester.getRect(badges.last).left, left);
      expect(
        tester.getRect(badges.last).top - tester.getRect(badges.first).bottom,
        4,
      );
      expect(tester.getRect(badges.last).right, lessThan(row.right));
      for (final label in ['+11', '2d10+15', 'Harmonisé']) {
        final paragraph = tester.renderObject<RenderParagraph>(
          find.descendant(
            of: find.text(label),
            matching: find.byType(RichText),
          ),
        );
        expect(paragraph.didExceedMaxLines, isFalse, reason: label);
      }
    });

    testWidgets('pastille courte : garde sa largeur, le titre long s’ellipse '
        'à 8 d’elle', (tester) async {
      const long = 'Spécialisation d’artificier et magie des arcanes';
      await pumpScaled(
        tester,
        SizedBox(
          width: 320 - 60,
          child: SheetListRow.compact(
            title: long,
            badge: const SheetBadge('Niv. 3'),
          ),
        ),
        scale: 1,
        surface: const Size(320, 800),
      );

      final badgeRect = tester.getRect(find.byType(SheetBadge));
      final titleRect = tester.getRect(find.text(long));
      expect(badgeRect.left - titleRect.right, closeTo(8, 1));
      final chevron = tester.getRect(findSheetGlyph(SheetGlyph.chevron));
      expect(chevron.left - badgeRect.right, 8);
    });
  });

  group('empilée faute de place (SheetAutoStack)', () {
    setUpAll(loadAppFonts);

    SheetListRow row(
      String title, {
      List<Widget> badges = const [],
      String subtitle = 'Arme · 1 kg',
      bool infused = true,
    }) => SheetListRow(
      title: title,
      subtitle: subtitle,
      titleBadge: infused ? const SheetBadge.magic('Infusion') : null,
      leading: const SheetRowIconTile.glyph(
        glyph: SheetGlyph.hammer,
        color: AppColors.accentBrick,
      ),
      trailing: badges,
      onTap: () {},
    );
    const badges = [SheetBadge('SET 2'), SheetBadge('INVALIDE')];

    Future<void> pumpAt(
      WidgetTester tester,
      double width,
      Widget child, {
      double scale = 1,
    }) => pumpScaled(
      tester,
      SizedBox(width: width, child: child),
      scale: scale,
      surface: Size(width, 800),
    );

    bool isStacked(WidgetTester tester) =>
        tester.getRect(find.text('INVALIDE')).top >=
        tester.getRect(find.text('Arme · 1 kg')).bottom;

    /// Place du titre à [width], d'après les largeurs affichées de tout ce qui
    /// partage sa rangée.
    double titleRoomAt(WidgetTester tester, double width) {
      double widthOf(String label) =>
          tester.getSize(find.widgetWithText(SheetBadge, label)).width;
      return width -
          30 -
          9 -
          (9 + widthOf('SET 2') + 5 + widthOf('INVALIDE')) -
          (SheetListRow.titleBadgeGap + widthOf('Infusion'));
    }

    testWidgets('bascule à 80 dp x l’échelle, dans les deux sens, sans image '
        'intermédiaire', (tester) async {
      for (final scale in [1.0, 1.3]) {
        final child = row(_longTitle, badges: badges);
        await pumpAt(tester, 600, child, scale: scale);
        final limit =
            600 -
            titleRoomAt(tester, 600) +
            SheetAutoStack.minTitleWidth * scale;
        for (final (width, stacked) in [
          (limit + 0.5, false),
          (limit - 0.5, true),
          (limit + 0.5, false),
        ]) {
          await pumpAt(tester, width, child, scale: scale);
          expect(tester.takeException(), isNull);
          expect(isStacked(tester), stacked, reason: 'x$scale, $width');
          if (stacked) {
            final title = tester.renderObject<RenderParagraph>(
              find.descendant(
                of: find.text(_longTitle),
                matching: find.byType(RichText),
              ),
            );
            expect(title.maxLines, isNull);
            expectNoSplitWord(title);
          } else {
            _expectEllipsedOnOneLine(tester, _longTitle);
          }
        }
      }
    });

    testWidgets('titre qui tient en entier : une ligne, même avec moins de '
        '80 dp', (tester) async {
      await pumpAt(tester, 600, row('Épée', badges: badges));
      final others = 600 - titleRoomAt(tester, 600);
      final title = tester.getSize(find.text('Épée')).width;
      expect(title, lessThan(40));
      await pumpAt(tester, others + title + 1, row('Épée', badges: badges));
      expect(isStacked(tester), isFalse);
      expect(tester.getSize(find.byType(SheetListRow)).height, 41);
    });

    testWidgets('keepsTitleWhole : un titre trop long s’empile au lieu d’être '
        'coupé, un titre court garde une ligne', (tester) async {
      for (final (title, keeps, stacked) in [
        (_longTitle, false, false),
        (_longTitle, true, true),
        ('Épée', true, false),
      ]) {
        await pumpAt(
          tester,
          260,
          SheetListRow(
            title: title,
            subtitle: 'MJ : Florian',
            keepsTitleWhole: keeps,
            leading: const SheetRowIconTile.glyph(
              glyph: SheetGlyph.story,
              color: AppColors.accentTeal,
            ),
            action: const SizedBox.square(dimension: 24),
          ),
        );
        final paragraph = tester.renderObject<RenderParagraph>(
          find.descendant(
            of: find.text(title),
            matching: find.byType(RichText),
          ),
        );
        expect(
          paragraph.maxLines,
          stacked ? isNull : 1,
          reason: '$title $keeps',
        );
        expect(paragraph.didExceedMaxLines, title == _longTitle && !keeps);
      }
    });

    testWidgets('titre changé : la ligne reprend la bonne disposition, y '
        'compris construite pendant la mise en page', (tester) async {
      for (final (title, stacked) in [
        (_longTitle, true),
        ('Arc', false),
        (_longTitle, true),
      ]) {
        final child = row(title, badges: badges);
        for (final widget in [
          child,
          LayoutBuilder(builder: (_, _) => child),
          ListView(shrinkWrap: true, children: [child]),
        ]) {
          await pumpAt(tester, 264, widget);
          expect(tester.takeException(), isNull);
          expect(isStacked(tester), stacked, reason: '$title, $widget');
        }
      }
    });

    testWidgets('même disposition à la première construction et après une '
        'autre : nom court, sous-titre plus large que lui', (tester) async {
      const title = 'Rapière';
      const subtitle = 'Arme · perforant · 1 kg';
      const badges = [SheetBadge('SET 2'), SheetBadge('HARMONISÉ')];
      final short = row(
        title,
        subtitle: subtitle,
        badges: badges,
        infused: false,
      );
      Size badgeSize() =>
          tester.getSize(find.widgetWithText(SheetBadge, 'HARMONISÉ'));

      await pumpAt(tester, 600, short, scale: 1.3);
      final natural = badgeSize();
      expect(
        tester.getSize(find.text(subtitle)).width,
        greaterThan(tester.getSize(find.text(title)).width),
      );

      for (final before in <Widget>[
        const SizedBox(),
        row(_longTitle, subtitle: subtitle, badges: badges, infused: false),
        row(title, subtitle: subtitle, badges: badges),
        row('Arc', infused: false),
      ]) {
        await pumpAt(tester, 248, before, scale: 1.3);
        await pumpAt(tester, 248, short, scale: 1.3);
        expect(tester.takeException(), isNull);
        expect(
          tester.getRect(find.text('HARMONISÉ')).top,
          greaterThanOrEqualTo(tester.getRect(find.text(subtitle)).bottom),
          reason: 'empilée après $before',
        );
        // Pastilles jamais rétrécies à la place.
        expect(
          tester.getRect(find.widgetWithText(SheetBadge, 'HARMONISÉ')).size,
          natural,
        );
      }
    });

    testWidgets('dans un parent qui demande des dimensions intrinsèques', (
      tester,
    ) async {
      for (final width in [264.0, 600.0]) {
        await pumpAt(
          tester,
          width,
          Center(
            child: IntrinsicWidth(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  row(_longTitle, badges: badges),
                  IntrinsicHeight(child: row('Arc')),
                ],
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        final rows = find.byType(SheetListRow);
        expect(tester.getSize(rows.first).width, lessThanOrEqualTo(width));
        expect(
          tester.getSize(rows.last).width,
          tester.getSize(rows.first).width,
        );
      }
    });
  });

  for (final scale in [2.0, 3.0]) {
    testWidgets('grande police x$scale à 320 dp : aucun débordement', (
      tester,
    ) async {
      await pumpScaled(
        tester,
        SizedBox(
          width: 320 - 56,
          child: Column(
            children: [
              const SheetListRow(
                title: 'Arbalète légère',
                subtitle: 'Distance 24 / 96 m · perforant',
                leading: SheetRowIconTile(
                  icon: Icons.gps_fixed,
                  color: AppColors.accentBrick,
                ),
                trailing: [SheetBadge('+5', variant: SheetBadgeVariant.strong)],
              ),
              SheetListRow.compact(
                title: 'Spécialisation d’artificier',
                badge: const SheetBadge('Niv. 3'),
              ),
              const SheetSubCard(
                title: 'Infusion d’objets',
                subtitle: 'Repos long · 2 objets infusés',
              ),
            ],
          ),
        ),
        scale: scale,
        surface: const Size(320, 800),
      );
      expect(tester.takeException(), isNull);
    });
  }
}
