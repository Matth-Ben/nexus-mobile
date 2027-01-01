// Lignes de menu des fenêtres basses (ticket Project #7 #418, § 4 de la spec) :
// `V3SheetPortrait.dc.html:302-318`, `V3Menu.dc.html:300`. Vraies polices.
// Reprend la couverture de l'ancienne `SheetActionRow` (dette D24 : libellé et
// texte de fin longs, texte agrandi).

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/theme/app_theme.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';
import 'package:personnages/core/widgets/sheet_menu_row.dart';
import 'package:personnages/core/widgets/sheet_round_button.dart';

import '../../support/sheet_glyph_finders.dart';
import 'display_scale_helpers.dart';

const _side = 18.0;

Future<void> _pump(
  WidgetTester tester,
  List<Widget> rows, {
  double width = 390,
  double scale = 1,
}) async {
  await useScaledView(tester, scale: scale, width: width, height: 2000);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: _side),
          child: SheetMenu(children: rows),
        ),
      ),
    ),
  );
}

SheetMenuRow _row(
  String label, {
  VoidCallback? onTap,
  SheetGlyph? glyph = SheetGlyph.pencil,
  IconData? icon,
  String? subtitle,
  String? trailingText,
  bool destructive = false,
  bool enabled = true,
}) => SheetMenuRow(
  label: label,
  onTap: onTap ?? () {},
  glyph: glyph,
  icon: icon,
  subtitle: subtitle,
  trailingText: trailingText,
  destructive: destructive,
  enabled: enabled,
);

final _rows = find.byType(SheetMenuRow);
final _badges = find.byType(SheetRoundGlyph);
final _chevrons = findSheetGlyph(SheetGlyph.chevron);

