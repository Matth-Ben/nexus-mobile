// Tests de la feuille de configuration "LANCER UN DÉ" du bouton dé libre
// fixe (ticket "Bouton dé libre fixe (lancer un dé hors sort/arme)", feu
// vert de Matthias, 11/12/2026) : sélection du type de dé (7 options, d20 par
// défaut), compteur masqué/affiché selon le d100, modificateur borné
// -20/+20, bouton "LANCER" qui ouvre `showDamageRollSheet` avec la bonne
// notation — jamais sur une valeur de dé précise (ce widget n'expose pas de
// seam `Random`, comme `RollDamageLink`/`roll_damage_link_test.dart`).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/theme/app_spacing.dart';
import 'package:personnages/core/widgets/dice_type_badge.dart';
import 'package:personnages/core/widgets/sheet_header_bar.dart';
import 'package:personnages/core/widgets/stepper_counter.dart';
import 'package:personnages/features/characters/presentation/widgets/free_dice_roll_sheet.dart';
import 'package:personnages/l10n/app_localizations.dart';

Future<void> _open(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('fr'),
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => showFreeDiceRollSheet(context),
            child: const Text('Ouvrir'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Ouvrir'));
  await tester.pumpAndSettle();
}

/// Décoration de la tuile de type de dé à [sides] faces — identifiée par son
/// icône `DiceShapePainter`, unique par valeur de `sides` dans cette feuille.
BoxDecoration _tileDecoration(WidgetTester tester, int sides) {
  final paintFinder = find.byWidgetPredicate(
    (widget) =>
        widget is CustomPaint &&
        widget.painter is DiceShapePainter &&
        (widget.painter! as DiceShapePainter).sides == sides,
  );
  final containerFinder = find
      .ancestor(of: paintFinder, matching: find.byType(Container))
      .first;
  return tester.widget<Container>(containerFinder).decoration! as BoxDecoration;
}

void main() {
  group('sélecteur de type de dé', () {
    testWidgets('7 options (d4 à d100), d20 sélectionné par défaut', (
      tester,
    ) async {
      await _open(tester);

      for (final sides in [4, 6, 8, 10, 12, 20, 100]) {
        expect(find.text('d$sides'), findsOneWidget, reason: 'd$sides');
      }

      final d20Decoration = _tileDecoration(tester, 20);
      expect(d20Decoration.border!.top.color, AppColors.goldEnd);
      expect(d20Decoration.border!.top.width, AppBorders.cardEmphasis);

      final d6Decoration = _tileDecoration(tester, 6);
      expect(d6Decoration.border!.top.color, AppColors.woodLight);
      expect(d6Decoration.border!.top.width, AppBorders.card);
    });

    testWidgets('taper une autre tuile change la sélection', (tester) async {
      await _open(tester);

      await tester.tap(find.text('d6'));
      await tester.pumpAndSettle();

      final d6Decoration = _tileDecoration(tester, 6);
      expect(d6Decoration.border!.top.color, AppColors.goldEnd);

      final d20Decoration = _tileDecoration(tester, 20);
      expect(d20Decoration.border!.top.color, AppColors.woodLight);
    });
  });

  group('nombre de dés', () {
    testWidgets('StepperCounter visible par défaut, borné 1 à 10', (
      tester,
    ) async {
      await _open(tester);

      expect(find.byType(StepperCounter), findsOneWidget);
      expect(find.text('1'), findsOneWidget);

      for (var i = 0; i < 12; i++) {
        await tester.tap(find.bySemanticsLabel('Augmenter le nombre de dés'));
        await tester.pump();
      }
      expect(find.text('10'), findsOneWidget);

      for (var i = 0; i < 12; i++) {
        await tester.tap(find.bySemanticsLabel('Diminuer le nombre de dés'));
        await tester.pump();
      }
      expect(find.text('1'), findsOneWidget);
    });

    testWidgets('d100 sélectionné : StepperCounter masqué, mention statique '
        '"1 jet (d100 = 2d10)"', (tester) async {
      await _open(tester);

      await tester.tap(find.text('d100'));
      await tester.pumpAndSettle();

      expect(find.byType(StepperCounter), findsNothing);
      expect(find.text('1 jet (d100 = 2d10)'), findsOneWidget);

      // Reselection d'un dé normal : le compteur reapparait.
      await tester.tap(find.text('d6'));
      await tester.pumpAndSettle();

      expect(find.byType(StepperCounter), findsOneWidget);
      expect(find.text('1 jet (d100 = 2d10)'), findsNothing);
    });
  });

  group('modificateur', () {
    testWidgets('défaut "+0", borné -20 à +20', (tester) async {
      await _open(tester);

      expect(find.text('+0'), findsOneWidget);

      for (var i = 0; i < 25; i++) {
        await tester.tap(find.bySemanticsLabel('Augmenter le modificateur'));
        await tester.pump();
      }
      expect(find.text('+20'), findsOneWidget);

      for (var i = 0; i < 45; i++) {
        await tester.tap(find.bySemanticsLabel('Diminuer le modificateur'));
        await tester.pump();
      }
      expect(find.text('−20'), findsOneWidget);
    });
  });

  group('bouton LANCER', () {
    testWidgets('d20 par défaut : ferme la feuille et ouvre '
        'showDamageRollSheet avec le titre "1D20" et une formule animée', (
      tester,
    ) async {
      await _open(tester);

      await tester.tap(find.text('LANCER'));
      await tester.pumpAndSettle();

      // L'ancienne feuille de configuration est fermée.
      expect(find.byType(StepperCounter), findsNothing);
      expect(find.byType(SheetHeaderBar), findsOneWidget);
      expect(find.text('1D20'), findsOneWidget);
      final formulaPattern = RegExp(r'^1d20 \(\d+\) \+0 = \d+$');
      final formulaTexts = tester
          .widgetList<Text>(find.byType(Text))
          .map((t) => t.data ?? '')
          .where(formulaPattern.hasMatch);
      expect(formulaTexts, hasLength(1));
    });

    testWidgets('3 dés (d6) + modificateur +2 : notation "3D6" en titre, '
        'formule groupée (3 dés ou plus)', (tester) async {
      await _open(tester);

      await tester.tap(find.text('d6'));
      await tester.pumpAndSettle();
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.bySemanticsLabel('Augmenter le nombre de dés'));
        await tester.pump();
      }
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.bySemanticsLabel('Augmenter le modificateur'));
        await tester.pump();
      }
      expect(find.text('3'), findsOneWidget);
      expect(find.text('+2'), findsOneWidget);

      await tester.tap(find.text('LANCER'));
      await tester.pumpAndSettle();

      expect(find.text('3D6'), findsOneWidget);
      final formulaPattern = RegExp(r'^3d6 \+2 = \d+$');
      final formulaTexts = tester
          .widgetList<Text>(find.byType(Text))
          .map((t) => t.data ?? '')
          .where(formulaPattern.hasMatch);
      expect(formulaTexts, hasLength(1));
    });

    testWidgets('d100 : notation "1D100" en titre, formule paire de d10', (
      tester,
    ) async {
      await _open(tester);

      await tester.tap(find.text('d100'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('LANCER'));
      await tester.pumpAndSettle();

      expect(find.text('1D100'), findsOneWidget);
      final formulaPattern = RegExp(r'^d100 \(\d+ \+ \d+\) \+0 = \d+$');
      final formulaTexts = tester
          .widgetList<Text>(find.byType(Text))
          .map((t) => t.data ?? '')
          .where(formulaPattern.hasMatch);
      expect(formulaTexts, hasLength(1));
    });
  });

  group('aperçu de plage (ticket #378)', () {
    String preview(WidgetTester tester) => tester
        .widget<Text>(find.byKey(const Key('freeDiceRollRangePreview')))
        .textSpan!
        .toPlainText();

    Future<void> tapTimes(WidgetTester tester, String label, int times) async {
      for (var i = 0; i < times; i++) {
        await tester.tap(find.bySemanticsLabel(label));
        await tester.pump();
      }
    }

    testWidgets('défaut : « 1d20 — résultat entre 1 et 20 » (modificateur 0 '
        'omis), dans le pied fixe au-dessus de LANCER', (tester) async {
      await _open(tester);
      expect(preview(tester), '1d20 — résultat entre 1 et 20');
      expect(
        tester
            .getBottomLeft(find.byKey(const Key('freeDiceRollRangePreview')))
            .dy,
        lessThan(
          tester.getTopLeft(find.byKey(const Key('freeDiceRollButton'))).dy,
        ),
      );
    });

    testWidgets('2d6 + 3 : « 2d6 + 3 — résultat entre 5 et 15 », sémantique '
        '« Résultat entre 5 et 15 »', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      await tester.tap(find.text('d6'));
      await tester.pumpAndSettle();
      await tapTimes(tester, 'Augmenter le nombre de dés', 1);
      await tapTimes(tester, 'Augmenter le modificateur', 3);
      expect(preview(tester), '2d6 + 3 — résultat entre 5 et 15');
      expect(find.bySemanticsLabel('Résultat entre 5 et 15'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('bornes négatives permises (aucun plancher) : 1d4 − 5', (
      tester,
    ) async {
      await _open(tester);
      await tester.tap(find.text('d4'));
      await tester.pumpAndSettle();
      await tapTimes(tester, 'Diminuer le modificateur', 5);
      expect(preview(tester), '1d4 − 5 — résultat entre -4 et -1');
    });

    testWidgets('d100 : 1 + mod à 100 + mod, nombre de dés ignoré', (
      tester,
    ) async {
      await _open(tester);
      await tapTimes(tester, 'Augmenter le nombre de dés', 2);
      await tester.tap(find.text('d100'));
      await tester.pumpAndSettle();
      await tapTimes(tester, 'Augmenter le modificateur', 2);
      expect(preview(tester), '1d100 + 2 — résultat entre 3 et 102');
    });

    test('FreeDiceRange.of : valeurs pures', () {
      final range = FreeDiceRange.of(count: 3, sides: 8, modifier: -2);
      expect(range.notation, '3d8 − 2');
      expect(range.min, 1);
      expect(range.max, 22);
      final d100 = FreeDiceRange.of(count: 4, sides: 100, modifier: 0);
      expect(d100.notation, '1d100');
      expect(d100.min, 1);
      expect(d100.max, 100);
    });
  });
}
