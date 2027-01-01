// Tests de widget de `BottomTabBar` (barre d'onglets de la fiche, de la vue
// partagée et du groupe), aux cotes de `V3Perso.dc.html:268-289` (ticket
// Project #7 #419).

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/widgets/bottom_tab_bar.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';

import '../../support/sheet_glyph_finders.dart';
import 'display_scale_helpers.dart';

enum _Tab { character, skills, spells, equipment, inventory }

// Libellés de `CharacterDetailTab` : au plus 6 lettres (« ÉQUIP. », et
// « SKILLS »/« SPELLS » en anglais).
const _options = [
  BottomTabBarOption(
    value: _Tab.character,
    icon: SheetGlyph.person,
    label: 'PERSO',
  ),
  BottomTabBarOption(
    value: _Tab.skills,
    icon: SheetGlyph.star,
    label: 'SKILLS',
  ),
  BottomTabBarOption(
    value: _Tab.spells,
    icon: SheetGlyph.wand,
    label: 'SPELLS',
  ),
  BottomTabBarOption(
    value: _Tab.equipment,
    icon: SheetGlyph.shield,
    label: 'ÉQUIP.',
  ),
  BottomTabBarOption(value: _Tab.inventory, icon: SheetGlyph.bag, label: 'SAC'),
];

final _bar = find.byType(BottomTabBar<_Tab>);

/// Barre en pied d'écran, [value] active.
Future<void> _pump(
  WidgetTester tester, {
  _Tab value = _Tab.character,
  ValueChanged<_Tab>? onChanged,
  double width = 390,
  double scale = 1,
  double bottomInset = 0,
}) async {
  await useScaledView(tester, scale: scale, width: width, height: 844);
  tester.view
    ..viewPadding = FakeViewPadding(bottom: bottomInset)
    ..padding = FakeViewPadding(bottom: bottomInset);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        bottomNavigationBar: BottomTabBar<_Tab>(
          options: _options,
          value: value,
          onChanged: onChanged ?? (_) {},
        ),
      ),
    ),
  );
}

/// Pastilles dorées de la barre.
Finder _pills() => find.descendant(
  of: _bar,
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is Container &&
        widget.decoration is BoxDecoration &&
        (widget.decoration! as BoxDecoration).color == AppColors.goldEnd,
  ),
);