RenderParagraph _paragraph(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(
      find.descendant(of: find.text(text), matching: find.byType(RichText)),
    );

Color? _colorOf(WidgetTester tester, String text) =>
    _paragraph(tester, text).text.style!.color;

void main() {
  setUpAll(loadAppFonts);

  testWidgets('cotes des planches : lignes de 52, trait de 1 sous chacune sauf '
      'la dernière, pastille de 34, écarts de 12, chevron de 12', (
    tester,
  ) async {
    await _pump(tester, [_row('Prendre une photo'), _row('Modifier')]);

    final first = tester.getRect(_rows.first);
    final last = tester.getRect(_rows.last);
    expect(first.height, 52);
    expect(last.height, 52);
    expect(first.width, 390 - 2 * _side);
    expect(last.top - first.bottom, 1);
    expect(tester.getRect(find.byType(SheetMenu)).bottom, last.bottom);

    final badge = tester.getRect(_badges.first);
    expect(badge.size, const Size.square(34));
    expect(badge.left, first.left);
    expect(badge.top - first.top, 9);
    expect(
      tester.getSize(findSheetGlyph(SheetGlyph.pencil).first),
      const Size.square(16),
    );
    final label = tester.getRect(find.text('Prendre une photo'));
    expect(label.left - badge.right, 12);
    expect(label.left - first.left, SheetMenuRow.labelInset);
    expect(label.center.dy, badge.center.dy);
    final chevron = tester.getRect(_chevrons.first);
    expect(chevron.size, const Size.square(12));
    expect(chevron.right, first.right);

    final dividers = tester
        .widgetList<DecoratedBox>(
          find.descendant(
            of: find.byType(SheetMenu),
            matching: find.byType(DecoratedBox),
          ),
        )
        .map((box) => (box.decoration as BoxDecoration).border)
        .where(
          (border) =>
              border ==
              const Border(bottom: BorderSide(color: AppColors.rowDivider)),
        );
    expect(dividers, hasLength(1));
  });

  testWidgets('couleurs et texte des planches', (tester) async {
    await _pump(tester, [
      _row('Équiper', subtitle: 'Sous-titre', trailingText: 'Vide'),
    ]);

    final label = _paragraph(tester, 'Équiper').text.style!;
    expect(label.fontFamily, 'WorkSans');
    expect(label.fontSize, 13);
    expect(label.fontWeight, FontWeight.w700);
    expect(label.color, AppColors.textPrimary);
    final subtitle = _paragraph(tester, 'Sous-titre').text.style!;
    expect(subtitle.fontSize, 10);
    expect(subtitle.color, AppColors.textMuted);
    expect(
      tester.getRect(find.text('Sous-titre')).top -
          tester.getRect(find.text('Équiper')).bottom,
      2,
    );
    final trailing = _paragraph(tester, 'Vide').text.style!;
    expect(trailing.fontSize, 11);
    expect(trailing.color, AppColors.textMuted);
    expect(
      tester.getRect(_chevrons).left - tester.getRect(find.text('Vide')).right,
      12,
    );
    expect(
      tester.widget<SheetRoundGlyph>(_badges).color,
      AppColors.textSecondary,
    );
    expect(tester.widget<SheetGlyphIcon>(_chevrons).color, AppColors.woodLight);
  });

  testWidgets('sans dessin sur les planches : icône Material de 16 dans la '
      'pastille', (tester) async {
    await _pump(tester, [_row('Infos', glyph: null, icon: Icons.info_outline)]);

    final icon = tester.widget<Icon>(find.byIcon(Icons.info_outline));
    expect(icon.size, 16);
    expect(icon.color, AppColors.textSecondary);
    expect(
      tester.getCenter(find.byIcon(Icons.info_outline)),
      tester.getCenter(_badges),
    );
  });

  testWidgets('destructive : icône et libellé brique, pastille et chevron '
      'inchangés', (tester) async {
    await _pump(tester, [
      _row('Supprimer', glyph: SheetGlyph.trash, destructive: true),
    ]);

    expect(_colorOf(tester, 'Supprimer'), AppColors.accentBrick);
    expect(
      tester.widget<SheetGlyphIcon>(findSheetGlyph(SheetGlyph.trash)).color,
      AppColors.accentBrick,
    );
    final badge =
        tester
                .widget<DecoratedBox>(
                  find.descendant(
                    of: _badges,
                    matching: find.byType(DecoratedBox),
                  ),
                )
                .decoration
            as BoxDecoration;
    expect(badge.color, AppColors.parchmentCardAlt);
    expect(badge.border, Border.all(color: AppColors.woodLight, width: 1.5));
    expect(tester.widget<SheetGlyphIcon>(_chevrons).color, AppColors.woodLight);
  });

  testWidgets('toute la ligne se touche, bords compris', (tester) async {
    var taps = 0;
    await _pump(tester, [_row('Modifier', onTap: () => taps++)]);
    final row = tester.getRect(_rows).deflate(1);

    for (final (index, point) in [
      row.topLeft,
      row.topRight,
      row.bottomLeft,
      row.bottomRight,
      row.center,
    ].indexed) {
      await tester.tapAt(point);
      expect(taps, index + 1, reason: '$point');
    }
  });

  testWidgets('lue comme un bouton : libellé, sous-titre et texte de droite', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, [
      _row('Équiper', subtitle: 'Sous-titre', trailingText: 'Vide'),
      _row('Supprimer'),
    ]);

    expect(
      tester.getSemantics(_rows.first),
      isSemantics(
        label: 'Équiper\nSous-titre\nVide',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(_rows.last),
      isSemantics(label: 'Supprimer', isButton: true),
    );
    handle.dispose();
  });

  testWidgets('indisponible : opacité 0,45, sans chevron, inerte, raison '
      'annoncée', (tester) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    await _pump(tester, [
      _row(
        'Utiliser',
        trailingText: 'Épuisée',
        enabled: false,
        onTap: () => taps++,
      ),
    ]);

    expect(
      tester
          .widget<Opacity>(
            find.descendant(of: _rows, matching: find.byType(Opacity)),
          )
          .opacity,
      0.45,
    );
    expect(_chevrons, findsNothing);
    expect(
      tester.getRect(find.text('Épuisée')).right,
      tester.getRect(_rows).right,
    );
    await tester.tap(_rows, warnIfMissed: false);
    expect(taps, 0);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Utiliser\nÉpuisée')),
      isSemantics(
        label: 'Utiliser\nÉpuisée',
        isButton: true,
        hasEnabledState: true,
        isEnabled: false,
        hasTapAction: false,
      ),
    );
    handle.dispose();
  });

  testWidgets('le trait passe sous l\'explication d\'une ligne', (
    tester,
  ) async {
    await _pump(tester, [
      Column(children: [_row('S\'harmoniser'), const Text('Plafond atteint')]),
      _row('Retirer'),
    ]);

    expect(
      tester.getRect(_rows.last).top -
          tester.getRect(find.text('Plafond atteint')).bottom,
      1,
    );
  });

  group('textes longs (D24)', () {
    const label = 'Épée longue +1 de la lignée des rois oubliés';
    const trailing = 'Épée courte, dague ciselée, arc long';

    for (final width in [320.0, 390.0]) {
      for (final scale in [1.0, 1.4, 1.5, 2.0, 3.0]) {
        testWidgets('${width.toInt()}, ×$scale : ni débordement, ni ellipse, '
            'ni mot coupé ; pastille et icône à leur taille', (tester) async {
          await _pump(
            tester,
            [_row(label, subtitle: 'Un sous-titre', trailingText: trailing)],
            width: width,
            scale: scale,
          );

          expect(tester.takeException(), isNull);
          for (final text in [label, trailing]) {
            final paragraph = _paragraph(tester, text);
            expect(paragraph.didExceedMaxLines, isFalse, reason: text);
            expectNoSplitWord(paragraph);
          }
          expect(tester.getSize(_badges), const Size.square(34));
          expect(
            tester.getSize(findSheetGlyph(SheetGlyph.pencil)),
            const Size.square(16),
          );

          final labelRect = tester.getRect(find.text(label));
          final trailingRect = tester.getRect(find.text(trailing));
          if (scale < 1.5) {
            expect(trailingRect.left, greaterThan(labelRect.right));
          } else {
            expect(trailingRect.top, greaterThan(labelRect.bottom));
            expect(trailingRect.left, labelRect.left);
          }
        });
      }
    }
  });
}
