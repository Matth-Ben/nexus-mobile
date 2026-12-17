// Tests de widget de `CharacterSavingThrowsCard` (ticket Project #7 #346,
// point 9) : légende "• maîtrisé" + pastille encadrée dorée autour du
// jet maîtrisé (restyle "grille à 6 boîtes" de la maquette "FicheV2Multi").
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
  testWidgets('affiche la légende "• maîtrisé" en tête de carte', (
    tester,
  ) async {
    await _pump(tester);

    expect(find.text('• maîtrisé'), findsOneWidget);
  });

  testWidgets(
    'jet maîtrisé (For, +5) : le bonus est encadré d\'une bordure dorée',
    (tester) async {
      await _pump(tester);

      final bonus = find.text('+5');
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
      expect(decoration.border, isNotNull);
      expect((decoration.border! as Border).top.color, AppColors.goldEnd);
      expect((decoration.border! as Border).top.width, 3);
    },
  );

  testWidgets(
    'jet non maîtrisé (Dex, +2) : pas de bordure dorée autour du bonus',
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
      expect(
        decoration.border == null ||
            (decoration.border! as Border).top.color != AppColors.goldEnd,
        isTrue,
      );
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