void main() {
  testWidgets('affiche un onglet par option, avec son glyphe et son libellé', (
    tester,
  ) async {
    await _pump(tester);

    for (final option in _options) {
      expect(findSheetGlyph(option.icon), findsOneWidget);
      expect(find.text(option.label), findsOneWidget);
    }
    expect(
      find.descendant(of: _bar, matching: find.byType(Icon)),
      findsNothing,
    );
  });

  testWidgets('taper un onglet appelle onChanged avec sa valeur', (
    tester,
  ) async {
    _Tab? selected;
    await _pump(tester, onChanged: (value) => selected = value);

    await tester.tap(find.text('SPELLS'));
    await tester.pumpAndSettle();

    expect(selected, _Tab.spells);
  });

  testWidgets('cotes : trait de 3 compris dans la barre, puis 51 de bois', (
    tester,
  ) async {
    await _pump(tester);

    final bar = tester.getRect(_bar);
    expect(bar, const Rect.fromLTRB(0, 790, 390, 844));
    final decoration =
        tester
                .widget<DecoratedBox>(
                  find
                      .descendant(of: _bar, matching: find.byType(DecoratedBox))
                      .first,
                )
                .decoration
            as BoxDecoration;
    expect(decoration.color, AppColors.woodMedium);
    expect(
      decoration.border,
      const Border(top: BorderSide(color: AppColors.woodDark, width: 3)),
    );
  });

  testWidgets('cotes : pastille 36×22 derrière la seule icône active, icône de '
      '16, libellé 4 dessous', (tester) async {
    for (final active in _Tab.values) {
      await _pump(tester, value: active);

      expect(_pills(), findsOneWidget, reason: '$active');
      final pill = tester.getRect(_pills());
      expect(pill.width, closeTo(36, 0.01), reason: '$active');
      expect(pill.height, closeTo(22, 0.01), reason: '$active');
      // 3 de trait et 8 de marge.
      expect(pill.top, 790 + 11, reason: '$active');
      expect(
        (tester.widget<Container>(_pills()).decoration! as BoxDecoration)
            .borderRadius,
        const BorderRadius.all(Radius.circular(11)),
      );

      for (final (index, option) in _options.indexed) {
        final icon = tester.getRect(findSheetGlyph(option.icon));
        final selected = option.value == active;
        expect(icon.width, closeTo(16, 0.01));
        expect(icon.height, closeTo(16, 0.01));
        // Colonnes égales entre les marges de 4.
        expect(icon.center.dx, closeTo(4 + 382 / 5 * (index + 0.5), 0.01));
        expect(icon.center.dy, closeTo(pill.center.dy, 0.01));
        if (selected) {
          expect(icon.center.dx, closeTo(pill.center.dx, 0.01));
        }
        expect(
          tester.widget<SheetGlyphIcon>(findSheetGlyph(option.icon)).color,
          selected ? AppColors.woodDark : AppColors.textOnWoodMuted,
        );

        final label = tester.getRect(find.text(option.label));
        expect(label.top, pill.bottom + 4);
        expect(label.bottom, 844 - 10);
        final style = tester.widget<Text>(find.text(option.label)).style!;
        expect(style.fontFamily, 'PressStart2P');
        expect(style.fontSize, 6.5);
        expect(style.letterSpacing, 0);
        expect(
          style.color,
          selected ? AppColors.textOnWood : AppColors.textOnWoodMuted,
        );
      }
    }
  });

  testWidgets('zone sûre du bas : marge de 10 plus inset, bois dessous', (
    tester,
  ) async {
    await _pump(tester, bottomInset: 34);

    expect(tester.getSize(_bar).height, 54 + 34);
    expect(tester.getRect(find.text('SAC')).bottom, 844 - 10 - 34);
  });

  testWidgets('chaque onglet se touche sur toute sa colonne, sous le trait', (
    tester,
  ) async {
    final taps = <_Tab>[];
    await _pump(tester, width: 320, onChanged: taps.add);

    const column = (320 - 8) / 5;
    for (final (index, tab) in _Tab.values.indexed) {
      taps.clear();
      final left = 4 + column * index;
      for (final point in [
        Offset(left + 0.5, 793.5),
        Offset(left + column - 0.5, 843.5),
      ]) {
        await tester.tapAt(point);
      }
      expect(taps, [tab, tab]);
    }
  });

  testWidgets('appui : encre claire à 12 % sur la colonne', (tester) async {
    await _pump(tester);

    final inks = tester.widgetList<InkWell>(
      find.descendant(of: _bar, matching: find.byType(InkWell)),
    );
    expect(inks, hasLength(5));
    for (final ink in inks) {
      expect(ink.highlightColor, AppColors.textOnWood.withValues(alpha: 0.12));
      expect(ink.splashColor, AppColors.textOnWood.withValues(alpha: 0.12));
    }
  });

  testWidgets('lecteur d\'écran : un bouton par onglet, l\'actif annoncé '
      'sélectionné', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, value: _Tab.spells);

    for (final option in _options) {
      expect(
        tester.getSemantics(find.text(option.label)),
        isSemantics(
          label: option.label,
          isButton: true,
          hasSelectedState: true,
          isSelected: option.value == _Tab.spells,
          hasTapAction: true,
        ),
      );
    }
    handle.dispose();
  });

  for (final width in [320.0, 360.0, 390.0, 411.0]) {
    for (final scale in [1.0, 1.5, 2.0, 3.0]) {
      testWidgets('${width.toInt()} dp, x$scale : libellés pixel entiers, sur '
          'une ligne, plafonnés à x1,5', (tester) async {
        await _pump(tester, width: width, scale: scale);
        expect(expectDisplayTextSane(tester, minSize: 6.5), _options.length);

        final cell = (width - 8) / _options.length;
        final factor = scale < 1.5 ? scale : 1.5;
        for (final option in _options) {
          final paragraph = tester.renderObject<RenderParagraph>(
            find.descendant(
              of: find.text(option.label),
              matching: find.byType(RichText),
            ),
          );
          expect(paragraph.didExceedMaxLines, isFalse, reason: option.label);
          // Même taille partout : aucun libellé n'est rétréci pour tenir.
          expect(
            paragraph.textScaler.scale(6.5),
            closeTo(6.5 * factor, 0.01),
            reason: option.label,
          );
          expect(
            paragraph.getMaxIntrinsicWidth(double.infinity),
            lessThanOrEqualTo(cell),
            reason: option.label,
          );
        }
        expect(tester.getSize(_bar).height, scale == 1 ? 54 : 57);
      });
    }
  }
}
