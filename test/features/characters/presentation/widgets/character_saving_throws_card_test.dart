// Tests de widget de `CharacterSavingThrowsCard` : légende "• maîtrisé" +
// grille à 6 colonnes égales, indicateur de maîtrise = fond/bordure de
// toute la case + point doré avant le libellé (ticket Project #7 #350,
// point 6, valeur exacte du fichier source de la maquette — contre la
// pastille dorée encadrant seulement le bonus du ticket #346, point 9,
// retirée par ce correctif).
//
// Comportement de base (tap ouvre la feuille de dés, bonus affiché) déjà
// couvert par `dice_roll_sheet_modes_test.dart`, groupe "sauvegardes
// touchables" — ce fichier se concentre sur le NOUVEAU style visuel.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/features/characters/domain/saving_throw_calculator.dart';
import 'package:personnages/features/characters/presentation/widgets/character_saving_throws_card.dart';
import 'package:personnages/l10n/app_localizations.dart';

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

Future<void> _pump(WidgetTester tester) {
  return tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('fr'),
      home: Scaffold(body: CharacterSavingThrowsCard(results: _results)),
    ),
  );
}

void main() {
  testWidgets(
    'affiche la légende "maîtrisé" en tête de carte, précédée d\'un point '
    'rond doré SÉPARÉ (ticket Project #7 #352, point 4 : contre un simple '
    'caractère "•" dans le flux de texte, jugé « déjà correct » à tort au '
    'ticket #350)',
    (tester) async {
      await _pump(tester);

      expect(find.text('• maîtrisé'), findsNothing);
      final labelFinder = find.text('maîtrisé');
      expect(labelFinder, findsOneWidget);

      final labelStyle = tester.widget<Text>(labelFinder).style;
      // 10 (ticket Project #7 #356, point 2) — dérogation voulue à la
      // valeur source de la maquette (9px), demandée par Matthias le
      // 16/12/2026 pour la lisibilité, alignée sur le titre voisin "JETS
      // DE SAUVEGARDE" (déjà à 10px).
      expect(labelStyle?.fontSize, 10);
      expect(labelStyle?.color, AppColors.textMuted);
      // Aucun poids déclaré dans la maquette -> défaut `w400` de
      // `AppTypography.body()`.
      expect(labelStyle?.fontWeight, FontWeight.w400);

      // La `Row` immédiate contenant "maîtrisé" porte aussi son point doré
      // séparé (ne pas confondre avec les points `savingThrowProficientDot`
      // de la grille, mêmes couleur/forme mais ailleurs dans l'arbre).
      final legendRow = find
          .ancestor(of: labelFinder, matching: find.byType(Row))
          .first;
      final dot = tester.widget<Container>(
        find.descendant(of: legendRow, matching: find.byType(Container)).first,
      );
      final dotDecoration = dot.decoration! as BoxDecoration;
      expect(
        dot.constraints,
        const BoxConstraints.tightFor(width: 5, height: 5),
      );
      expect(dotDecoration.shape, BoxShape.circle);
      expect(dotDecoration.color, AppColors.goldEnd);
    },
  );

  testWidgets(
    'jet maîtrisé (For, +5) : toute la case (fond + bordure dorée) est '
    'maîtrisée, un point doré précède le libellé "For"',
    (tester) async {
      await _pump(tester);

      final bonus = find.text('+5');
      expect(bonus, findsOneWidget);

      // La case entière (ancêtre direct du libellé "For", pas seulement du
      // bonus) porte le fond/la bordure de maîtrise — contre l'ancienne
      // pastille autour du seul bonus (ticket #346 point 9, retirée).
      final decoration =
          tester
                  .widget<Container>(
                    find
                        .ancestor(
                          of: find.text('For'),
                          matching: find.byType(Container),
                        )
                        .first,
                  )
                  .decoration!
              as BoxDecoration;
      expect(decoration.color, AppColors.savingThrowProficientBackground);
      expect((decoration.border! as Border).top.color, AppColors.goldEnd);
      expect((decoration.border! as Border).top.width, 1.5);
      expect(decoration.borderRadius, BorderRadius.circular(4));

      // Aucune pastille autour du bonus lui-même (contre le ticket #346
      // point 9) : son ancêtre `Container` direct est la case elle-même.
      final bonusContainer = tester.widget<Container>(
        find.ancestor(of: bonus, matching: find.byType(Container)).first,
      );
      expect(bonusContainer.decoration, decoration);

      expect(find.byKey(const Key('savingThrowProficientDot')), findsWidgets);
      final dot =
          tester
                  .widgetList<Container>(find.byType(Container))
                  .firstWhere(
                    (c) =>
                        c.key == const Key('savingThrowProficientDot') &&
                        c.constraints ==
                            const BoxConstraints.tightFor(width: 5, height: 5),
                  )
                  .decoration!
              as BoxDecoration;
      expect(dot.shape, BoxShape.circle);
      expect(dot.color, AppColors.goldEnd);
    },
  );

  testWidgets(
    'jet non maîtrisé (Dex, +2) : fond transparent, bordure gaugeTrack, '
    'aucun point doré',
    (tester) async {
      await _pump(tester);

      final bonus = find.text('+2');
      expect(bonus, findsOneWidget);

      final decoration =
          tester
                  .widget<Container>(
                    find
                        .ancestor(of: bonus, matching: find.byType(Container))
                        .first,
                  )
                  .decoration!
              as BoxDecoration;
      expect(decoration.color, Colors.transparent);
      expect((decoration.border! as Border).top.color, AppColors.gaugeTrack);
      expect((decoration.border! as Border).top.width, 1.5);

      expect(
        find.descendant(
          of: find.ancestor(of: bonus, matching: find.byType(Column)).first,
          matching: find.byKey(const Key('savingThrowProficientDot')),
        ),
        findsNothing,
      );
    },
  );

  testWidgets(
    'grille à 6 colonnes de largeur égale (ticket Project #7 #350, point '
    '6)',
    (tester) async {
      await _pump(tester);

      // Pas `.last`/`.first` : plusieurs `Row` existent dans l'arbre (titre,
      // grille, label de chaque case) — on cherche celle qui a exactement 6
      // enfants `Expanded` (la grille elle-même), peu importe son ordre de
      // traversée.
      final rows = tester.widgetList<Row>(
        find.descendant(
          of: find.byType(CharacterSavingThrowsCard),
          matching: find.byType(Row),
        ),
      );
      final gridRow = rows.firstWhere(
        (r) => r.children.whereType<Expanded>().length == 6,
        orElse: () => throw StateError('Aucune Row à 6 Expanded trouvée'),
      );
      expect(gridRow.children.whereType<Expanded>().length, 6);

      final widths = [
        for (final abbreviation in ['For', 'Dex', 'Con', 'Int', 'Sag', 'Cha'])
          tester
              .getRect(
                find
                    .ancestor(
                      of: find.text(abbreviation),
                      matching: find.byType(InkWell),
                    )
                    .first,
              )
              .width,
      ];
      for (final width in widths.skip(1)) {
        expect(width, closeTo(widths.first, 0.5));
      }
    },
  );

  testWidgets('chaque caractéristique reste dans sa propre case (6 boîtes)', (
    tester,
  ) async {
    await _pump(tester);

    for (final abbreviation in ['For', 'Dex', 'Con', 'Int', 'Sag', 'Cha']) {
      expect(find.text(abbreviation), findsOneWidget);
    }
  });

  testWidgets(
    'tailles de police pixel-exactes (ticket Project #7 #350, point 6) : '
    'libellé 8 (contre 11), bonus 13 (contre 14)',
    (tester) async {
      await _pump(tester);

      expect(tester.widget<Text>(find.text('For')).style?.fontSize, 8);
      expect(tester.widget<Text>(find.text('+5')).style?.fontSize, 13);
    },
  );

  testWidgets(
    'aucune ombre portée sur la carte (ticket Project #7 #348, point 6 — '
    'contre `shadow.element-pop` avant ce correctif)',
    (tester) async {
      await _pump(tester);

      final decoration =
          tester
                  .widget<Container>(
                    find
                        .ancestor(
                          of: find.text('JETS DE SAUVEGARDE'),
                          matching: find.byType(Container),
                        )
                        .first,
                  )
                  .decoration!
              as BoxDecoration;
      expect(decoration.boxShadow, isNull);
    },
  );
}
