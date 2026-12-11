// Tests de widget de la sheet "Dissoudre le groupe"
// (`presentation/widgets/group_dissolve_sheet.dart`).
//
// Aucun test n'existait pour cette sheet avant le ticket GitHub Project #7
// ("Bug clavier global : recouvre le champ de texte en bas d'écran",
// 11/12/2026), qui porte spécifiquement sur son comportement clavier — ce
// fichier se limite donc à une couverture minimale (ouverture, passage à
// l'étape de confirmation) plus le test de régression ciblé par le ticket ;
// une couverture plus large (dissolution réussie/en échec) reste à faire
// dans une tâche distincte si besoin.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/widgets/destructive_button.dart';
import 'package:personnages/features/groups/presentation/widgets/group_dissolve_sheet.dart';
import 'package:personnages/l10n/app_localizations.dart';

Future<void> _pumpSheet(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('fr'),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => showGroupDissolveSheet(
                  context,
                  groupId: 'group-1',
                  groupName: 'Les Lames de l\'Aube',
                ),
                child: const Text('Ouvrir'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Ouvrir'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('étape avertissement puis "Continuer" affiche le champ de '
      'retape du nom', (tester) async {
    await _pumpSheet(tester);

    expect(find.text('DISSOUDRE LE GROUPE'), findsOneWidget);
    expect(find.byType(TextFormField), findsNothing);

    await tester.tap(find.widgetWithText(DestructiveButton, 'Continuer'));
    await tester.pumpAndSettle();

    expect(find.byType(TextFormField), findsOneWidget);
  });

  // Ticket GitHub Project #7 ("Bug clavier global : recouvre le champ de
  // texte en bas d'écran", 11/12/2026) : avant `KeyboardSafeSheetHeight`,
  // `FractionallySizedBox(heightFactor: 0.92)` gardait sa hauteur calculée
  // contre l'écran entier à l'ouverture du clavier, poussant le champ de
  // retape du nom sous le clavier simulé. Écran réduit (400×600) et clavier
  // occupant les 2/3 (400) nécessaires pour exposer réellement la
  // régression (même constat que `add_reward_sheet_test.dart`). Rejoué
  // contre l'ancien `FractionallySizedBox` : échoue bien (champ à 216,
  // au-delà des 200 autorisés), confirmant que ce test détecte la
  // régression corrigée ici.
  testWidgets(
    'clavier ouvert (champ de retape du nom) : reste entièrement visible '
    'au-dessus du clavier simulé',
    (tester) async {
      tester.view.physicalSize = const Size(400, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await _pumpSheet(tester);
      await tester.tap(find.widgetWithText(DestructiveButton, 'Continuer'));
      await tester.pumpAndSettle();

      final field = find.byType(TextFormField);
      await tester.tap(field);
      await tester.pump();

      tester.view.viewInsets = const FakeViewPadding(bottom: 400);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();

      const keyboardTop = 600 - 400;
      expect(tester.getBottomRight(field).dy, lessThanOrEqualTo(keyboardTop));
    },
  );
}
