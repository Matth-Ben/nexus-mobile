// Carte « Jets de sauvegarde » (`V3Perso.dc.html:126-157`, tickets Project #7
// #350, #352 et #420). Le toucher d'une case et sa lecture sont couverts par
// `dice_roll_sheet_modes_test.dart`, groupe « sauvegardes touchables ».

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/theme/app_typography.dart';
import 'package:personnages/core/theme/app_theme.dart';
import 'package:personnages/core/widgets/tap_target_extender.dart';
import 'package:personnages/features/characters/domain/saving_throw_calculator.dart';
import 'package:personnages/features/characters/presentation/widgets/character_saving_throws_card.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../../../../core/widgets/display_scale_helpers.dart';
import '../../../../support/tap_zone.dart';

final _results = SavingThrowCalculator.computeAll(
  abilityScores: const {
    'str': 16,
    'dex': 14,
    'con': 10,
    'int': 8,
    'wis': 12,
    'cha': 10,
  },
  proficientAbilities: const {'str'},
  proficiencyBonus: 2,
);

const _labels = ['FOR', 'DEX', 'CON', 'INT', 'SAG', 'CHA'];

/// Carte à sa place dans une page de [width] : 16 de marge de chaque côté.
Future<void> _pump(
  WidgetTester tester, {
  double width = 390,
  double scale = 1,
}) async {
  await useScaledView(tester, scale: scale, width: width);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('fr'),
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: CharacterSavingThrowsCard(results: _results),
        ),
      ),
    ),
  );
}

Finder _cell(String label) => find.ancestor(
  of: find.text(label),
  matching: find.byType(TapTargetExtender),
);

BoxDecoration _decoration(WidgetTester tester, String label) =>
    tester
            .widget<Container>(
              find
                  .ancestor(
                    of: find.text(label),
                    matching: find.byType(Container),
                  )
                  .first,
            )
            .decoration!
        as BoxDecoration;

void main() {
  testWidgets('légende « maîtrisé » précédée d\'un point doré séparé', (
    tester,
  ) async {
    await _pump(tester);

    expect(find.text('• maîtrisé'), findsNothing);
    final label = find.text('maîtrisé');
    expect(tester.widget<Text>(label).style, AppTypography.cardMeta);

    final legend = find.ancestor(of: label, matching: find.byType(Row)).first;
    final dot = tester.widget<Container>(
      find.descendant(of: legend, matching: find.byType(Container)).first,
    );
    expect(dot.constraints, const BoxConstraints.tightFor(width: 5, height: 5));
    final decoration = dot.decoration! as BoxDecoration;
    expect(decoration.shape, BoxShape.circle);
    expect(decoration.color, AppColors.goldEnd);
  });

  testWidgets('jet maîtrisé : case dorée, point avant le libellé', (
    tester,
  ) async {
    await _pump(tester);

    final decoration = _decoration(tester, 'FOR');
    expect(decoration.color, AppColors.savingThrowProficientBackground);
    expect(decoration.border, Border.all(color: AppColors.goldEnd, width: 1.5));
    expect(decoration.borderRadius, BorderRadius.circular(6));

    final dot = find.byKey(const Key('savingThrowProficientDot'));
    expect(dot, findsOneWidget);
    expect(tester.getSize(dot), const Size(5, 5));
    expect(
      tester.getRect(find.text('FOR')).left - tester.getRect(dot).right,
      closeTo(3, 0.01),
    );
    // `vertical-align:1px` : 1 au-dessus du milieu du libellé.
    expect(
      tester.getCenter(find.text('FOR')).dy - tester.getCenter(dot).dy,
      closeTo(1, 0.01),
    );
    final dotDecoration =
        tester.widget<Container>(dot).decoration! as BoxDecoration;
    expect(dotDecoration.color, AppColors.goldEnd);
  });

  testWidgets('jet non maîtrisé : case transparente, sans point', (
    tester,
  ) async {
    await _pump(tester);

    final decoration = _decoration(tester, 'DEX');
    expect(decoration.color, Colors.transparent);
    expect(
      decoration.border,
      Border.all(color: AppColors.gaugeTrack, width: 1.5),
    );
    expect(
      find.descendant(
        of: _cell('DEX'),
        matching: find.byKey(const Key('savingThrowProficientDot')),
      ),
      findsNothing,
    );
  });

  testWidgets('libellé au-dessus du bonus, sans écart ; négatif en rouge', (
    tester,
  ) async {
    await _pump(tester);

    expect(
      tester.widget<Text>(find.text('FOR')).style,
      AppTypography.saveLabel,
    );
    final bonus = tester.widget<Text>(find.text('+5')).style!;
    expect(bonus, AppTypography.saveValue);
    expect(
      tester.widget<Text>(find.text('−1')).style!.color,
      AppColors.accentBrick,
    );
    expect(
      tester.getRect(find.text('+5')).top,
      closeTo(tester.getRect(find.text('FOR')).bottom, 0.01),
    );
  });

  testWidgets('une rangée de six cases égales, à 6, hautes de 35', (
    tester,
  ) async {
    await _pump(tester);

    final cells = [for (final l in _labels) tester.getRect(_cell(l))];
    for (final (index, cell) in cells.indexed) {
      expect(cell.top, cells.first.top);
      expect(cell.width, closeTo(cells.first.width, 0.01));
      // 34,6 sur la planche : Flutter arrondit chaque ligne de texte.
      expect(cell.height, 35);
      if (index > 0) {
        expect(cell.left - cells[index - 1].right, closeTo(6, 0.01));
      }
    }
    expect(
      tester.getSize(find.byType(CharacterSavingThrowsCard)).height,
      closeTo(75, 1),
    );
  });

  for (final width in [390.0, 320.0]) {
    testWidgets('zone de toucher de 44 à ${width.toInt()}', (tester) async {
      await _pump(tester, width: width);
      for (final label in _labels) {
        expect(
          tapZone(tester, _cell(label)).height,
          greaterThanOrEqualTo(44),
          reason: label,
        );
        // Cases plus étroites que 44 à 320 : elles se partagent l'écart.
        expect(
          tapZoneAcross(tester, _cell(label)).width,
          greaterThanOrEqualTo(width == 390 ? 44 : 43),
          reason: label,
        );
      }
    });
  }

  for (final scale in [1.5, 2.0, 3.0]) {
    testWidgets('grande police x$scale à 320 : deux rangées de trois, texte à '
        'sa taille', (tester) async {
      await _pump(tester, width: 320, scale: scale);
      expect(tester.takeException(), isNull);

      final cells = [for (final l in _labels) tester.getRect(_cell(l))];
      for (final (index, cell) in cells.indexed) {
        final row = cells[index - index % 3];
        expect(cell.top, row.top);
        expect(cell.left, closeTo(cells[index % 3].left, 0.01));
        expect(cell.width, closeTo(cells.first.width, 0.01));
      }
      expect(cells[3].top - cells[0].bottom, closeTo(6, 0.01));
      expect(cells.last.right, lessThanOrEqualTo(320 - 16));

      // Le `FittedBox` de sécurité ne réduit rien.
      for (final label in _labels) {
        final text = find.text(label);
        expect(
          tester.getRect(text).height,
          closeTo(tester.getSize(text).height, 0.01),
          reason: label,
        );
        expect(tester.getSize(text).height, closeTo(9 * scale, 1));
      }
    });
  }

  testWidgets('aucune ombre portée sur la carte (ticket Project #7 #348)', (
    tester,
  ) async {
    await _pump(tester);
    expect(_decoration(tester, 'JETS DE SAUVEGARDE').boxShadow, isNull);
  });
}
