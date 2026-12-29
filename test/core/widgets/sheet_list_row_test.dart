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
import 'package:personnages/core/widgets/sheet_badge.dart';
import 'package:personnages/core/widgets/sheet_list_row.dart';
import 'package:personnages/core/widgets/sheet_sub_card.dart';

import 'display_scale_helpers.dart';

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
        return tester.getRect(find.byIcon(Icons.chevron_right)).left -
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

      for (final scale in [1.0, 2.0]) {
        testWidgets('« $name » x$scale, titre long : le titre s’ellipse, le '
            'badge reste entier', (tester) async {
          await pumpScaled(
            tester,
            SizedBox(width: 320 - 72, child: row(_longTitle, badge)),
            scale: scale,
            surface: const Size(320, 800),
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
      final chevron = tester.getRect(find.byIcon(Icons.chevron_right));
      expect(chevron.left - badge.right, 8);
      final icon = tester.widget<Icon>(find.byIcon(Icons.chevron_right));
      expect(icon.size, 12);
      expect(icon.color, AppColors.textMuted);
    });
  });

  testWidgets('SheetRowIconTile : rayon 6, icône textOnWood de 17 (16 en '
      'sous-carte), fond d’accent', (tester) async {
    await _pump(
      tester,
      const Row(
        children: [
          SheetRowIconTile(icon: Icons.gavel, color: AppColors.accentBrick),
          SheetRowIconTile.subCard(
            icon: Icons.shield,
            color: AppColors.accentBlue,
          ),
        ],
      ),
    );
    for (final (index, icon, size, color) in [
      (0, Icons.gavel, 17.0, AppColors.accentBrick),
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
            SheetRowMarker.gold(Icons.bookmark),
            SheetRowMarker.teal(Icons.lock),
            SheetRowMarker.dashed(icon: Icons.bookmark_border),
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
                      matching: find.byType(CustomPaint),
                    ),
                  )
                  .painter!
              as DashedBorderPainter;
      expect(painter.color, AppColors.placeholder);
      expect(painter.strokeWidth, 1.5);
      expect(painter.shape, BoxShape.circle);

      for (final (icon, size, color) in [
        (Icons.bookmark, 13.0, AppColors.woodDark),
        (Icons.lock, 12.0, AppColors.activeSlotBadgeText),
        (Icons.bookmark_border, 13.0, AppColors.placeholder),
      ]) {
        final widget = tester.widget<Icon>(find.byIcon(icon));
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
            SheetRowMarker.gold(Icons.check),
            SheetRowMarker.teal(Icons.check),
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
            expect(titleRect.right, lessThanOrEqualTo(badgeRect.left));
            expect(titleRect.width, greaterThan(60));
            expect(badgeRect.width, greaterThan(60));
          },
        );
      }
    }

    testWidgets('plusieurs pastilles x3.0 : réduites ensemble, sans '
        'débordement', (tester) async {
      await pumpScaled(
        tester,
        SizedBox(
          width: 320 - 60,
          child: rows['deux lignes']!(const [
            SheetBadge('+11', variant: SheetBadgeVariant.strong),
            SheetBadge('2d10+15', variant: SheetBadgeVariant.filled),
          ]),
        ),
        scale: 3,
        surface: const Size(320, 800),
      );

      expect(tester.takeException(), isNull);
      final row = tester.getRect(find.byType(SheetListRow));
      expect(
        tester.getRect(find.byType(SheetBadge).last).right,
        closeTo(row.right, 0.01),
      );
      expect(tester.getRect(find.text(title)).width, greaterThan(60));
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
      final chevron = tester.getRect(find.byIcon(Icons.chevron_right));
      expect(chevron.left - badgeRect.right, 8);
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
