// Tests de widget de `BottomTabBar` (généricisation du 11/12/2026 de
// l'ancienne `CharacterDetailTabBar` — voir sa doc de classe dans
// `character_detail_tab_bar.dart`). Le palier de bascule de police (348 dp)
// et son test de non-débordement/non-coupure sont repris de l'ancien
// `character_detail_tab_bar_scale_test.dart`, généralisés à ce composant
// partagé (plus de dépendance à `AppLocalizations`/`CharacterDetailTab`).

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/widgets/bottom_tab_bar.dart';

enum _Tab { character, skills, spells, inventory, story }

// Libellés calqués sur les vrais libellés anglais de `CharacterDetailTab`
// (`lib/l10n/app_en.arb`) : au plus 6 lettres ("SKILLS"/"SPELLS"), comme
// prévu par la doc de [BottomTabBar.compactWidth] — un libellé plus long ne
// serait de toute façon jamais produit par `CharacterDetailTab.label`/
// `GroupTab.label`, les deux seuls appelants réels de ce composant.
const _options = [
  BottomTabBarOption(value: _Tab.character, icon: Icons.person, label: 'PERSO'),
  BottomTabBarOption(
    value: _Tab.skills,
    icon: Icons.star_outline,
    label: 'SKILLS',
  ),
  BottomTabBarOption(
    value: _Tab.spells,
    icon: Icons.auto_fix_high_outlined,
    label: 'SPELLS',
  ),
  BottomTabBarOption(
    value: _Tab.inventory,
    icon: Icons.backpack_outlined,
    label: 'BAG',
  ),
  BottomTabBarOption(
    value: _Tab.story,
    icon: Icons.description_outlined,
    label: 'STORY',
  ),
];

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  testWidgets('affiche un onglet par option, avec son icône et son libellé', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        BottomTabBar<_Tab>(
          options: _options,
          value: _Tab.character,
          onChanged: (_) {},
        ),
      ),
    );

    for (final option in _options) {
      expect(find.byIcon(option.icon), findsOneWidget);
      expect(find.text(option.label), findsOneWidget);
    }
  });

  testWidgets('taper un onglet appelle onChanged avec sa valeur', (
    tester,
  ) async {
    _Tab? selected;
    await tester.pumpWidget(
      _wrap(
        BottomTabBar<_Tab>(
          options: _options,
          value: _Tab.character,
          onChanged: (value) => selected = value,
        ),
      ),
    );

    await tester.tap(find.text('SPELLS'));
    await tester.pumpAndSettle();

    expect(selected, _Tab.spells);
  });

  testWidgets(
    'pastille dorée derrière l\'icône sélectionnée seulement, fond woodMedium',
    (tester) async {
      await tester.pumpWidget(
        _wrap(
          BottomTabBar<_Tab>(
            options: _options,
            value: _Tab.skills,
            onChanged: (_) {},
          ),
        ),
      );

      final coloredBox = tester.widget<ColoredBox>(
        find
            .descendant(
              of: find.byType(BottomTabBar<_Tab>),
              matching: find.byType(ColoredBox),
            )
            .first,
      );
      expect(coloredBox.color, AppColors.woodMedium);

      final badges = tester
          .widgetList<Container>(find.byType(Container))
          .where(
            (container) =>
                container.decoration is BoxDecoration &&
                (container.decoration! as BoxDecoration).color ==
                    AppColors.goldEnd,
          )
          .toList();
      expect(badges, hasLength(1));
    },
  );

  testWidgets('hauteur minimale de 62dp', (tester) async {
    await tester.pumpWidget(
      _wrap(
        BottomTabBar<_Tab>(
          options: _options,
          value: _Tab.character,
          onChanged: (_) {},
        ),
      ),
    );

    expect(tester.getSize(find.byType(BottomTabBar<_Tab>)).height, 62);
  });

  test('le seuil de bascule de police est 348 dp', () {
    expect(BottomTabBar.compactWidth, 348);
  });

  for (final width in [320.0, 347.0, 348.0, 360.0]) {
    for (final scale in [1.0, 1.3, 2.0]) {
      final font = width < 348 ? 'de corps' : 'pixel';
      testWidgets(
        '${width}dp, x$scale : police $font, aucun débordement, mots entiers',
        (tester) async {
          tester.view.physicalSize = Size(width, 800);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            MaterialApp(
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
              home: Scaffold(
                bottomNavigationBar: BottomTabBar<_Tab>(
                  options: _options,
                  value: _Tab.character,
                  onChanged: (_) {},
                ),
              ),
            ),
          );
          expect(tester.takeException(), isNull);

          final cell = width / _options.length;
          for (final option in _options) {
            final label = option.label;
            final paragraph = tester.renderObject<RenderParagraph>(
              find.descendant(
                of: find.text(label),
                matching: find.byType(RichText),
              ),
            );
            final style = paragraph.text.style!;
            final base = style.fontSize!;
            final isPixel = style.fontFamily!.contains('PressStart2P');
            expect(isPixel, width >= 348, reason: '$label à ${width}dp');
            if (isPixel) {
              // Palier title : plafond x1,3.
              expect(
                paragraph.textScaler.scale(base),
                closeTo(base * (scale < 1.3 ? scale : 1.3), 0.01),
              );
            }
            final painter = TextPainter(
              text: TextSpan(text: label, style: style),
              textDirection: TextDirection.ltr,
              textScaler: paragraph.textScaler,
            )..layout();
            final fitted = find
                .ancestor(
                  of: find.text(label),
                  matching: find.byType(FittedBox),
                )
                .first;
            final rendered = tester.getSize(fitted).width;
            expect(rendered, lessThanOrEqualTo(cell), reason: '$label coupé');
            if (isPixel) {
              final effective =
                  paragraph.textScaler.scale(base) * rendered / painter.width;
              expect(
                effective,
                greaterThanOrEqualTo(11 - 0.01),
                reason: '$label sous 11 px',
              );
              expect(base, 11);
            }
          }
          expect(tester.getSize(find.byType(BottomTabBar<_Tab>)).height, 62);
        },
      );
    }
  }
}
