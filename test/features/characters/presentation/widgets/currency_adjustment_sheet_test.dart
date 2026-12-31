// Tests de widget de la feuille d'ajustement de monnaie (saisie numérique)
// et de la feuille de conversion de pièces (bouton "Changer", aperçu).

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_theme.dart';
import 'package:personnages/core/widgets/sheet_button.dart';
import 'package:personnages/core/widgets/sheet_choice_chips.dart';
import 'package:personnages/features/characters/domain/currency_kind.dart';
import 'package:personnages/features/characters/presentation/widgets/currency_adjustment_sheet.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../../../../support/sheet_button_finders.dart';

const _balances = {
  CurrencyKind.platinum: 0,
  CurrencyKind.gold: 25,
  CurrencyKind.electrum: 0,
  CurrencyKind.silver: 15,
  CurrencyKind.copper: 7,
};

class _Result {
  final List<int> adjusted = [];
  final List<Map<CurrencyKind, int>> converted = [];
}

Future<_Result> _open(
  WidgetTester tester, {
  CurrencyKind currency = CurrencyKind.gold,
  Map<CurrencyKind, int> balances = _balances,
  bool withConversion = true,
  Size? size,
  double textScale = 1,
  ThemeData? theme,
}) async {
  final result = _Result();
  if (size != null) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }
  await tester.pumpWidget(
    MaterialApp(
      theme: theme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('fr'),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => showCurrencyAdjustmentSheet(
              context,
              currency: currency,
              currentAmount: balances[currency] ?? 0,
              onApply: result.adjusted.add,
              balances: withConversion ? balances : null,
              onConvert: withConversion ? result.converted.add : null,
            ),
            child: const Text('Ouvrir'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Ouvrir'));
  await tester.pumpAndSettle();
  return result;
}

String _amountText(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField)).controller!.text;

void main() {
  group('feuille d\'ajustement', () {
    testWidgets('saisir 40 en mode Ajouter : nouveau solde absolu 65', (
      tester,
    ) async {
      final result = await _open(tester);

      await tester.enterText(find.byType(TextField), '40');
      await tester.pump();
      await tester.tap(find.text('APPLIQUER'));
      await tester.pumpAndSettle();

      expect(result.adjusted, [65]);
    });

    testWidgets('mode Retirer : saisie bornée au solde, jamais négatif', (
      tester,
    ) async {
      final result = await _open(tester);

      await tester.tap(find.text('RETIRER'));
      await tester.pump();
      await tester.enterText(find.byType(TextField), '900');
      await tester.pump();
      await tester.tap(find.text('APPLIQUER'));
      await tester.pumpAndSettle();

      expect(result.adjusted, [0]);
    });

    testWidgets('bascule vers Retirer : montant déjà saisi ramené au solde, '
        'affiché tel qu\'il est appliqué', (tester) async {
      final result = await _open(tester, currency: CurrencyKind.silver);

      await tester.enterText(find.byType(TextField), '500');
      await tester.pump();
      expect(_amountText(tester), '500');
      await tester.tap(find.text('RETIRER'));
      await tester.pump();
      expect(_amountText(tester), '15');
      await tester.tap(find.text('APPLIQUER'));
      await tester.pumpAndSettle();

      expect(result.adjusted, [0]);
    });

    testWidgets('borne visible sous le champ : "Max 999999" en Ajouter, '
        '"Solde : 25" en Retirer', (tester) async {
      await _open(tester);
      expect(find.text('Max 999999'), findsOneWidget);
      expect(find.textContaining('Solde'), findsNothing);

      await tester.tap(find.text('RETIRER'));
      await tester.pump();
      expect(find.text('Solde : 25'), findsOneWidget);
      expect(find.text('Max 999999'), findsNothing);
    });

    testWidgets('sans conversion fournie, pas de bouton "Changer"', (
      tester,
    ) async {
      await _open(tester, withConversion: false);
      expect(find.text('CHANGER'), findsNothing);
    });

    testWidgets('tient à 320 px avec texte agrandi', (tester) async {
      await _open(tester, size: const Size(320, 640), textScale: 1.6);
      expect(tester.takeException(), isNull);
    });
  });

  group('conversion', () {
    Future<void> openConversion(WidgetTester tester) async {
      await tester.tap(find.text('CHANGER'));
      await tester.pumpAndSettle();
    }

    testWidgets('"Changer" ouvre la feuille de conversion', (tester) async {
      await _open(tester);
      await openConversion(tester);
      expect(find.text('CHANGER DES PIÈCES'), findsOneWidget);
    });

    testWidgets('PE masqué tant que le solde est à 0', (tester) async {
      await _open(tester);
      await openConversion(tester);
      expect(find.textContaining('PE'), findsNothing);
    });

    testWidgets('PE proposé quand le solde est > 0', (tester) async {
      await _open(tester, balances: {..._balances, CurrencyKind.electrum: 3});
      await openConversion(tester);
      expect(find.textContaining('PE'), findsWidgets);
    });

    testWidgets('aperçu : 15 PA vers PO = 10 PA contre 1 PO, 5 PA restent', (
      tester,
    ) async {
      final result = await _open(tester, currency: CurrencyKind.silver);
      await openConversion(tester);

      // Source = PA (préselectionnée), cible = PO.
      await tester.tap(find.text('PO · 25').last);
      await tester.pump();
      await tester.enterText(find.byType(TextField), '15');
      await tester.pump();

      expect(find.text('10 PA contre 1 PO'), findsOneWidget);
      expect(find.textContaining('5 PA non converties'), findsOneWidget);

      await tester.tap(primarySheetButton());
      await tester.pumpAndSettle();

      // Une seule écriture groupée : débit PA et crédit PO ensemble.
      expect(result.converted, hasLength(1));
      expect(result.converted.single, {
        CurrencyKind.silver: 5,
        CurrencyKind.gold: 26,
      });
    });

    testWidgets('montant trop faible : message et Appliquer désactivé', (
      tester,
    ) async {
      await _open(tester, currency: CurrencyKind.silver);
      await openConversion(tester);

      await tester.tap(find.text('PO · 25').last);
      await tester.pump();
      await tester.enterText(find.byType(TextField), '5');
      await tester.pump();

      expect(
        find.text('Ce montant ne suffit pas pour obtenir une pièce entière.'),
        findsOneWidget,
      );
      expect(
        tester.widget<SheetButton>(primarySheetButton()).onPressed,
        isNull,
      );
    });

    testWidgets('solde source insuffisant : saisie bornée au solde', (
      tester,
    ) async {
      final result = await _open(tester, currency: CurrencyKind.gold);
      await openConversion(tester);

      // Source PO (25), cible PA par défaut ; 999 est écrêté à 25.
      await tester.enterText(find.byType(TextField), '999');
      await tester.pump();

      expect(find.text('25 PO contre 250 PA'), findsOneWidget);
      await tester.tap(primarySheetButton());
      await tester.pumpAndSettle();

      expect(result.converted.single, {
        CurrencyKind.gold: 0,
        CurrencyKind.silver: 265,
      });
    });

    testWidgets('changer de pièce : montant déjà saisi ramené au solde, '
        'affiché tel qu\'il est appliqué', (tester) async {
      final result = await _open(
        tester,
        balances: {..._balances, CurrencyKind.gold: 250},
      );
      await openConversion(tester);

      await tester.enterText(find.byType(TextField), '200');
      await tester.pump();
      expect(_amountText(tester), '200');
      await tester.tap(find.text('PA · 15').first);
      await tester.pump();
      expect(_amountText(tester), '15');
      expect(find.text('10 PA contre 1 PO'), findsOneWidget);
      await tester.tap(primarySheetButton());
      await tester.pumpAndSettle();

      expect(result.converted.single, {
        CurrencyKind.silver: 5,
        CurrencyKind.gold: 251,
      });
    });

    testWidgets('sélecteurs de pièces : cibles tactiles >= 44 px', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      await openConversion(tester);

      final targets = find.byType(SheetChoiceChips<CurrencyKind>).at(1);
      for (final dy in [-21.5, 21.5]) {
        for (final label in ['PC · 7', 'PA · 15']) {
          final chip = find.descendant(of: targets, matching: find.text(label));
          await tester.tapAt(tester.getCenter(chip) + Offset(0, dy));
          await tester.pump();
          expect(
            tester.getSemantics(chip),
            isSemantics(label: label, isButton: true, isSelected: true),
            reason: '$label, $dy',
          );
        }
      }
      handle.dispose();
    });

    testWidgets('message "montant insuffisant" : icône d\'information, pas '
        'de rouge', (tester) async {
      await _open(tester, currency: CurrencyKind.silver);
      await openConversion(tester);
      await tester.tap(find.text('PO · 25').last);
      await tester.pump();
      await tester.enterText(find.byType(TextField), '5');
      await tester.pump();

      expect(find.byIcon(Icons.info_outline), findsOneWidget);
      final text = tester.widget<Text>(
        find.text('Ce montant ne suffit pas pour obtenir une pièce entière.'),
      );
      expect(text.style?.fontWeight, FontWeight.w700);
      expect(text.style?.color, const Color(0xFF6B4226));
    });

    // `_selectTo` : sa branche "échange source/cible" n'est pas atteignable
    // par l'UI (la rangée "contre" ne propose jamais la pièce source). On
    // vérifie donc l'invariant observable : source et cible ne coïncident
    // jamais, et choisir comme source la cible courante échange les deux.
    testWidgets('choisir la cible comme source échange source et cible; la '
        'rangée cible ne propose jamais la source', (tester) async {
      final result = await _open(tester, currency: CurrencyKind.gold);
      await openConversion(tester);

      // Source PO (25) : la rangée cible ne propose pas PO (1 seule puce).
      expect(find.text('PO · 25'), findsOneWidget);
      // On choisit PA comme source : PO devient la cible.
      await tester.tap(find.text('PA · 15').first);
      await tester.pump();
      // PA n'est plus proposée en cible ; PO l'est (et reste une source).
      expect(find.text('PA · 15'), findsOneWidget);
      expect(find.text('PO · 25'), findsNWidgets(2));

      await tester.enterText(find.byType(TextField), '10');
      await tester.pump();
      expect(find.text('10 PA contre 1 PO'), findsOneWidget);
      await tester.tap(primarySheetButton());
      await tester.pumpAndSettle();
      expect(result.converted.single, {
        CurrencyKind.silver: 5,
        CurrencyKind.gold: 26,
      });
    });

    testWidgets('aucun montant saisi : Appliquer désactivé, pas d\'aperçu', (
      tester,
    ) async {
      await _open(tester);
      await openConversion(tester);

      expect(
        tester.widget<SheetButton>(primarySheetButton()).onPressed,
        isNull,
      );
      expect(find.textContaining(' contre '), findsNothing);
    });

    testWidgets('tient à 320 px avec texte agrandi', (tester) async {
      await _open(tester, size: const Size(320, 640), textScale: 1.6);
      await tester.ensureVisible(find.text('CHANGER'));
      await tester.tap(find.text('CHANGER'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  // D192 PR 3 : les puces restent en police corps, grandissent librement
  // (retour à la ligne) et ne débordent pas.
  group('chips de devise en grande police', () {
    for (final scale in [2.0, 3.0]) {
      for (final width in [320.0, 360.0]) {
        testWidgets('x$scale sur ${width.toInt()} dp', (tester) async {
          await _open(
            tester,
            size: Size(width, 900),
            textScale: scale,
            theme: AppTheme.light,
          );
          await tester.ensureVisible(find.text('CHANGER'));
          await tester.tap(find.text('CHANGER'));
          await tester.pumpAndSettle();

          final labels = find.descendant(
            of: find.byType(SheetChoiceChips<CurrencyKind>),
            matching: find.byType(RichText),
          );
          expect(labels, findsWidgets);
          for (final paragraph in tester.renderObjectList<RenderParagraph>(
            labels,
          )) {
            expect(paragraph.text.style?.fontFamily, 'WorkSans');
            expect(paragraph.textScaler.scale(10), closeTo(10 * scale, 0.01));
          }
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
