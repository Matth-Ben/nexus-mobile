// Tests de widget de la sheet "S'attribuer de la monnaie"
// (`presentation/widgets/claim_group_treasure_currency_sheet.dart`).
//
// Aucun test n'existait pour cette sheet avant le ticket GitHub Project #7
// ("Bug clavier global : recouvre le champ de texte en bas d'écran",
// 11/12/2026), qui porte spécifiquement sur son comportement clavier — ce
// fichier se limite donc à une couverture minimale (ouverture, champs
// visibles) plus le test de régression ciblé par le ticket ; une couverture
// plus large (validation, plafonnement par solde) reste à faire dans une
// tâche distincte si besoin.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/currency_kind.dart';
import 'package:personnages/features/groups/domain/group_treasure.dart';
import 'package:personnages/features/groups/presentation/widgets/claim_group_treasure_currency_sheet.dart';
import 'package:personnages/l10n/app_localizations.dart';

const _treasure = GroupTreasure(
  groupId: 'group-1',
  currencyGp: 100,
  currencyPp: 10,
  currencyEp: 10,
  currencySp: 50,
  currencyCp: 50,
);

Future<Map<CurrencyKind, int>?> _pumpSheet(WidgetTester tester) async {
  Map<CurrencyKind, int>? applied;
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('fr'),
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => showClaimGroupTreasureCurrencySheet(
                context,
                treasure: _treasure,
                onApply: (amounts) => applied = amounts,
              ),
              child: const Text('Ouvrir'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Ouvrir'));
  await tester.pumpAndSettle();
  return applied;
}

void main() {
  testWidgets('affiche le titre et les 5 champs de monnaie', (tester) async {
    await _pumpSheet(tester);

    expect(find.text("S'ATTRIBUER DE LA MONNAIE"), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(5));
  });

  // Ticket GitHub Project #7 ("Bug clavier global : recouvre le champ de
  // texte en bas d'écran", 11/12/2026) : avant `KeyboardSafeSheetHeight`,
  // `FractionallySizedBox(heightFactor: 0.6)` gardait sa hauteur calculée
  // contre l'écran entier à l'ouverture du clavier. Dernier des 5 champs de
  // monnaie (PE) — écran réduit (400×600) et clavier occupant les 2/3 (400)
  // nécessaires pour exposer réellement la régression (même constat que
  // `add_reward_sheet_test.dart`). Rejoué contre l'ancien
  // `FractionallySizedBox` : échoue bien (champ à 480, au-delà des 200
  // autorisés), confirmant que ce test détecte la régression corrigée ici.
  testWidgets(
    'clavier ouvert (dernier champ de monnaie, PE) : reste entièrement '
    'visible au-dessus du clavier simulé',
    (tester) async {
      tester.view.physicalSize = const Size(400, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await _pumpSheet(tester);

      final lastField = find.byType(TextFormField).last;
      await tester.ensureVisible(lastField);
      await tester.tap(lastField);
      await tester.pump();

      tester.view.viewInsets = const FakeViewPadding(bottom: 400);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();

      const keyboardTop = 600 - 400;
      expect(
        tester.getBottomRight(lastField).dy,
        lessThanOrEqualTo(keyboardTop),
      );
    },
  );
}
